# Expected figures were read from AEMO's files with Python, not with this package.

test_that("total demand is the dispatch figure", {
  local_nemweb()
  d <- quietly(aemo_demand("SA1", "2026-12-20 23:55", "2026-12-21 00:05"))
  expect_equal(d$demand_mw, c(1547.33, 1548.38))
  expect_equal(d$demand_and_nonschedgen, c(1560.86, 1560.29))
})

test_that("operational demand comes from its own reports", {
  local_nemweb()
  d <- quietly(aemo_demand("SA1", "2026-12-15 11:00", "2026-12-15 13:00", "operational"))
  expect_equal(d$demand_mw, c(811, 724, 737, 758))
  expect_equal(d$settlementdate, seq(market("2026-12-15 11:30"), by = 1800, length.out = 4L))
  less <- quietly(aemo_demand("SA1", "2026-12-15 11:00", "2026-12-15 13:00", "operational_less_snsg"))
  expect_equal(less$demand_mw, c(811, 724, 737, 758))
  expect_match(attr(less, "aemo_source")[1L], "LESS_SNSG")
  expect_named(less, names(d))
})

test_that("a measure that does not exist is refused", {
  expect_error(aemo_demand("SA1", "2026-12-15", "2026-12-16", "native"), "has been removed")
  expect_error(aemo_demand("SA1", "2026-12-15", "2026-12-16", "gross"), "total", class = "aemo_bad_argument")
  expect_error(aemo_demand("SA1", "2024-07-01", "2024-07-02", "operational"), "from 2024-08-01",
               class = "aemo_no_data")
})
