# Expected figures were read from AEMO's files with Python, not with this package.

test_that("output and targets of units line up", {
  local_nemweb()
  d <- quietly(aemo_dispatch_units(c("BW01", "HPR1"), "2026-12-20 23:45", "2026-12-21 00:15", "both"))
  bw <- d[d$duid == "BW01", ]
  expect_equal(bw$scadavalue, c(643.74762, 635.81293, 628.29327, 634.00629, 619.79706, 603.51263))
  expect_equal(bw$totalcleared, c(635, 635, 635, 619.00629, 604.79706, 588.51263))
  # The metered figure is for the start of the interval, as is INITIALMW.
  expect_equal(bw$scadavalue, bw$initialmw, tolerance = 1e-6)
  s <- quietly(aemo_dispatch_units("bw01", "2026-12-20 23:45", "2026-12-21 00:15"))
  expect_equal(s$scadavalue, bw$scadavalue)
})

test_that("flows have the metered figure and the target", {
  local_nemweb()
  f <- quietly(aemo_interconnector("V-SA", "2026-12-20 23:55", "2026-12-21 00:05"))
  expect_equal(f$meteredmwflow, c(368.35938, 332.64063))
  expect_equal(f$mwflow, c(368.35094, 338.72105))
  expect_equal(f$exportlimit, c(600, 600))
  expect_equal(f$importlimit, c(-600, -600))
})

test_that("an intervention gives the physical run unless both are asked for", {
  local_nemweb()
  both <- quietly(aemo_interconnector("V-SA", "2019-03-10 07:35", "2019-03-10 07:45", intervention = TRUE))
  one <- quietly(aemo_interconnector("V-SA", "2019-03-10 07:35", "2019-03-10 07:45"))
  expect_equal(both$intervention, c(0, 1, 0, 1))
  expect_equal(both$mwflow, c(477.03231, 478.23466, 528.54701, 503.79533))
  expect_equal(one$mwflow, c(478.23466, 503.79533))
})

test_that("a code that is not in the files is never passed over", {
  local_nemweb()
  start <- "2026-12-20 23:45"
  end <- "2026-12-21 00:15"
  expect_error(quietly(aemo_dispatch_units("BW99", start, end)), "BW99", class = "aemo_unknown_code")
  expect_error(quietly(aemo_interconnector("QNI", start, end)), "NSW1-QLD1", class = "aemo_unknown_code")
  expect_warning(u <- quietly(aemo_dispatch_units(c("BW01", "BW99"), start, end)), "BW99",
                 class = "aemo_unknown_code")
  expect_equal(unique(u$duid), "BW01")
})
