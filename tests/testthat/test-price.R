# Expected figures were read from AEMO's files with Python, not with this package.

test_that("prices of a past month come from the monthly archive", {
  local_nemweb()
  p <- quietly(aemo_price(c("SA1", "NSW1"), "2026-11-15 14:00", "2026-11-15 15:00"))
  # Intervals that end after 14:00, up to and including 15:00
  expect_equal(nrow(p), 24L)
  expect_equal(range(p$settlementdate), market(c("2026-11-15 14:05", "2026-11-15 15:00")))
  expect_equal(attr(p$settlementdate, "tzone"), "Australia/Brisbane")
  expect_equal(p$rrp[p$regionid == "SA1"][1L], -85.02)
  expect_match(attr(p, "aemo_source"), "DISPATCHPRICE")
})

test_that("recent prices come from daily files and join up over midnight", {
  local_nemweb()
  p <- quietly(aemo_price("nsw", "2026-12-20 23:45", "2026-12-21 00:15"))
  expect_equal(p$rrp, c(92.23071, 90.6134, 84.60508, 81.94423, 91.29623, 87.09244))
  expect_equal(p$settlementdate, seq(market("2026-12-20 23:50"), by = 300, length.out = 6L))
  # The same moment on another clock
  utc <- as.POSIXct("2026-12-20 13:45", tz = "UTC")
  expect_equal(quietly(aemo_price("NSW1", utc, utc + 1800))$rrp, p$rrp)
})

test_that("the last hour comes from five-minute files", {
  local_nemweb()
  expect_equal(quietly(aemo_price("VIC1", "2026-12-27 10:19", "2026-12-27 10:29"))$rrp, c(-5.03, 0))
})

test_that("an intervention gives the pricing run unless both are asked for", {
  local_nemweb()
  both <- quietly(aemo_price("SA1", "2019-03-10 07:20", "2019-03-10 07:45", intervention = TRUE))
  expect_equal(both$intervention, c(0, 0, 0, 1, 0, 1, 0, 1))
  expect_equal(both$rrp[7:8], c(85.69337, 84.7106))
  one <- quietly(aemo_price("SA1", "2019-03-10 07:20", "2019-03-10 07:45"))
  expect_equal(one$rrp, c(72.63462, 70.58952, 65.47524, 72.93063, 85.69337))
})

test_that("half-hour prices change source on 1 October 2021", {
  local_nemweb()
  p <- quietly(aemo_price("NSW1", "2021-09-30 23:00", "2021-10-01 01:00", interval = "30min"))
  expect_equal(p$settlementdate, seq(market("2021-09-30 23:30"), by = 1800, length.out = 4L))
  # AEMO's own half-hour prices, then the mean of six five-minute prices
  first <- mean(c(43.64049, 54.7407, 62.43194, 55.01017, 54.54025, 55.01011))
  second <- mean(c(55.01021, 55.00985, 55.01015, 55.01015, 55.01015, 54.8981))
  expect_equal(p$rrp, c(48.83, 48.1, first, second))
})

test_that("a half-hour that lacks a price is left out", {
  df <- data.frame(settlementdate = market("2026-11-15") + 300 * 1:11, regionid = "SA1", rrp = 1:11)
  out <- aemo_mean_of_six(df, "rrp")
  expect_equal(out$rrp, 3.5)
  expect_equal(out$settlementdate, market("2026-11-15 00:30"))
})

test_that("frequency control prices have a column for each service", {
  local_nemweb()
  f <- quietly(aemo_price("SA1", "2026-11-15 14:00", "2026-11-15 14:15", market = "fcas"))
  expect_equal(f$raiseregrrp, c(4.1, 4.1, 3.46))
  expect_false(anyNA(f$raise1secrrp))
})

test_that("one-second prices that AEMO's archive leaves out give a warning", {
  local_nemweb()
  # The services began at 13:00 on 9 October 2023.
  expect_silent(quietly(aemo_price("SA1", "2023-10-09 12:50", "2023-10-09 13:00", market = "fcas")))
  expect_warning(
    f <- quietly(aemo_price("SA1", "2023-10-09 12:55", "2023-10-09 13:05", market = "fcas")),
    "one-second", class = "aemo_incomplete")
  expect_true(all(is.na(f$raise1secrrp)))
  expect_false(anyNA(f$raise6secrrp))
})
