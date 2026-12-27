# Reading AEMO's report format, and folder pages

report <- function(..., lines = c(...)) {
  f <- tempfile(fileext = ".csv")
  writeLines(c("C,NEMP.WORLD,TEST", lines,
               sprintf("C,\"END OF REPORT\",%d", length(lines) + 2L)), f)
  f
}

test_that("a real dispatch file is read table by table", {
  f <- system.file("extdata", "PUBLIC_DISPATCHIS_202611151430.zip", package = "aemo")
  all <- aemo_read_nemweb(f)
  expect_true(all(c("DISPATCH PRICE", "DISPATCH REGIONSUM", "DISPATCH CONSTRAINT") %in% names(all)))
  p <- aemo_read_nemweb(f, "DISPATCH PRICE")
  expect_equal(p, all[["DISPATCH PRICE"]])
  expect_equal(p$rrp, c(129.72, 116.51, -30, -7.76914, -8.00992))
})

test_that("a table that is not there is an error, never another table", {
  f <- system.file("extdata", "PUBLIC_DISPATCHIS_202611151430.zip", package = "aemo")
  expect_error(aemo_read_nemweb(f, "DISPATCH UNIT_SOLUTION"), class = "aemo_missing_table")
  expect_error(aemo_read_nemweb(f, "PRICE"), class = "aemo_bad_argument")
  expect_error(aemo_read_nemweb("no-such-file.zip"), class = "aemo_bad_argument")
})

test_that("quoted commas and line breaks stay inside their field", {
  f <- report("I,A,B,1,ID,NOTE,VALUE",
              "D,A,B,1,1,\"one, two\",3",
              "D,A,B,1,2,\"first line",
              "second line\",4")
  # A field that runs over two lines counts as two in AEMO's closing line
  x <- aemo_read_nemweb(f, "A B")
  expect_equal(x$note, c("one, two", "first line second line"))
  expect_equal(x$value, c(3, 4))
})

test_that("columns added part-way through a file are kept", {
  f <- report("I,A,B,1,ID,OLD", "D,A,B,1,1,10",
              "I,A,B,2,ID,OLD,NEW", "D,A,B,2,2,20,5")
  x <- aemo_read_nemweb(f, "A B")
  expect_equal(x$new, c(NA, 5))
  expect_equal(x$old, c(10, 20))
})

test_that("a file cut short is refused", {
  f <- report("I,A,B,1,ID", "D,A,B,1,1", "D,A,B,1,2")
  x <- readLines(f)
  writeLines(x[-4L], f)
  expect_error(aemo_read_nemweb(f, "A B"), class = "aemo_damaged_file")
  writeLines(x[-5L], f)
  expect_error(aemo_read_nemweb(f, "A B"), class = "aemo_damaged_file")
})

test_that("identifiers stay text and numbers become numbers", {
  f <- report("I,A,B,1,DUID,CONSTRAINTID,VALUE,MIXED,LASTCHANGED",
              "D,A,B,1,0123,45,1.50,7,\"2026/11/15 14:30:00\"",
              "D,A,B,1,0456,46,,x,\"2026/11/15 14:35:00\"")
  x <- aemo_read_nemweb(f, "A B")
  expect_equal(x$duid, c("0123", "0456"))
  expect_equal(x$constraintid, c("45", "46"))
  expect_equal(x$value, c(1.5, NA))
  expect_equal(x$mixed, c("7", "x"))
  expect_equal(attr(x$lastchanged, "tzone"), "Australia/Brisbane")
})

test_that("folder pages are read", {
  # Copied from https://nemweb.com.au/Reports/Current/STTM/ on 27 December 2026
  html <- paste0(
    "<html><head><title>nemweb.com.au - /Reports/Current/STTM/</title></head><body>",
    "<H1>nemweb.com.au - /Reports/Current/STTM/</H1><hr><pre>",
    "<A HREF=\"/Reports/Current/\">[To Parent Directory]</A><br><br>",
    "   Monday, April 27, 2026  5:46 PM        &lt;dir&gt; ",
    "<A HREF=\"/Reports/Current/STTM/Contingency_Gas/\">Contingency_Gas</A><br>",
    " Sunday, December 27, 2026 12:02 AM       185662 ",
    "<A HREF=\"/Reports/Current/STTM/CurrentDay.zip\">CurrentDay.zip</A><br></pre></body></html>")
  x <- aemo_parse_listing(html, "https://nemweb.com.au/Reports/Current/STTM/")
  expect_equal(x$name, c("Contingency_Gas", "CurrentDay.zip"))
  expect_equal(x$is_dir, c(TRUE, FALSE))
  expect_equal(x$size, c(NA, 185662))
  expect_equal(format(x$modified, "%Y-%m-%d %H:%M"), c("2026-04-27 17:46", "2026-12-27 00:02"))
  expect_equal(x$url[2L], "https://nemweb.com.au/Reports/Current/STTM/CurrentDay.zip")
  expect_error(aemo_parse_listing("<html>Service unavailable</html>", "https://nemweb.com.au/x/"),
               class = "aemo_download_error")
})

test_that("times in file names are found", {
  when <- function(x) format(aemo_file_timestamp(x), "%Y-%m-%d %H:%M:%S")
  expect_equal(when("PUBLIC_DISPATCHIS_202612270830_0000000556310370.zip"), "2026-12-27 08:30:00")
  expect_equal(when("PUBLIC_NETWORK_20261227100006_0000000556321447.zip"), "2026-12-27 10:00:06")
  expect_equal(when("PUBLIC_NEXT_DAY_DISPATCH_20261220_0000000555000000.zip"), "2026-12-20 00:00:00")
  expect_true(is.na(aemo_file_timestamp("readme.txt")))
})

test_that("a rollup covers the days in its name", {
  d <- aemo_archive_days(c("PUBLIC_TRADINGIS_20251012_20251018.zip",
                           "PUBLIC_X_20261201.zip", "PUBLIC_X_20261202.zip",
                           "PUBLIC_X_20261205.zip", "PUBLIC_X_20261206.zip"))
  expect_length(d[[1L]], 7L)
  # The missing 3rd and 4th are not credited to the 2nd
  expect_equal(d[[3L]], as.Date("2026-12-02"))
})

test_that("large requests stop before downloading", {
  local_nemweb()
  withr::local_options(aemo.max_download_mb = 0.001)
  expect_error(quietly(aemo_price("SA1", "2026-11-15 14:00", "2026-11-15 15:00")),
               class = "aemo_too_large")
})

test_that("AEMO's timestamps are read as R reads them", {
  x <- c("2026/11/15 14:30:05", "2026/11/15", "2999/12/31 00:00:00", "1998/12/07 04:05:00",
         "1990/01/01 00:00:00", "1900/01/01 00:00:00", "2024/02/29 23:59:59", NA)
  slow <- as.POSIXct(ifelse(nchar(x) == 10L, paste(x, "00:00:00"), x),
                     format = "%Y/%m/%d %H:%M:%S", tz = "Australia/Brisbane")
  expect_equal(aemo_parse_col_time(x), slow)
  expect_equal(attr(aemo_parse_col_time(x), "tzone"), "Australia/Brisbane")
  expect_true(is.na(aemo_parse_col_time("2026/02/30 00:00:00")))
})
