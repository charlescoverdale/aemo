# Market notices

#' Market notices
#'
#' AEMO's notices to the market: forecasts and declarations of a lack of
#' reserve, directions, use of the reserve trader, market suspensions,
#' administered prices, prices under review, network events and more.
#'
#' @section What AEMO keeps:
#' Two sets of notices are public, with a gap between them:
#'
#' * January 2015 to July 2024, in the monthly archive.
#' * About the last two months, on NEMweb. Each notice is a file of its own,
#'   and the package reads one a second, so a week takes a few minutes the
#'   first time.
#'
#' A period in the gap is an error. A period that is partly in it gives a
#' warning.
#'
#' @section Finding notices:
#' `typeid` is broad: every notice about a lack of reserve is a
#' `"RESERVE NOTICE"`. So `notice_type` looks for your words in the type, the
#' title and the text. It matches the start of a word and ignores case:
#' `"LOR"` finds LOR1, LOR2 and LOR3. A notice that cancels a declaration, or
#' only mentions it, matches too.
#'
#' Notices have no field for the region. `region` finds those that name it,
#' such as "NSW Region", "New South Wales" or "VIC1-NSW1".
#'
#' @param start,end Period, by time of issue. A date means midnight at its
#'   start, so one day is `start = "2022-06-15", end = "2022-06-16"`. Times are
#'   market time (UTC+10, no daylight saving).
#' @param notice_type Words to look for, such as `"LOR3"` or
#'   `"MARKET SUSPENSION"`. A notice with any of them is returned.
#' @param region Region codes. The default is every notice, whether or not it
#'   names a region.
#'
#' @return An `aemo_tbl` data frame with one row per notice:
#'   \describe{
#'     \item{noticeid}{AEMO's number for the notice.}
#'     \item{effectivedate}{Time of issue.}
#'     \item{typeid}{AEMO's type of notice.}
#'     \item{externalreference}{Title.}
#'     \item{reason}{Text of the notice.}
#'   }
#'
#' @source AEMO, `MARKETNOTICEDATA` table and market notice reports, from
#'   <https://nemweb.com.au>.
#'
#' @family dispatch
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   # The day AEMO suspended the market
#'   n <- aemo_market_notices("2022-06-15", "2022-06-16",
#'                            notice_type = "MARKET SUSPENSION")
#'   n[, c("effectivedate", "externalreference")]
#'   cat(n$reason[1])
#' })
#' options(op)
#' }
aemo_market_notices <- function(start, end, notice_type = NULL, region = NULL) {
  period <- aemo_validate_period(start, end)
  notice_type <- aemo_validate_ids(notice_type, "notice_type", upper = FALSE)
  if (!is.null(region)) region <- aemo_validate_region(region)

  df <- aemo_fetch_notices(period$start, period$end)
  files <- attr(df, "aemo_files")
  if (!is.null(notice_type)) {
    words <- gsub("([][{}()+*^$|\\\\?.])", "\\\\\\1", notice_type)
    words <- gsub("\\s+", "\\\\s+", words)
    rx <- paste0("(?<![A-Za-z0-9])(", paste(words, collapse = "|"), ")")
    df <- df[aemo_notice_has(df, rx), , drop = FALSE]
  }
  if (!is.null(region)) {
    rx <- paste0("\\b(", paste(AEMO_REGION_NAMES[region], collapse = "|"), ")\\b")
    df <- df[aemo_notice_has(df, rx), , drop = FALSE]
  }
  df <- df[order(df$effectivedate, df$noticeid), , drop = FALSE]
  attr(df, "aemo_files") <- files
  df <- aemo_columns(df, c("noticeid", "effectivedate", "typeid",
                           "externalreference", "reason"))
  new_aemo_tbl(df, title = "NEM market notices")
}

#' How a region is written in notices.
#' @noRd
AEMO_REGION_NAMES <- c(
  NSW1 = "NSW1?|New South Wales",
  QLD1 = "QLD1?|Queensland",
  SA1 = "SA1?|South Australian?",
  TAS1 = "TAS1?|Tasmanian?",
  VIC1 = "VIC1?|Victorian?"
)

#' @noRd
aemo_notice_has <- function(df, rx) {
  Reduce(`|`, lapply(df[c("typeid", "externalreference", "reason")], function(x) {
    grepl(rx, x, perl = TRUE, ignore.case = TRUE)
  }), rep(FALSE, nrow(df)))
}

#' Notices issued in a period, from the archive and from NEMweb's recent files.
#' @noRd
aemo_fetch_notices <- function(start, end) {
  months <- seq(aemo_month_start(as.Date(start, tz = AEMO_TIMEZONE)),
                aemo_month_start(as.Date(end - 1, tz = AEMO_TIMEZONE)),
                by = "month")
  recent <- aemo_list_dir("/Reports/Current/Market_Notice/")
  recent <- recent[grepl("^NEMITWEB1_MKTNOTICE_[0-9]{8}\\.R[0-9]+$", recent$name), ,
                   drop = FALSE]
  recent$day <- as.Date(sub("^.*_([0-9]{8})\\..*$", "\\1", recent$name), "%Y%m%d")
  # The oldest day in the folder has only the notices not yet deleted.
  reach <- if (nrow(recent) > 0L) aemo_midnight(min(recent$day) + 1) else end

  parts <- list()
  lost <- months[0L]
  for (m in as.list(months)) {
    files <- aemo_mmsdm_files("MARKETNOTICEDATA", m)
    if (nrow(files) > 0L) {
      x <- aemo_mmsdm_table("MARKETNOTICEDATA",
                            c("MARKET_NOTICE", "MARKETNOTICEDATA"), files)
      url <- attr(x, "aemo_files")
      x$reason <- aemo_decode_text(x$reason)
      x <- x[c("noticeid", "effectivedate", "typeid", "externalreference", "reason")]
      attr(x, "aemo_files") <- url
      parts <- c(parts, list(x))
    } else if (max(aemo_midnight(m), start) < reach) {
      lost <- c(lost, m)
    }
  }
  day1 <- as.Date(start, tz = AEMO_TIMEZONE)
  day2 <- as.Date(end, tz = AEMO_TIMEZONE)
  recent <- recent[recent$day >= day1 & recent$day <= day2, , drop = FALSE]
  if (length(parts) == 0L && nrow(recent) == 0L) {
    why <- if (start > aemo_now()) {
      "The period has not happened yet."
    } else {
      "They are public for January 2015 to July 2024 and for about the last two months."
    }
    cli::cli_abort(c(
      "AEMO has no market notices from {aemo_say_time(start)} to {aemo_say_time(end)}.",
      "i" = why
    ), class = "aemo_no_data", call = NULL)
  }
  if (length(lost) > 0L) {
    cli::cli_warn(c(
      "AEMO has no, or not all, notices for {.val {format(lost, '%B %Y')}}.",
      "i" = "They are public for January 2015 to July 2024 and for about the last two months."
    ), class = "aemo_partial_period", call = NULL)
  }
  if (nrow(recent) > 0L) parts <- c(parts, list(aemo_read_notices(recent)))
  df <- do.call(rbind, parts)
  df <- df[!is.na(df$effectivedate) & df$effectivedate > start &
             df$effectivedate <= end, , drop = FALSE]
  df <- df[!duplicated(df$noticeid, fromLast = TRUE), , drop = FALSE]
  attr(df, "aemo_files") <- unlist(lapply(parts, attr, "aemo_files"))
  df
}

#' Read notices that are a text file each.
#' @noRd
aemo_read_notices <- function(files) {
  aemo_check_size(files)
  rows <- lapply(files$url, function(u) {
    aemo_parse_notice(aemo_download_cached(u, quiet = TRUE))
  })
  df <- do.call(rbind, rows)
  attr(df, "aemo_files") <- files$url
  df
}

#' @noRd
aemo_parse_notice <- function(file) {
  text <- readBin(file, "raw", file.size(file))
  text <- iconv(rawToChar(text[text != 0L]), "UTF-8", "UTF-8", sub = " ")
  lines <- strsplit(gsub("\r", "", text), "\n", fixed = TRUE)[[1L]]
  field <- function(name) {
    at <- grep(paste0("^", name, "\\s*:"), lines)[1L]
    if (is.na(at)) return(NA_character_)
    trimws(sub("^[^:]*:", "", lines[at]))
  }
  from <- grep("^Reason\\s*:", lines)[1L]
  to <- max(grep("^END OF REPORT", lines), length(lines) + 1L * is.na(from))
  when <- as.POSIXct(gsub("\\s+", " ", field("Creation Date")),
                     format = "%d/%m/%Y %H:%M:%S", tz = AEMO_TIMEZONE)
  id <- suppressWarnings(as.numeric(field("Notice ID")))
  if (is.na(when) || is.na(id) || is.na(from)) {
    cli::cli_abort("A market notice is not laid out as expected: {.file {file}}.",
                   class = "aemo_missing_table", call = NULL)
  }
  body <- lines[seq(from, to)]
  body[1L] <- sub("^Reason\\s*:", "", body[1L])
  body <- body[!grepl("^(-{20,}|END OF REPORT)\\s*$", body)]
  # A title can run over more than one line.
  title <- grep("^External Reference\\s*:", lines)[1L]
  rule <- grep("^-{20,}\\s*$", lines)
  rule <- rule[!is.na(title) & rule > title][1L]
  name <- if (is.na(title)) NA_character_ else {
    trimws(paste(c(field("External Reference"),
                   trimws(lines[seq_len(max(rule - title - 1L, 0L, na.rm = TRUE)) + title])),
                 collapse = " "))
  }
  data.frame(noticeid = id, effectivedate = when, typeid = field("Notice Type ID"),
             externalreference = name,
             reason = gsub("^\\s+|\\s+$", "", paste(body, collapse = "\n")),
             stringsAsFactors = FALSE)
}

#' Notices in the archive have their text in base64.
#'
#' Text that is not base64 is returned as it is.
#' @noRd
aemo_decode_text <- function(x) {
  coded <- !is.na(x) & grepl("^[A-Za-z0-9+/\\s]+={0,2}\\s*$", x, perl = TRUE) &
    nchar(gsub("\\s", "", x)) %% 4L == 0L
  x[coded] <- vapply(x[coded], aemo_decode_base64, character(1), USE.NAMES = FALSE)
  x <- gsub("\r\n?", "\n", x)
  gsub("^\\s+|\\s+$", "", x)
}

#' @noRd
aemo_decode_base64 <- function(x) {
  alphabet <- c(LETTERS, letters, 0:9, "+", "/")
  ch <- strsplit(gsub("[\\s=]", "", x, perl = TRUE), "", fixed = TRUE)[[1L]]
  six <- match(ch, alphabet) - 1L
  n <- length(six)
  six <- c(six, rep(0L, (-n) %% 4L))
  m <- matrix(six, nrow = 4L)
  bytes <- rbind(m[1L, ] * 4L + m[2L, ] %/% 16L,
                 (m[2L, ] %% 16L) * 16L + m[3L, ] %/% 4L,
                 (m[3L, ] %% 4L) * 64L + m[4L, ])
  raw <- as.raw(bytes)[seq_len((n * 3L) %/% 4L)]
  text <- rawToChar(raw[raw != 0L])
  iconv(text, "UTF-8", "UTF-8", sub = " ")
}
