test_that("the newest half-hourly forecast is the default", {
  local_nemweb()
  f <- quietly(aemo_predispatch("SA1"))
  expect_equal(nrow(f), 35L)
  # Run 14 of the market day is the one for the half-hour ending 11:00
  expect_equal(unique(f$run_datetime),
               as.POSIXct("2026-12-27 11:00", tz = "Australia/Brisbane"))
  expect_equal(f$rrp[1:3], c(-5.79132, 0.00028, -4.59224))
  same <- quietly(aemo_predispatch("SA1", run_datetime = "2026-12-27 11:00"))
  expect_equal(same$rrp, f$rrp)
  d <- quietly(aemo_predispatch("SA1", measure = "demand"))
  expect_equal(d$interval_datetime, f$interval_datetime)
})

test_that("a run that does not exist is an error, not the nearest one", {
  local_nemweb()
  expect_error(quietly(aemo_predispatch("SA1", run_datetime = "2026-12-27 10:50")),
               class = "aemo_bad_argument")
  expect_error(quietly(aemo_predispatch("SA1", run_datetime = "2030-01-01 10:30")),
               class = "aemo_no_data")
  expect_error(quietly(aemo_predispatch("SA1", start = "2026-12-27")),
               class = "aemo_bad_argument")
})

test_that("a file that cannot be read is reported", {
  # The folder lists the 10:30 run but the test copy does not hold it
  local_nemweb()
  expect_warning(f <- quietly(aemo_predispatch("SA1", "2026-12-27 10:00", "2026-12-27 11:00")),
                 "1 NEMweb file could not be read", class = "aemo_partial_download")
  expect_equal(unique(f$run_datetime), aemo_parse_time("2026-12-27 11:00"))
  expect_error(quietly(aemo_predispatch("SA1", run_datetime = "2026-12-27 10:30")),
               class = "aemo_http_404")
})

test_that("run numbers become times", {
  df <- data.frame(predispatchseqno = c("2026122701", "2026122748"))
  expect_equal(aemo_add_run_time(df)$run_datetime,
               as.POSIXct(c("2026-12-27 04:30", "2026-12-28 04:00"),
                          tz = "Australia/Brisbane"))
})

test_that("five-minute forecasts look an hour ahead", {
  local_nemweb()
  f <- quietly(aemo_predispatch("SA1", horizon = "p5min"))
  expect_equal(nrow(f), 12L)
  expect_equal(f$rrp[1:3], c(-3.05, -4.21996, -3.05))
  expect_equal(as.numeric(diff(range(f$interval_datetime)), units = "mins"), 55)
})

test_that("supply outlooks have one row for each region and period", {
  local_nemweb()
  s <- quietly(aemo_pasa("short", "SA1"))
  expect_equal(nrow(s), 288L)
  expect_false(anyDuplicated(s$interval_datetime) > 0L)
  row <- s[s$interval_datetime == as.POSIXct("2026-12-28 04:30", tz = "Australia/Brisbane"), ]
  expect_equal(row$demand50, 1313)
  expect_equal(row$surplusreserve, 1423.42)
  m <- quietly(aemo_pasa("medium", "SA1"))
  expect_equal(nrow(m), 729L)
  expect_equal(m$demand[1:3], c(1677.72, 1649.4, 1617.96))
  expect_s3_class(m$day, "Date")
})
