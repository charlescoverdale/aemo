# Low-level NEMweb access

#' List files in a NEMweb folder
#'
#' Reads one of NEMweb's folder pages. Use it to find reports that aemo has
#' no function for, then fetch them with [aemo_nemweb_download()].
#'
#' @param path Folder path such as `"/Reports/Current/DispatchIS_Reports/"`,
#'   or a full address. Leading and trailing slashes are optional.
#'
#' @return A data frame with one row per file or sub-folder:
#'   \describe{
#'     \item{name}{File or folder name.}
#'     \item{modified}{When it was last changed, in market time (UTC+10).}
#'     \item{size}{Size in bytes; `NA` for a folder.}
#'     \item{is_dir}{`TRUE` for a folder.}
#'     \item{url}{Full address.}
#'   }
#'   An empty folder gives no rows.
#'
#' @source AEMO NEMweb, <https://nemweb.com.au>.
#'
#' @family low-level
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   files <- aemo_nemweb_ls("/Reports/Current/DispatchIS_Reports/")
#'   head(files)
#' })
#' options(op)
#' }
aemo_nemweb_ls <- function(path) {
  if (!is.character(path) || length(path) != 1L || is.na(path) || !nzchar(path)) {
    cli::cli_abort("{.arg path} must be one folder path.",
                   class = "aemo_bad_argument")
  }
  url <- if (grepl("^https?://", path)) {
    paste0(sub("/+$", "", path), "/")
  } else {
    paste0(aemo_base_url(), "/", gsub("^/+|/+$", "", path), "/")
  }
  resp <- aemo_perform(url, timeout = 120)
  html <- if (httr2::resp_has_body(resp)) httr2::resp_body_string(resp) else ""
  aemo_parse_listing(html, url)
}

#' Read a folder page.
#'
#' Each entry is `<day>, <month> <d>, <yyyy> <time> AM|PM <size or <dir>>`
#' followed by a link.
#' @noRd
aemo_parse_listing <- function(html, url) {
  root <- sub("^(https?://[^/]+).*$", "\\1", url)
  link_rx <- "<A HREF=\"([^\"]+)\">([^<]+)</A>"
  row_rx <- paste0(
    "(?:([A-Za-z]+ [0-9]{1,2}, [0-9]{4}\\s+[0-9]{1,2}:[0-9]{2}\\s+[AP]M)",
    "\\s+([0-9]+|&lt;dir&gt;|<dir>)\\s+)?", link_rx)
  hits <- regmatches(html, gregexpr(row_rx, html, ignore.case = TRUE,
                                    perl = TRUE))[[1L]]
  if (!grepl("To Parent Directory", html, ignore.case = TRUE) &&
      length(hits) == 0L) {
    cli::cli_abort(c(
      "NEMweb did not send a folder page.",
      "i" = "Address: {.url {url}}"
    ), class = "aemo_download_error", call = NULL)
  }
  part <- function(i) {
    m <- regexec(row_rx, hits, ignore.case = TRUE, perl = TRUE)
    vapply(regmatches(hits, m), `[`, character(1), i + 1L)
  }
  if (length(hits) == 0L) hits <- character(0)
  out <- data.frame(name = part(4L), modified = part(1L), size = part(2L),
                    href = part(3L), stringsAsFactors = FALSE)
  out <- out[!grepl("parent directory", out$name, ignore.case = TRUE), ,
             drop = FALSE]
  dir <- grepl("dir", out$size, ignore.case = TRUE)
  out <- data.frame(
    name = gsub("&amp;", "&", out$name, fixed = TRUE),
    modified = aemo_parse_listing_time(out$modified),
    size = suppressWarnings(as.numeric(out$size)),
    is_dir = dir,
    url = ifelse(grepl("^https?://", out$href), out$href,
                 paste0(root, out$href)),
    stringsAsFactors = FALSE
  )
  rownames(out) <- NULL
  out
}

#' `"December 27, 2026 08:55 AM"`, whatever language R is running in.
#' @noRd
aemo_parse_listing_time <- function(x) {
  rx <- "^([A-Za-z]+) ([0-9]{1,2}), ([0-9]{4})\\s+([0-9]{1,2}):([0-9]{2})\\s+([AP])M$"
  ok <- grepl(rx, x, ignore.case = TRUE)
  out <- rep(as.POSIXct(NA_real_, origin = "1970-01-01", tz = AEMO_TIMEZONE),
             length(x))
  if (!any(ok)) return(out)
  get <- function(i) sub(rx, paste0("\\", i), x[ok], ignore.case = TRUE)
  month <- match(tolower(get(1)), tolower(month.name))
  hour <- as.integer(get(4)) %% 12L + ifelse(toupper(get(6)) == "P", 12L, 0L)
  out[ok] <- as.POSIXct(
    sprintf("%s-%02d-%02d %02d:%s:00", get(3), month, as.integer(get(2)),
            hour, get(5)),
    format = "%Y-%m-%d %H:%M:%S", tz = AEMO_TIMEZONE)
  out
}

#' Download a NEMweb file to the local cache
#'
#' @param url Full address of a file, for example from [aemo_nemweb_ls()].
#' @param cache Logical. Use the copy in the cache if there is one? `FALSE`
#'   downloads the file again.
#'
#' @return Path to the file in the cache.
#'
#' @seealso [aemo_read_nemweb()] to read the tables in it.
#' @family low-level
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   files <- aemo_nemweb_ls("/Reports/Current/DispatchIS_Reports/")
#'   f <- aemo_nemweb_download(files$url[!files$is_dir][1])
#'   file.exists(f)
#' })
#' options(op)
#' }
aemo_nemweb_download <- function(url, cache = TRUE) {
  if (!is.character(url) || length(url) != 1L || is.na(url) ||
      !grepl("^https?://", url)) {
    cli::cli_abort("{.arg url} must be one full address, starting with {.val https://}.",
                   class = "aemo_bad_argument")
  }
  aemo_validate_flag(cache, "cache")
  # A `#` in a file name must be written %23 or it is dropped on the way.
  aemo_download_cached(gsub("#", "%23", url, fixed = TRUE), cache = cache)
}

#' Read the tables in a NEMweb file
#'
#' AEMO's files hold several tables one after another, which
#' [utils::read.csv()] cannot read. This splits them and gives each column a
#' type. It reads zipped files, zips of zips, and plain CSV files.
#'
#' @param path Path to a file, such as [aemo_nemweb_download()] returns.
#' @param table Optional. Which table to read, as `"REPORT TABLE"` (for
#'   example `"DISPATCH PRICE"`). By default all of them are read, which
#'   needs a lot of memory for the monthly files.
#'
#' @return With `table`, a data frame. Without, a named list of data frames.
#'   Times are in market time (UTC+10).
#'
#' @family low-level
#' @export
#' @examples
#' f <- system.file("extdata", "PUBLIC_DISPATCHIS_202611151430.zip",
#'                  package = "aemo")
#' names(aemo_read_nemweb(f))
#' aemo_read_nemweb(f, "DISPATCH PRICE")[, c("settlementdate", "regionid", "rrp")]
aemo_read_nemweb <- function(path, table = NULL) {
  if (!is.character(path) || length(path) != 1L || is.na(path) ||
      !file.exists(path)) {
    cli::cli_abort("{.arg path} must be a file that exists.",
                   class = "aemo_bad_argument")
  }
  if (!is.null(table)) {
    key <- if (is.character(table) && length(table) == 1L) {
      strsplit(toupper(trimws(table)), "[ ,./]+")[[1L]]
    }
    if (length(key) != 2L) {
      cli::cli_abort("{.arg table} must look like {.val DISPATCH PRICE}.",
                     class = "aemo_bad_argument")
    }
    return(aemo_types(aemo_read_any(path, key)))
  }
  keys <- aemo_table_names(path)
  if (length(keys) == 0L) {
    cli::cli_abort(c(
      "{.file {basename(path)}} is not in AEMO's report format.",
      "i" = "Some gas and notice files are plain CSV or text; read them directly."
    ), class = "aemo_missing_table")
  }
  out <- lapply(strsplit(keys, " ", fixed = TRUE), function(k) {
    aemo_types(aemo_read_any(path, k))
  })
  names(out) <- keys
  out
}

#' @noRd
aemo_is_zip <- function(path) {
  identical(readBin(path, "raw", n = 2L), charToRaw("PK"))
}

#' @noRd
aemo_read_any <- function(path, key) {
  if (aemo_is_zip(path)) return(aemo_read_zip(path, key))
  con <- file(path, open = "r", encoding = "latin1")
  on.exit(close(con))
  got <- aemo_scan_lines(con, key, name = basename(path))
  if (!paste(key, collapse = " ") %in% attr(got, "tables")) {
    cli::cli_abort(c(
      "{.file {basename(path)}} has no table {.val {paste(key, collapse = ' ')}}.",
      "i" = "It holds: {.val {attr(got, 'tables')}}."
    ), class = "aemo_missing_table", call = NULL)
  }
  aemo_split_lines(got)
}

#' Names of the tables in a file, in order.
#' @noRd
aemo_table_names <- function(path) {
  heads <- function(con) {
    on.exit(close(con))
    seen <- character(0)
    repeat {
      x <- readLines(con, n = AEMO_CHUNK, warn = FALSE, skipNul = TRUE)
      if (length(x) == 0L) break
      seen <- unique(c(seen, sub("^I,([^,]*),([^,]*),.*$", "\\1 \\2",
                                 x[startsWith(x, "I,")])))
    }
    seen
  }
  if (!aemo_is_zip(path)) return(heads(file(path, "r", encoding = "latin1")))
  inside <- utils::unzip(path, list = TRUE)$Name
  out <- unlist(lapply(grep("\\.csv$", inside, ignore.case = TRUE, value = TRUE),
                       function(m) heads(unz(path, m, "r", encoding = "latin1"))))
  nested <- sort(grep("\\.zip$", inside, ignore.case = TRUE, value = TRUE))
  if (length(nested) > 0L) {
    tmp <- tempfile("aemo_unzip_")
    dir.create(tmp)
    on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
    # Files in a rollup are alike, so the first says what they hold.
    utils::unzip(path, files = nested[1L], exdir = tmp, junkpaths = TRUE)
    out <- c(out, aemo_table_names(file.path(tmp, basename(nested[1L]))))
  }
  unique(sub(" $", " NULL", out))
}
