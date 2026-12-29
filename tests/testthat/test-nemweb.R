# Files, folders, and what happens when NEMweb is down or has changed

spec <- list(times = "at", text = c("id", "note"), numbers = c("value", "new"), later = "new")
read <- function(..., key = c("A", "B")) aemo_read_zip(report_zip(...), key, spec)
head_line <- "I,A,B,1,AT,ID,NOTE,VALUE"
row_line <- "D,A,B,1,\"2026/11/15 14:30:00\",007,plain,1.5"

test_that("AEMO's format is read by table name and column name", {
  x <- read("I,A,OTHER,1,VALUE", "D,A,OTHER,1,99", head_line, row_line,
            "D,A,B,1,\"2026/11/15 14:35:00\",008,\"one, two\",",
            "D,A,B,1,\"2026/11/15 14:40:00\",009,\"over two", "lines\",3",
            # The same table again, with a new version, order and column
            "I,A,B,2,NEW,VALUE,NOTE,ID,AT", "D,A,B,2,5,4,,010,\"2026/11/15 14:45:00\"")
  expect_equal(x$id, c("007", "008", "009", "010"))
  expect_equal(x$note, c("plain", "one, two", "over two lines", NA))
  expect_equal(x$value, c(1.5, NA, 3, 4))
  expect_equal(x$new, c(NA, NA, NA, 5))
  expect_equal(x$at, market("2026-11-15 14:30") + 300 * 0:3)
})

test_that("a changed file is an error that names what is gone", {
  expect_error(read("I,A,B,1,AT,ID,NOTE,PRICE", row_line), "VALUE", class = "aemo_changed_file")
  expect_error(read(head_line, row_line, key = c("A", "C")), "A C", class = "aemo_changed_file")
  expect_error(read(head_line, sub("1.5", "n/a", row_line)), "n/a", class = "aemo_changed_file")
  expect_error(read(head_line, sub("B,1,", "B,2,", row_line)), "headings", class = "aemo_changed_file")
})

test_that("a file cut short or damaged is refused", {
  f <- withr::local_tempfile(fileext = ".csv")
  writeLines(c("C,X", head_line, row_line), f)
  expect_error(aemo_read_zip(zip_file(f), c("A", "B"), spec), "cut short", class = "aemo_damaged_file")
  writeLines(c("C,X", head_line, row_line, "C,\"END OF REPORT\",5"), f)
  expect_error(aemo_read_zip(zip_file(f), c("A", "B"), spec), "5 lines", class = "aemo_damaged_file")
  expect_error(read(head_line, paste0(row_line, ",7")), "too many", class = "aemo_damaged_file")
})

test_that("a folder page is read, and any other page is refused", {
  # Copied from https://nemweb.com.au/Reports/Current/STTM/ on 27 December 2026
  html <- paste0(
    "<html><head><title>nemweb.com.au - /Reports/Current/STTM/</title></head><body>",
    "<H1>nemweb.com.au - /Reports/Current/STTM/</H1><hr><pre>",
    "<A HREF=\"/Reports/Current/\">[To Parent Directory]</A><br><br>",
    "   Monday, April 27, 2026  5:46 PM        &lt;dir&gt; ",
    "<A HREF=\"/Reports/Current/STTM/Contingency_Gas/\">Contingency_Gas</A><br>",
    " Sunday, December 27, 2026 12:02 AM       185662 ",
    "<A HREF=\"/Reports/Current/STTM/CurrentDay.zip\">CurrentDay.zip</A><br></pre></body></html>")
  url <- "https://nemweb.com.au/Reports/Current/STTM/"
  x <- aemo_parse_folder(html, url)
  expect_equal(x$name, "CurrentDay.zip")
  expect_equal(x$size, 185662)
  expect_equal(x$modified, market("2026-12-27 00:02"))
  expect_equal(x$url, paste0(url, "CurrentDay.zip"))
  expect_error(aemo_parse_folder("<html>Back soon</html>", url), "list of files",
               class = "aemo_download_error")
  # AEMO's longest page has 33,000 files.
  line <- " Sunday, December 27, 2026 12:02 AM  100 <A HREF=\"/Reports/X/PUBLIC_X_%05d.zip\">PUBLIC_X_%05d.zip</A><br>"
  long <- paste0("[To Parent Directory]", paste(sprintf(line, 1:15000, 1:15000), collapse = ""), "</pre>")
  expect_equal(tail(aemo_parse_folder(long, url)$name, 1L), "PUBLIC_X_15000.zip")
  # A page cut short, and dates written another way
  expect_error(aemo_parse_folder(sub("</pre>.*", "", html), url), class = "aemo_download_error")
  expect_error(aemo_parse_folder(gsub("December 27, 2026", "27/12/2026", html), url),
               class = "aemo_download_error")
})

test_that("when NEMweb is down, saved files are used and the date is given", {
  site <- local_nemweb()
  ask <- function() quietly(aemo_price("SA1", "2026-12-20 23:45", "2026-12-21 00:15"))
  site$down <- TRUE
  expect_error(ask(), "Could not reach NEMweb", class = "aemo_download_error")
  site$down <- FALSE
  first <- ask()
  site$down <- TRUE
  forget_folders()
  expect_warning(again <- ask(), format(Sys.Date()), class = "aemo_old_list")
  expect_equal(again$rrp, first$rrp)
})

test_that("one missing file gives a warning, not a shorter table alone", {
  site <- local_nemweb()
  quietly(aemo_price("SA1", "2026-12-20 23:45", "2026-12-21 00:00"))
  site$files$file[grepl("DISPATCHIS_20261221", site$files$url)] <- ""
  expect_warning(p <- quietly(aemo_price("SA1", "2026-12-20 23:45", "2026-12-21 00:15")),
                 "1 of 2", class = "aemo_incomplete")
  expect_equal(nrow(p), 3L)
})

test_that("a web page in place of a file is refused and not saved", {
  withr::local_options(aemo.cache_dir = withr::local_tempdir())
  url <- "https://nemweb.com.au/PUBLIC_ARCHIVE%23X%23FILE01%23202611010000.zip"
  httr2::local_mocked_responses(function(req) {
    expect_equal(req$url, url)
    httr2::response(200L, body = charToRaw("<html>busy</html>"))
  })
  expect_error(aemo_download(url), "something other than", class = "aemo_download_error")
  expect_length(list.files(aemo_cache_dir()), 0L)
})

test_that("a file that AEMO has reissued is downloaded again", {
  withr::local_options(aemo.cache_dir = withr::local_tempdir())
  url <- "https://nemweb.com.au/PUBLIC_X_1.zip"
  zip <- function(x) httr2::response(200L, body = readBin(report_zip(x), "raw", 1e5))
  httr2::local_mocked_responses(list(zip("I,A,B,1,OLD")))
  f <- aemo_download(url)
  expect_match(readLines(unz(f, "TEST.CSV"))[2L], "OLD")
  # Nothing newer, so nothing is asked for
  expect_equal(aemo_download(url, modified = Sys.time() - 3600), f)
  httr2::local_mocked_responses(list(httr2::response(404L)))
  expect_warning(aemo_download(url, modified = Sys.time() + 3600), format(Sys.Date()),
                 class = "aemo_old_copy")
  httr2::local_mocked_responses(list(zip("I,A,B,1,NEW")))
  aemo_download(url, modified = Sys.time() + 3600)
  expect_match(readLines(unz(f, "TEST.CSV"))[2L], "NEW")
})

test_that("a damaged saved file is downloaded again", {
  local_nemweb()
  ask <- function() quietly(aemo_price("SA1", "2026-11-15 14:00", "2026-11-15 14:05"))
  ask()
  saved <- list.files(aemo_cache_dir(), "DISPATCHPRICE", full.names = TRUE)
  writeLines("spoiled", saved)
  expect_equal(ask()$rrp, -85.02)
})

test_that("refusals say what happened, and a long wait is not slept through", {
  httr2::local_mocked_responses(list(httr2::response(404L)))
  expect_error(aemo_perform("https://nemweb.com.au/x.zip"), "404", class = "aemo_http_404")
  httr2::local_mocked_responses(list(httr2::response(403L)))
  expect_error(aemo_perform("https://nemweb.com.au/x.zip"), "refused", class = "aemo_download_error")
  busy <- function(wait) httr2::response(503L, headers = paste0("Retry-After: ", wait))
  expect_true(aemo_is_transient(busy(5)))
  expect_false(aemo_is_transient(busy(3600)))
})

test_that("files that have been renamed are an error", {
  site <- local_nemweb()
  site$files$url <- sub("PUBLIC_DISPATCHIS", "PUBLIC_DISPATCH_IS", site$files$url)
  expect_error(quietly(aemo_price("SA1", "2026-12-20 23:45", "2026-12-21 00:15")),
               "PUBLIC_DISPATCHIS_", class = "aemo_changed_file")
})

test_that("a period that NEMweb does not hold is an error or a warning", {
  local_nemweb()
  none <- function(start, end, why) {
    expect_error(quietly(aemo_price("SA1", start, end)), why, class = "aemo_no_data")
  }
  none("2030-01-01", "2030-01-02", "not happened yet")
  none("2012-01-01", "2012-01-02", "from 2015-01-01")
  # Neither folder reaches back to June 2020, and the test copy has no such month.
  none("2020-06-01", "2020-06-02", "moved")
  # Files that lack some intervals: the copy holds 23:35 to 00:25.
  expect_warning(quietly(aemo_price("SA1", "2026-12-20 23:00", "2026-12-21 00:00")),
                 "intervals are missing", class = "aemo_incomplete")
})

test_that("targets stop at 04:00, when the market day ends", {
  site <- local_nemweb(now = "2026-12-21 05:00")
  site$files <- site$files[site$files$modified < "2026-12-21 05:00", ]
  expect_warning(
    u <- quietly(aemo_dispatch_units("BW01", "2026-12-20 23:45", "2026-12-21 05:00", "target_mw")),
    "2026-12-21 04:00", class = "aemo_incomplete")
  expect_equal(nrow(u), 6L)
  expect_error(quietly(aemo_dispatch_units("BW01", "2026-12-21 04:00", "2026-12-21 04:30", "both")),
               "morning after", class = "aemo_no_data")
})

test_that("a very large request stops before it starts", {
  site <- local_nemweb()
  withr::local_options(aemo.max_download_mb = 1)
  expect_error(quietly(aemo_price("SA1", "2026-11-15", "2026-11-16")), "2 MB of downloads",
               class = "aemo_too_large")
  expect_false(any(grepl("zip$", site$asked)))
})

test_that("clearing saved files leaves the user's own files alone", {
  dir <- withr::local_tempdir()
  withr::local_options(aemo.cache_dir = dir)
  dir.create(file.path(dir, "results"))
  own <- c("thesis.docx", "prices_2024.zip", "aemo_notes.txt", "results/model.csv")
  ours <- c("aemo_PUBLIC_DISPATCHIS_20261220.zip", "aemo_folder_Reports_Current.rds",
            "0123456789abcdef.zip", "0123456789abcdef.sha256")
  file.create(file.path(dir, c(own, ours)))
  quietly(aemo_clear_cache())
  expect_setequal(list.files(dir, recursive = TRUE), own)
})
