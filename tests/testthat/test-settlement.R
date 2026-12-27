test_that("settlement gives the final run and says when it was made", {
  local_nemweb()
  s <- quietly(aemo_settlement("residues", "2026-10-15", "2026-10-15 00:30"))
  expect_equal(unique(s$run), 8)
  one <- s[s$interconnectorid == "V-SA" &
             s$interval_datetime == as.POSIXct("2026-10-15 00:05", tz = "Australia/Brisbane"), ]
  expect_equal(one$regionid, c("SA1", "VIC1"))
  expect_equal(one$flow_mwh, c(6.546026, -6.821026))
  expect_equal(one$losses_mwh, c(0.275, 0.275))
  expect_equal(one$surplusvalue, c(0, -0.62233))
  expect_equal(nrow(s), 7L * 2L * 6L)
})

test_that("the other settlement tables work the same way", {
  local_nemweb()
  first <- as.POSIXct("2026-10-15 00:05", tz = "Australia/Brisbane")
  e <- quietly(aemo_settlement("energy", "2026-10-15", "2026-10-15 00:30"))
  one <- e[e$regionid == "SA1" & e$interval_datetime == first, ]
  expect_equal(one$run, 7)
  expect_equal(one$ace_mwh, -112.78288908)
  expect_equal(one$total_amount, -833.52754103)
  f <- quietly(aemo_settlement("fcas_recovery", "2026-10-15", "2026-10-15 00:30"))
  one <- f[f$regionid == "SA1" & f$interval_datetime == first & f$bidtype == "LOWER5MIN", ]
  expect_equal(one$regionrecoveryamount, 0.03023423)
  a <- quietly(aemo_settlement("ancillary", "2026-10-15", "2026-10-15 00:30"))
  one <- a[a$regionid == "SA1" & a$interval_datetime == first, ]
  expect_equal(one$paymentamount[one$paymenttype == "AVAILABILITY"], 30.63333333)
})

test_that("a revision is used where the first runs were never filed", {
  local_nemweb()
  s <- quietly(aemo_settlement("residues", "2024-03-15", "2024-03-15 00:30"))
  one <- s[s$interconnectorid == "NSW1-QLD1" & s$regionid == "NSW1", ][1L, ]
  expect_equal(one$run, 9)
  expect_equal(one$surplusvalue, 1074.70484)
})

test_that("the right monthly files are chosen", {
  d <- function(x) as.Date(x)
  # One file a month, except May 2021 to December 2023
  expect_equal(aemo_run_months("residues", d("2018-06-10")), d(c("2018-06-01", "2018-07-01")))
  expect_equal(aemo_run_months("residues", d("2022-06-15")), d("2022-12-01"))
  expect_equal(aemo_run_months("residues", d("2023-12-28")), d(c("2023-12-01", "2024-02-01")))
  expect_equal(aemo_run_months("residues", d("2021-04-10")), d(c("2021-04-01", "2021-12-01")))
  # Energy files repeat everything until July 2026
  expect_equal(aemo_run_months("energy", d("2024-06-02")), d("2024-07-01"))
  expect_equal(aemo_run_months("energy", d("2026-08-01")), d("2026-07-01"))
  expect_equal(aemo_run_months("energy", d("2026-10-01")), d("2026-09-01"))
  expect_equal(aemo_run_months("energy", d("2026-10-02")), d("2026-10-01"))
  expect_length(aemo_revision_months(as.Date(character(0))), 0L)
})

test_that("tables that were never public are refused", {
  log <- local_nemweb()
  expect_error(aemo_settlement("cashflow", "2026-10-15", "2026-10-16"), class = "aemo_removed")
  expect_error(aemo_settlement("energy", "2023-10-15", "2023-10-16"), class = "aemo_no_data")
  expect_length(log$urls, 0L)
})
