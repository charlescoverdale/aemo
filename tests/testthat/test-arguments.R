test_that("bad arguments stop before anything is downloaded", {
  site <- local_nemweb()
  bad <- function(...) expect_error(aemo_price(...), class = "aemo_bad_argument")
  bad("WA1", "2026-11-15", "2026-11-16")
  bad(1, "2026-11-15", "2026-11-16")
  bad(character(0), "2026-11-15", "2026-11-16")
  bad("SA1")
  bad("SA1", "2026-11-16", "2026-11-15")
  bad("SA1", "2026-11-15", "2026-11-15")
  bad("SA1", "2026-11-15 14:01", "2026-11-15 14:20", "30min")
  bad("SA1", "2026-11-15", "2026-11-16", "hourly")
  bad("SA1", "2026-11-15", "2026-11-16", intervention = NA)
  bad("SA1", "2026-11-15", "2026-11-16", "30min", intervention = TRUE)
  expect_error(aemo_dispatch_units(c("BW01", NA), "2026-11-15", "2026-11-16"),
               "duid", class = "aemo_bad_argument")
  expect_error(aemo_interconnector("", "2026-11-15", "2026-11-16"), "flow", class = "aemo_bad_argument")
  expect_length(site$asked, 0L)
})

test_that("times are read in market time, and anything else is refused", {
  day <- market("2026-11-15")
  expect_equal(aemo_check_time("2026-11-15", "start"), day)
  expect_equal(aemo_check_time(as.Date("2026-11-15"), "start"), day)
  expect_equal(aemo_check_time("2026/11/15 14:30", "start"), day + 14.5 * 3600)
  expect_equal(aemo_check_time("2026-11-15T00:00:00Z", "start"), day + 10 * 3600)
  for (x in list("yesterday", "2026-13-01", "01/02/2026", 5, NULL, NA, as.Date(NA), list(day),
                 c("2026-01-01", "2026-01-02"))) {
    expect_error(aemo_check_time(x, "start"), "`start`", class = "aemo_bad_argument")
  }
})
