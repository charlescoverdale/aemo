# Expected values were read from AEMO's files with Python, not this package.

t_ <- function(x) as.POSIXct(x, tz = "Australia/Brisbane")
at <- function(df, time, region = NULL, col = "settlementdate") {
  keep <- df[[col]] == t_(time)
  if (!is.null(region)) keep <- keep & df$regionid == region
  as.data.frame(df)[keep, , drop = FALSE]
}

test_that("prices come from the monthly archive when it has the month", {
  local_nemweb()
  p <- quietly(aemo_price(c("SA1", "NSW1"), "2026-11-15 14:00", "2026-11-15 15:00"))
  expect_s3_class(p, "aemo_tbl")
  # Intervals that end after 14:00, up to and including 15:00
  expect_equal(nrow(p), 24L)
  expect_equal(range(p$settlementdate), t_(c("2026-11-15 14:05", "2026-11-15 15:00")))
  expect_equal(attr(p$settlementdate, "tzone"), "Australia/Brisbane")
  expect_equal(at(p, "2026-11-15 14:05", "SA1")$rrp, -85.02)
  expect_equal(unique(p$intervention), 0)
  expect_match(attr(p, "aemo_source"), "DISPATCHPRICE")
})

test_that("recent prices come from daily files and join up over midnight", {
  local_nemweb()
  p <- quietly(aemo_price("NSW1", "2026-12-20 23:45", "2026-12-21 00:15"))
  expect_equal(p$rrp, c(92.23071, 90.6134, 84.60508, 81.94423, 91.29623, 87.09244))
  expect_equal(p$settlementdate,
               seq(t_("2026-12-20 23:50"), by = 300, length.out = 6L))
  expect_length(attr(p, "aemo_source"), 2L)
})

test_that("the last hour comes from single files", {
  local_nemweb()
  p <- quietly(aemo_price("VIC1", "2026-12-27 10:19", "2026-12-27 10:29"))
  expect_equal(p$rrp, c(-5.03, 0))
})

test_that("intervention keeps the pricing run unless both are asked for", {
  local_nemweb()
  both <- quietly(aemo_price("SA1", "2019-03-10 07:20", "2019-03-10 07:45",
                             intervention = TRUE))
  expect_equal(both$intervention, c(0, 0, 0, 1, 0, 1, 0, 1))
  expect_equal(at(both, "2019-03-10 07:45")$rrp, c(85.69337, 84.7106))
  one <- quietly(aemo_price("SA1", "2019-03-10 07:20", "2019-03-10 07:45"))
  expect_equal(one$rrp, c(72.63462, 70.58952, 65.47524, 72.93063, 85.69337))
})

test_that("30-minute prices change source on 1 October 2021", {
  local_nemweb()
  p <- quietly(aemo_price("NSW1", "2021-09-30 23:00", "2021-10-01 01:00",
                          interval = "30min"))
  expect_equal(p$settlementdate,
               seq(t_("2021-09-30 23:30"), by = 1800, length.out = 4L))
  # AEMO's own trading prices, then the mean of six five-minute prices
  first <- mean(c(43.64049, 54.7407, 62.43194, 55.01017, 54.54025, 55.01011))
  second <- mean(c(55.01021, 55.00985, 55.01015, 55.01015, 55.01015, 54.8981))
  expect_equal(p$rrp, c(48.83, 48.1, first, second))
  expect_match(attr(p, "aemo_source")[1L], "TRADINGPRICE")
})

test_that("a half-hour needs all six prices", {
  times <- t_("2026-11-15 00:00") + 300 * c(1:6, 7:11)
  df <- data.frame(settlementdate = times, regionid = "SA1", rrp = c(1:6, 7:11))
  out <- aemo_mean_30min(df, "rrp")
  expect_equal(out$rrp, 3.5)
  expect_equal(out$settlementdate, t_("2026-11-15 00:30"))
})

test_that("ancillary service prices have a column for each service", {
  local_nemweb()
  f <- quietly(aemo_fcas("SA1", "2026-11-15 14:00", "2026-11-15 14:15"))
  expect_equal(f$raiseregrrp, c(4.1, 4.1, 3.46))
  expect_true(all(paste0(AEMO_FCAS_SERVICES, "rrp") %in% names(f)))
  one <- quietly(aemo_fcas("SA1", "2026-11-15 14:00", "2026-11-15 14:15",
                           service = "raisereg"))
  expect_named(one, c("settlementdate", "regionid", "raiseregrrp", "intervention"))
  # One-second services started in October 2023
  old <- quietly(aemo_fcas("NSW1", "2021-10-01", "2021-10-01 01:00"))
  expect_true(all(is.na(old$raise1secrrp)))
  expect_false(anyNA(old$raise6secrrp))
})

test_that("times given with another clock are converted", {
  local_nemweb()
  utc <- as.POSIXct("2026-12-20 13:45", tz = "UTC")
  p <- quietly(aemo_price("NSW1", utc, utc + 1800))
  expect_equal(p$rrp[1L], 92.23071)
})

test_that("bad arguments are refused before anything is downloaded", {
  log <- local_nemweb()
  expect_error(aemo_price("WA1", "2026-11-15", "2026-11-16"), class = "aemo_bad_argument")
  expect_error(aemo_price("SA1", "2026-11-16", "2026-11-15"), class = "aemo_bad_argument")
  expect_error(aemo_price("SA1", "15/11/2026", "2026-11-16"), class = "aemo_bad_argument")
  expect_error(aemo_price("SA1", NA, "2026-11-16"), class = "aemo_bad_argument")
  expect_error(aemo_price("SA1", "2026-11-15 14:01", "2026-11-15 14:20", "30min"),
               class = "aemo_bad_argument")
  expect_error(aemo_price("SA1", "2026-11-15", "2026-11-16", "30min", intervention = TRUE),
               class = "aemo_bad_argument")
  expect_error(aemo_fcas("SA1", "2026-11-15", "2026-11-16", service = "RAISE"),
               class = "aemo_bad_argument")
  expect_length(log$urls, 0L)
})

test_that("a period nobody holds is an error that says why", {
  local_nemweb()
  expect_error(quietly(aemo_price("SA1", "2030-01-01", "2030-01-02")),
               "not happened yet", class = "aemo_no_data")
  expect_error(quietly(aemo_price("SA1", "2012-01-01", "2012-01-02")),
               "from January 2015", class = "aemo_no_data")
})
