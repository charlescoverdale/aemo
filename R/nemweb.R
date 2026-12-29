# Fetching from NEMweb: folder pages and zip files. aemo_perform() is the only
# function that uses the internet.

AEMO_HOST <- "https://nemweb.com.au"

aemo_url <- function(path) {
  host <- getOption("aemo.base_url", AEMO_HOST)
  if (!is.character(host) || length(host) != 1L || !grepl("^https?://", host)) {
    aemo_bad("The option {.code aemo.base_url} must be one web address.")
  }
  paste0(sub("/+$", "", host), path)
}

aemo_download_error <- function(message, class = NULL, env = parent.frame()) {
  cli::cli_abort(message, class = c(class, "aemo_download_error"), call = NULL, .envir = env)
}

# Ask up to three times, but do not sleep through a long wait: a server may ask
# for minutes or hours.
aemo_is_transient <- function(resp) {
  if (!httr2::resp_status(resp) %in% c(429L, 500L, 502L, 503L, 504L)) return(FALSE)
  wait <- tryCatch(httr2::resp_retry_after(resp), error = function(e) NA_real_)
  is.na(wait) || wait <= 20
}

# Wait until some seconds have passed since the last request.
aemo_last <- new.env(parent = emptyenv())

aemo_pause <- function() {
  delay <- aemo_number_option("aemo.throttle_delay", 1)
  passed <- as.numeric(proc.time()[["elapsed"]]) - (aemo_last$request %||% -Inf)
  if (passed < delay) Sys.sleep(delay - passed)
  aemo_last$request <- as.numeric(proc.time()[["elapsed"]])
}

aemo_perform <- function(url, path = NULL) {
  aemo_pause()
  req <- httr2::request(url) |>
    httr2::req_user_agent("aemo R package (https://github.com/charlescoverdale/aemo)") |>
    httr2::req_timeout(600) |>
    httr2::req_options(connecttimeout = 30) |>
    httr2::req_retry(max_tries = 3, is_transient = aemo_is_transient, retry_on_failure = TRUE) |>
    httr2::req_error(is_error = function(r) FALSE)
  resp <- tryCatch(httr2::req_perform(req, path = path), error = function(e) {
    why <- conditionMessage(e$parent %||% e)
    aemo_download_error(c(
      "Could not reach NEMweb, AEMO's website for data files.",
      "x" = "{why}",
      "i" = "Address: {.url {url}}",
      "i" = "Check your connection, or try again later."
    ))
  })
  status <- httr2::resp_status(resp)
  if (status >= 400L) {
    advice <- switch(as.character(status),
      "404" = "There is no such file or folder.",
      "403" = "NEMweb refused the request. Wait a few minutes and try again.",
      "429" = "Too many requests. Wait a few minutes, or set {.code options(aemo.throttle_delay = 5)}.",
      "NEMweb is having trouble. Try again later."
    )
    aemo_download_error(c(
      "NEMweb answered with HTTP status {status}.",
      "i" = advice,
      "i" = "Address: {.url {url}}"
    ), class = paste0("aemo_http_", status))
  }
  resp
}

# --- Saved files --------------------------------------------------------------

aemo_cache_dir <- function() {
  dir <- getOption("aemo.cache_dir") %||% tools::R_user_dir("aemo", "cache")
  if (!is.character(dir) || length(dir) != 1L || is.na(dir) || !nzchar(dir)) {
    aemo_bad("The option {.code aemo.cache_dir} must be the path of one folder.")
  }
  if (!dir.exists(dir) && !dir.create(dir, recursive = TRUE, showWarnings = FALSE)) {
    aemo_bad(c(
      "Could not create the folder for downloaded files, {.path {dir}}.",
      "i" = "Choose another with {.code options(aemo.cache_dir = )}."
    ))
  }
  dir
}

# NEMweb's file names are unique, so a saved file keeps its name.
aemo_saved_path <- function(url) {
  file.path(aemo_cache_dir(), paste0("aemo_", gsub("%23", "#", basename(url), fixed = TRUE)))
}

aemo_is_zip <- function(path) {
  if (!file.exists(path) || file.size(path) == 0) return(FALSE)
  inside <- tryCatch(suppressWarnings(utils::unzip(path, list = TRUE)), error = function(e) NULL)
  is.data.frame(inside) && nrow(inside) > 0L
}

# Path to a zip file on this computer, downloading it if need be.
#
# It arrives under a temporary name and is moved into place only when whole. A
# saved copy is replaced when NEMweb's is newer: AEMO reissues monthly files.
aemo_download <- function(url, modified = NA) {
  file <- aemo_saved_path(url)
  saved <- file.exists(file)
  if (saved && (is.na(modified) || file.mtime(file) >= modified)) return(file)
  part <- paste0(file, ".part", Sys.getpid())
  on.exit(unlink(part), add = TRUE)
  problem <- tryCatch({
    resp <- aemo_perform(url, path = part)
    # Pretend answers in tests carry the file in memory.
    if (!file.exists(part) && httr2::resp_has_body(resp)) {
      writeBin(httr2::resp_body_raw(resp), part)
    }
    if (!aemo_is_zip(part)) {
      aemo_download_error(c(
        "NEMweb sent something other than a whole zip file.",
        "i" = "Address: {.url {url}}",
        "i" = "Nothing was saved. Try again in a few minutes."
      ))
    }
    NULL
  }, aemo_download_error = function(e) e)
  if (is.null(problem)) {
    if (!file.rename(part, file)) file.copy(part, file, overwrite = TRUE)
    return(file)
  }
  if (!saved) stop(problem)
  cli::cli_warn(c(
    "NEMweb has a newer copy of {.file {basename(url)}}, but it could not be fetched.",
    "i" = "Using the copy saved on {format(file.mtime(file), '%Y-%m-%d')}."
  ), class = "aemo_old_copy", call = NULL)
  file
}

#' Delete saved files
#'
#' Downloads are kept, so that asking again is quick. This deletes them.
#'
#' They are in `tools::R_user_dir("aemo", "cache")`, or in the folder set with
#' `options(aemo.cache_dir = )`. In a folder you set, only files that this
#' package saved are deleted. Anything else there is left alone.
#'
#' @return `NULL`, invisibly. A message says how many files were deleted.
#' @export
#' @examples
#' # With a temporary folder, so that your own saved files stay
#' old <- options(aemo.cache_dir = file.path(tempdir(), "aemo"))
#' aemo_clear_cache()
#' options(old)
aemo_clear_cache <- function() {
  dir <- aemo_cache_dir()
  all <- list.files(dir)
  own <- all
  if (normalizePath(dir) != normalizePath(tools::R_user_dir("aemo", "cache"), mustWork = FALSE)) {
    # Names given by this version, then by version 0.4.3 and before.
    own <- all[grepl("^aemo_(PUBLIC_.*[.]zip|folder_.*[.]rds)([.]part[0-9]+)?$", all) |
                 grepl("^([0-9a-f]{16}|[0-9]{10}_[0-9]{4})([.][A-Za-z0-9]+)?([.]part[0-9]+)?$", all)]
    own <- own[!dir.exists(file.path(dir, own))]
  }
  unlink(file.path(dir, own), recursive = TRUE)
  rm(list = ls(aemo_folders, all.names = TRUE), envir = aemo_folders)
  cli::cli_inform("Deleted {length(own)} saved file{?s} from {.path {dir}}.")
  left <- length(all) - length(own)
  if (left > 0L) cli::cli_inform("Left {left} other file{?s} or folder{?s} there alone.")
  invisible(NULL)
}

# --- Folder pages ---------------------------------------------------------------

# Pages read in this session, so that one call does not ask for one twice.
aemo_folders <- new.env(parent = emptyenv())

# The files in a NEMweb folder: name, modified, size and url.
#
# Each page is also saved. If NEMweb cannot be read, the saved one is used with a
# warning, so that files already on this computer still work.
aemo_folder <- function(path) {
  url <- aemo_url(path)
  hit <- aemo_folders[[url]]
  keep_for <- if (grepl("/Current/", path, fixed = TRUE)) 60 else 3600
  if (!is.null(hit) && difftime(Sys.time(), hit$at, units = "secs") < keep_for) {
    return(hit$files)
  }
  saved <- file.path(aemo_cache_dir(),
                     paste0("aemo_folder_", gsub("[^A-Za-z0-9]+", "_", gsub("^/|/$", "", path)), ".rds"))
  problem <- tryCatch({
    resp <- aemo_perform(url)
    files <- aemo_parse_folder(if (httr2::resp_has_body(resp)) httr2::resp_body_string(resp) else "", url)
    NULL
  }, aemo_download_error = function(e) e)
  if (!is.null(problem)) {
    if (inherits(problem, "aemo_http_404")) stop(problem)
    files <- tryCatch(suppressWarnings(readRDS(saved)), error = function(e) NULL)
    if (!is.data.frame(files)) stop(problem)
    why <- strsplit(conditionMessage(problem), "\n", fixed = TRUE)[[1L]][1L]
    cli::cli_warn(c(
      "{why}",
      "i" = "Using its list of files as it was on {format(file.mtime(saved), '%Y-%m-%d')}, and the files already saved on this computer."
    ), class = "aemo_old_list", call = NULL)
    return(files)
  }
  saveRDS(files, saved)
  assign(url, list(at = Sys.time(), files = files), envir = aemo_folders)
  files
}

# Each entry is "<day>, <month> <d>, <yyyy> <time> AM|PM  <size or <dir>>" and a
# link. Sub-folders are left out.
aemo_parse_folder <- function(html, url) {
  odd <- function() {
    aemo_download_error(c(
      "NEMweb did not send the list of files that was asked for.",
      "i" = "Address: {.url {url}}",
      "i" = "The site may be down for a while, or may have changed. If it goes on, please report it at {.url https://github.com/charlescoverdale/aemo/issues}."
    ))
  }
  zips <- lengths(regmatches(html, gregexpr("[.]zip\"", html, ignore.case = TRUE)))
  top <- regexpr("[To Parent Directory]", html, fixed = TRUE)
  # The closing tag shows that the page is whole.
  if (top < 0L || !grepl("</pre>", html, ignore.case = TRUE)) odd()
  html <- substring(html, top, nchar(html))
  rx <- paste0("([A-Za-z]+) ([0-9]{1,2}), ([0-9]{4})\\s+([0-9]{1,2}):([0-9]{2})\\s+([AP])M",
               "\\s+([0-9]+)\\s+<A HREF=\"([^\"]+)\">([^<]+)</A>")
  rows <- regmatches(html, gregexpr(rx, html, ignore.case = TRUE, perl = TRUE))[[1L]]
  if (sum(grepl("[.]zip\"", rows, ignore.case = TRUE)) < zips) odd()
  part <- function(i) sub(paste0("^", rx, "$"), paste0("\\", i), rows, ignore.case = TRUE, perl = TRUE)
  hour <- as.integer(part(4)) %% 12L + ifelse(toupper(part(6)) == "P", 12L, 0L)
  modified <- sprintf("%s-%02d-%s %02d:%s", part(3), match(tolower(part(1)), tolower(month.name)),
                      part(2), hour, part(5))
  # In a file name, AEMO's # is written %23 or it is lost on the way.
  link <- gsub("#", "%23", part(8), fixed = TRUE)
  data.frame(
    name = part(9),
    modified = as.POSIXct(modified, format = "%Y-%m-%d %H:%M", tz = AEMO_TIMEZONE),
    size = as.numeric(part(7)),
    url = ifelse(grepl("^https?://", link), link, paste0(sub("^(https?://[^/]+).*$", "\\1", url), link)),
    stringsAsFactors = FALSE
  )
}
