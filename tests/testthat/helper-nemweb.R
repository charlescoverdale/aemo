# A small copy of NEMweb, so that these tests never use the internet.
#
# nemweb/ holds cuts of files that the Australian Energy Market Operator (AEMO)
# publishes on NEMweb: the header lines and a few rows, with the line count at the
# end put right. index.csv gives the address, size and date of the whole file. Files without a cut only appear in folder pages.

market <- function(x) as.POSIXct(x, tz = "Australia/Brisbane")

quietly <- function(x) suppressMessages(x)

nemweb_index <- function() {
  utils::read.csv(testthat::test_path("nemweb", "index.csv"), stringsAsFactors = FALSE)
}

# A folder page as NEMweb writes it
nemweb_page <- function(files) {
  when <- market(files$modified)
  hour <- as.integer(format(when, "%H"))
  lines <- sprintf(
    "  Sunday, %s %d, %s %02d:%s %s %12.0f <A HREF=\"%s\">%s</A><br>",
    month.name[as.integer(format(when, "%m"))], as.integer(format(when, "%d")), format(when, "%Y"),
    ifelse(hour %% 12L == 0L, 12L, hour %% 12L), format(when, "%M"), ifelse(hour < 12L, "AM", "PM"),
    files$size, sub("^https://[^/]+", "", files$url), gsub("%23", "#", basename(files$url)))
  paste0("<html><body><pre><A HREF=\"/\">[To Parent Directory]</A><br><br>",
         paste(lines, collapse = ""), "</pre></body></html>")
}

# From here to the end of a test, requests are answered by that copy.
#
# `site$asked` is the list of addresses asked for. Set `site$down <- TRUE` and
# NEMweb cannot be reached. Change `site$files` and the site has changed.
local_nemweb <- function(now = "2026-12-27 10:44", env = parent.frame()) {
  site <- new.env()
  site$asked <- character(0)
  site$down <- FALSE
  site$files <- nemweb_index()
  answer <- function(url, path = NULL) {
    site$asked <- c(site$asked, url)
    if (site$down) aemo_download_error("Could not reach NEMweb, AEMO's website for data files.")
    is_here <- if (endsWith(url, "/")) {
      tolower(sub("[^/]*$", "", site$files$url)) == tolower(url)
    } else {
      site$files$url == url & nzchar(site$files$file)
    }
    if (!any(is_here)) {
      aemo_download_error("NEMweb answered with HTTP status 404.", class = "aemo_http_404")
    }
    if (endsWith(url, "/")) {
      return(httr2::response(200L, body = charToRaw(nemweb_page(site$files[is_here, ]))))
    }
    file.copy(testthat::test_path("nemweb", site$files$file[is_here]), path)
    httr2::response(200L)
  }
  testthat::local_mocked_bindings(aemo_perform = answer, aemo_now = function() market(now),
                                  .package = "aemo", .env = env)
  withr::local_options(aemo.cache_dir = withr::local_tempdir(.local_envir = env), .local_envir = env)
  forget_folders()
  withr::defer(forget_folders(), envir = env)
  site
}

# Folder pages are remembered for a while in each session.
forget_folders <- function() {
  seen <- getNamespace("aemo")$aemo_folders
  rm(list = ls(seen), envir = seen)
}

# A file in AEMO's format, zipped
report_zip <- function(..., name = "TEST.CSV", dir = withr::local_tempdir(.local_envir = parent.frame())) {
  lines <- c("C,NEMP.WORLD,TEST", ...)
  csv <- file.path(dir, name)
  writeLines(c(lines, sprintf("C,\"END OF REPORT\",%d", length(lines) + 1L)), csv)
  zip_file(csv)
}

zip_file <- function(csv) {
  to <- sub("[.][^.]*$", ".zip", csv)
  old <- setwd(dirname(csv))
  on.exit(setwd(old))
  utils::zip(to, basename(csv), flags = "-q9X")
  to
}
