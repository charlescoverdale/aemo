test_that("total demand is the dispatch figure", {
  local_nemweb()
  d <- quietly(aemo_demand("SA1", "2026-12-20 23:55", "2026-12-21 00:05"))
  expect_equal(d$demand_mw, c(1547.33, 1548.38))
  expect_equal(d$demand_and_nonschedgen, c(1560.86, 1560.29))
})

test_that("operational demand comes from its own report", {
  local_nemweb()
  d <- quietly(aemo_demand("SA1", "2026-12-15 11:00", "2026-12-15 13:00", "operational"))
  expect_equal(d$demand_mw, c(811, 724, 737, 758))
  expect_equal(as.numeric(diff(d$settlementdate), units = "mins"), rep(30, 3))
  less <- quietly(aemo_demand("SA1", "2026-12-15 11:00", "2026-12-15 13:00",
                              "operational_less_snsg"))
  expect_equal(less$demand_mw, c(811, 724, 737, 758))
  expect_match(attr(less, "aemo_source")[1L], "LESS_SNSG")
})

test_that("the measure that was never native demand is gone", {
  expect_error(aemo_demand("SA1", "2026-12-15", "2026-12-16", "native"),
               class = "aemo_removed")
})

test_that("rooftop solar has one estimate for each half-hour", {
  local_nemweb()
  all <- quietly(aemo_rooftop_pv("SA1", "2026-12-15 11:00", "2026-12-15 12:00",
                                 estimates = "all"))
  expect_setequal(all$type, c("MEASUREMENT", "SATELLITE"))
  expect_equal(nrow(all), 4L)
  best <- quietly(aemo_rooftop_pv("SA1", "2026-12-15 11:00", "2026-12-15 12:00"))
  expect_equal(best$power, c(1821.791, 1920.494))
  expect_equal(unique(best$type), "MEASUREMENT")
})

test_that("a missing measurement falls back to the satellite estimate", {
  time <- as.POSIXct("2026-12-15 12:00", tz = "Australia/Brisbane")
  df <- data.frame(settlementdate = time, regionid = "SA1",
                   power = c(NA, 100), type = c("MEASUREMENT", "SATELLITE"))
  expect_equal(aemo_best_rooftop(df)$power, 100)
})

test_that("rooftop forecasts keep the time they were made", {
  local_nemweb()
  f <- quietly(aemo_rooftop_pv("SA1", "2026-12-15 11:00", "2026-12-15 11:30",
                               type = "forecast"))
  expect_equal(length(unique(f$version_datetime)), 1L)
  expect_true(all(f$settlementdate >= f$version_datetime))
})
