test_that("printing shows where a table came from", {
  x <- new_aemo_tbl(data.frame(a = 1:12), title = "Demo",
                    source = c("https://a", "https://b", "https://c"))
  out <- capture.output(print(x, n = 3))
  expect_match(out[1L], "Demo")
  expect_true(any(grepl("and 2 more files", out)))
  expect_true(any(grepl("9 more rows", out)))
  capture.output(shown <- withVisible(print(x)))
  expect_false(shown$visible)
  expect_identical(shown$value, x)
})

test_that("taking rows or columns keeps the source", {
  x <- new_aemo_tbl(data.frame(a = 1:3, b = 4:6), title = "Demo", source = "https://a")
  expect_equal(attr(x[1:2, ], "aemo_source"), "https://a")
  expect_equal(attr(x["a"], "aemo_title"), "Demo")
  expect_equal(x[["b"]], 4:6)
  expect_equal(x[2, "b"], 5L)
})

test_that("a fingerprint depends on the data and nothing else", {
  a <- data.frame(t = as.POSIXct("2026-01-01", tz = "UTC"), v = 0.1 + 0.2, s = "x")
  b <- a
  attr(b$t, "tzone") <- "Australia/Brisbane"
  b$v <- 0.3
  sha <- function(x) aemo_snapshot(x)$sha256
  expect_match(sha(a), "^[0-9a-f]{64}$")
  expect_equal(sha(a), sha(b))
  # Worked out with Python's hashlib from the text the help page describes
  expect_equal(sha(a), "bb3f5b9b490d26a2d029bb8b171c1472126f5a624724821290368e28c015d862")
  b$v <- 0.31
  expect_false(sha(a) == sha(b))
  expect_false(sha(data.frame(v = NA)) == sha(data.frame(v = "NA")))
  names(a)[2L] <- "w"
  expect_false(sha(a) == sha(data.frame(t = a$t, v = 0.3, s = "x")))
})

test_that("a snapshot has one row for each table", {
  s <- aemo_snapshot(list(aemo_regions(), aemo_price_caps()))
  expect_equal(nrow(s), 2L)
  expect_equal(s$rows, c(5L, 21L))
  expect_error(aemo_snapshot(1), class = "aemo_bad_argument")
  expect_error(aemo_snapshot(list()), class = "aemo_bad_argument")
})

test_that("arguments that are not times are refused", {
  for (bad in list("yesterday", "2026-13-01", "01/02/2026", 5, NULL, NA, c("2026-01-01", "2026-01-02"))) {
    expect_error(aemo_parse_time(bad), class = "aemo_bad_argument")
  }
  day <- as.POSIXct("2026-11-15", tz = "Australia/Brisbane")
  expect_equal(aemo_parse_time("2026-11-15"), day)
  expect_equal(aemo_parse_time(as.Date("2026-11-15")), day)
  expect_equal(aemo_parse_time("2026/11/15 14:30"), day + 14.5 * 3600)
  expect_equal(aemo_parse_time("2026-11-15T00:00:00Z"), day + 10 * 3600)
})
