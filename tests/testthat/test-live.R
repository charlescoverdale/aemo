# These use the internet, and run only when LIVE_CHECKS is "true". Each checks a
# figure from AEMO's archive that no longer changes, and that new data arrive.

local_live <- function(env = parent.frame()) {
  withr::local_options(aemo.cache_dir = withr::local_tempdir(.local_envir = env),
                       aemo.throttle_delay = 1.5, .local_envir = env)
}

test_that("prices are still there", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_live()
  p <- quietly(aemo_price("SA1", "2019-03-10 07:30", "2019-03-10 07:45"))
  expect_equal(p$rrp, c(65.47524, 72.93063, 85.69337))
  now <- Sys.time()
  new <- quietly(aemo_price("NSW1", now - 3600, now))
  expect_lt(as.numeric(difftime(now, max(new$settlementdate), units = "mins")), 30)
})

test_that("demand is still there", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_live()
  d <- quietly(aemo_demand("SA1", "2026-11-15 14:00", "2026-11-15 14:30", "operational"))
  expect_equal(d$demand_mw, 27)
  now <- Sys.time()
  for (measure in c("total", "operational", "operational_less_snsg")) {
    new <- quietly(aemo_demand("SA1", now - 3 * 3600, now, measure))
    expect_lt(as.numeric(difftime(now, max(new$settlementdate), units = "mins")), 100)
  }
})

test_that("output and targets of units are still there", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_live()
  day <- as.Date(Sys.time() - 3 * 86400, tz = "Australia/Brisbane")
  u <- quietly(aemo_dispatch_units("BW01", day, day + 1, "both"))
  expect_equal(nrow(u), 288L)
  expect_false(anyNA(u$scadavalue))
  expect_false(anyNA(u$totalcleared))
})

test_that("flows are still there", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_live()
  f <- quietly(aemo_interconnector("V-SA", "2019-03-10 07:40", "2019-03-10 07:45"))
  expect_equal(f$mwflow, 503.79533)
  now <- Sys.time()
  new <- quietly(aemo_interconnector("V-SA", now - 3600, now))
  expect_lt(as.numeric(difftime(now, max(new$settlementdate), units = "mins")), 30)
})

test_that("the register of units is still there", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  local_live()
  u <- expect_silent(quietly(aemo_units()))
  expect_gt(sum(u$count_capacity), 400)
  old <- quietly(aemo_units("2022-01-01"))
  expect_equal(sum(old$maxcapacity[old$stationid == "LIDDELL"]), 2230)
})
