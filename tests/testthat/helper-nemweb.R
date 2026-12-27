# A small copy of NEMweb for tests that must not use the network.
#
# fixtures/nemweb holds cuts of real AEMO files, made by
# data-raw/test_fixtures.R. index.csv lists them with their real addresses,
# sizes and dates; files listed without a cut appear in folder pages only.

nemweb_dir <- function() {
  d <- file.path("fixtures", "nemweb")
  if (dir.exists(d)) d else testthat::test_path("fixtures", "nemweb")
}

nemweb_index <- function(dir = nemweb_dir()) {
  utils::read.csv(file.path(dir, "index.csv"), stringsAsFactors = FALSE,
                  colClasses = c(url = "character", file = "character",
                                 size = "numeric", modified = "character"),
                  na.strings = "")
}

nemweb_now <- function(dir = nemweb_dir()) {
  as.POSIXct(readLines(file.path(dir, "now.txt"), n = 1L), tz = "Australia/Brisbane")
}

# A folder page as NEMweb writes it.
nemweb_page <- function(rows) {
  when <- as.POSIXct(rows$modified, tz = "Australia/Brisbane")
  h <- as.integer(format(when, "%H"))
  text <- if (nrow(rows) == 0L) "" else sprintf(
    "%s, %s %d, %s %2d:%s %s %12.0f <A HREF=\"%s\">%s</A><br>",
    "Sunday", month.name[as.integer(format(when, "%m"))],
    as.integer(format(when, "%d")), format(when, "%Y"),
    ifelse(h %% 12L == 0L, 12L, h %% 12L), format(when, "%M"),
    ifelse(h < 12L, "AM", "PM"), rows$size,
    sub("^https://[^/]+", "", rows$url),
    gsub("%23", "#", basename(rows$url), fixed = TRUE))
  paste0("<html><body><pre><A HREF=\"/\">[To Parent Directory]</A><br><br>",
         paste(text, collapse = ""), "</pre></body></html>")
}

nemweb_perform <- function(index, dir, log = NULL) {
  force(index)
  force(dir)
  function(url, path = NULL, timeout = 600) {
    if (!is.null(log)) log$urls <- c(log$urls, url)
    not_there <- function() {
      cli::cli_abort("NEMweb answered with HTTP status 404.",
                     class = c("aemo_http_404", "aemo_download_error"))
    }
    if (endsWith(url, "/")) {
      here <- tolower(sub("[^/]*$", "", index$url)) == tolower(url)
      if (!any(here)) not_there()
      rows <- index[here & index$url != sub("[^/]*$", "", index$url), , drop = FALSE]
      return(httr2::response(200L, url = url, body = charToRaw(nemweb_page(rows))))
    }
    row <- which(tolower(index$url) == tolower(url) & !is.na(index$file))
    if (length(row) == 0L) not_there()
    file.copy(file.path(dir, index$file[row[1L]]), path, overwrite = TRUE)
    httr2::response(200L, url = url)
  }
}

local_nemweb <- function(now = nemweb_now(), env = parent.frame()) {
  dir <- normalizePath(nemweb_dir())
  log <- new.env()
  log$urls <- character(0)
  testthat::local_mocked_bindings(
    aemo_perform = nemweb_perform(nemweb_index(dir), dir, log),
    aemo_now = function() now, .package = "aemo", .env = env)
  cache <- withr::local_tempdir(.local_envir = env)
  withr::local_options(aemo.cache_dir = cache, .local_envir = env)
  forget <- function() {
    seen <- getNamespace("aemo")$.aemo_listings
    rm(list = ls(seen, all.names = TRUE), envir = seen)
  }
  forget()
  withr::defer(forget(), envir = env)
  invisible(log)
}

quietly <- function(x) suppressMessages(x)
