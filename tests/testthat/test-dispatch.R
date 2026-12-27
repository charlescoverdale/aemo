test_that("unit output and targets line up", {
  local_nemweb()
  d <- quietly(aemo_dispatch_units(c("BW01", "HPR1"), "2026-12-20 23:45",
                                   "2026-12-21 00:15", "both"))
  bw <- d[d$duid == "BW01", ]
  expect_equal(bw$scadavalue, c(643.747620, 635.812930, 628.293270, 634.006290,
                                619.797060, 603.512630))
  expect_equal(bw$totalcleared, c(635, 635, 635, 619.00629, 604.79706, 588.51263))
  # The metered figure is for the start of the interval, as is INITIALMW
  expect_equal(bw$scadavalue, bw$initialmw, tolerance = 1e-6)
  s <- quietly(aemo_dispatch_units("bw01", "2026-12-20 23:45", "2026-12-21 00:15"))
  expect_equal(s$scadavalue, bw$scadavalue)
})

test_that("a unit AEMO does not know gives a warning", {
  local_nemweb()
  expect_warning(quietly(aemo_dispatch_units("NOTAUNIT", "2026-12-20 23:45",
                                             "2026-12-21 00:15")),
                 class = "aemo_unknown_code")
})

test_that("ancillary service amounts are returned", {
  local_nemweb()
  e <- quietly(aemo_fcas_enablement("LDBESS1", "2026-12-20 23:45", "2026-12-21 00:15"))
  expect_equal(e$raise6sec, c(74.82885, 59.35777, 50, 50, 50, 50))
  expect_equal(e$raise5min, c(35, 34, 33, 33, 32, 31))
  expect_equal(e$lowerreg, rep(0, 6))
})

test_that("targets and flows come from the physical run", {
  time <- as.POSIXct("2019-03-10 07:45", tz = "Australia/Brisbane")
  df <- data.frame(settlementdate = time, duid = c("A", "A", "B"),
                   intervention = c(0, 1, 0), totalcleared = c(10, 20, 5))
  out <- aemo_physical_run(df, c("settlementdate", "duid"))
  expect_equal(sort(out$totalcleared), c(5, 20))
})

test_that("flows have the metered figure and the target", {
  local_nemweb()
  f <- quietly(aemo_interconnector("V-SA", "2026-12-20 23:55", "2026-12-21 00:05"))
  expect_equal(f$meteredmwflow, c(368.35938, 332.64063))
  expect_equal(f$mwflow, c(368.35094, 338.72105))
  expect_equal(f$exportlimit, c(600, 600))
  expect_equal(f$importlimit, c(-600, -600))
  all <- quietly(aemo_interconnector(NULL, "2026-12-20 23:55", "2026-12-21 00:05"))
  expect_setequal(all$interconnectorid, aemo_interconnectors()$interconnector_id)
})

test_that("binding constraints keep both signs of shadow price", {
  local_nemweb()
  b <- quietly(aemo_constraints("2026-12-20 23:45", "2026-12-21 00:15"))
  expect_true(all(abs(b$marginalvalue) >= 0.01))
  expect_true(any(b$marginalvalue < 0))
  low <- b[which.min(b$marginalvalue), ]
  expect_equal(low$constraintid, "N^^N_NIL_LTWG")
  expect_equal(low$marginalvalue, -14.77005)
  expect_equal(low$rhs, -203.33592)
  every <- quietly(aemo_constraints("2026-12-20 23:45", "2026-12-21 00:15",
                                    min_marginal_value = 0))
  expect_gt(nrow(every), nrow(b))
  one <- quietly(aemo_constraints("2026-12-20 23:45", "2026-12-21 00:15",
                                  constraint_id = "N^^N_NIL_LTWG"))
  expect_equal(unique(one$constraintid), "N^^N_NIL_LTWG")
})

test_that("definitions are the version in force", {
  local_nemweb()
  b <- data.frame(constraintid = "F_T_NIL_MINP_R6", genconid_versionno = 1,
                  genconid_effectivedate = aemo_parse_time("2026-05-01"))
  g <- quietly(aemo_gencon(b))
  expect_equal(g$constrainttype, ">=")
  expect_equal(g$constraintvalue, 35)
  expect_equal(g$effectivedate, aemo_parse_time("2026-05-01"))
  s <- quietly(aemo_spd_constraints("region", b))
  expect_equal(s$regionid, "TAS1")
  expect_equal(s$bidtype, "RAISE6SEC")
  expect_equal(s$factor, 1)
})

test_that("a name gives the newest version", {
  local_nemweb()
  # Written twice in November 2026, for the 3rd and the 4th
  g <- quietly(aemo_gencon("N^^N_NIL_LTWG"))
  expect_equal(g$effectivedate, aemo_parse_time("2026-11-04"))
  expect_equal(g$constraintvalue, 1300)
  expect_equal(nrow(quietly(aemo_gencon("N^^N_NIL_LTWG", type = "GE"))), 0L)
})

test_that("a definition not out yet is reported as such", {
  local_nemweb()
  b <- data.frame(constraintid = "N^^N_NIL_LTWG", genconid_versionno = 1,
                  genconid_effectivedate = aemo_parse_time("2026-12-12"))
  expect_warning(g <- quietly(aemo_gencon(b)), "newest file is for 2026-11",
                 class = "aemo_unknown_code")
  expect_equal(nrow(g), 0L)
  expect_true(all(c("genconid", "description") %in% names(g)))
  expect_warning(quietly(aemo_gencon("NOT_A_CONSTRAINT", months = 1)),
                 "Searched 1 month back", class = "aemo_unknown_code")
})

test_that("constraint arguments are checked", {
  expect_error(aemo_gencon("X", type = "<"), class = "aemo_bad_argument")
  expect_error(aemo_gencon("X", months = 0), class = "aemo_bad_argument")
  expect_error(aemo_constraints("2026-12-20", "2026-12-21", min_marginal_value = -1),
               class = "aemo_bad_argument")
  local_nemweb()
  expect_error(quietly(aemo_gencon(data.frame(x = 1))), class = "aemo_bad_argument")
})
