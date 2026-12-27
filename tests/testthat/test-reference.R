test_that("the bundled tables agree with each other", {
  r <- aemo_regions()
  i <- aemo_interconnectors()
  expect_equal(r$region, c("NSW1", "QLD1", "SA1", "TAS1", "VIC1")[match(r$region, r$region)])
  expect_true(all(c(i$from_region, i$to_region) %in% r$region))
  expect_false(anyDuplicated(i$interconnector_id) > 0L)
  expect_null(attr(r, "aemo_retrieved"))
})

test_that("the register has one row for each unit on the day", {
  local_nemweb()
  u <- quietly(aemo_units("2026-12-01"))
  expect_false(anyDuplicated(u$duid) > 0L)
  bw <- u[u$duid == "BW01", ]
  expect_equal(bw$regionid, "NSW1")
  expect_equal(bw$connectionpointid, "NBAY1")
  expect_true(bw$count_capacity)
  # Entries that stand for reserves, or for machines counted elsewhere
  expect_false(u$count_capacity[u$duid == "RT_NSW1"])
  expect_false(u$count_capacity[u$duid == "MURR1-1"])
  expect_true(u$count_capacity[u$duid == "MURRAY"])
  expect_equal(u$registeredcapacity[u$duid == "RT_NSW1"], 3000)
  expect_error(quietly(aemo_units("1990-01-01")), class = "aemo_no_data")
})

test_that("participants come with their units", {
  local_nemweb()
  p <- quietly(aemo_participants("2026-12-01"))
  expect_true("BW01" %in% p$duid)
  expect_false(is.na(p$name[p$duid == "BW01"]))
})

test_that("loss factors are the ones for the year asked for", {
  local_nemweb()
  m <- quietly(aemo_mlf("2025-26", duid = c("BW01", "HPR1")))
  expect_equal(m$mlf[m$duid == "BW01"], 0.9637)
  expect_equal(m$mlf[m$duid == "HPR1"], 0.9806)
  # By connection point, from another AEMO file
  all <- quietly(aemo_mlf("2025-26"))
  expect_equal(all$mlf[all$connectionpointid == "NBAY1"], 0.9637)
  d <- quietly(aemo_dlf("2025-26", duid = c("BW01", "HPR1")))
  expect_equal(d$dlf, c(1, 1))
  now <- quietly(aemo_mlf(duid = "BW01"))
  expect_equal(now$financial_year, "2026-27")
  expect_equal(now$mlf, 0.9623)
})

test_that("older loss factors are pieced together from monthly changes", {
  local_nemweb()
  m <- quietly(aemo_mlf("2018-19"))
  m <- m[m$connectionpointid == "NBAY1", ]
  expect_equal(m$mlf, 0.9538)
  expect_equal(m$duid, "BW01")
  expect_equal(m$effectivedate, as.Date("2018-07-01"))
  expect_error(quietly(aemo_mlf("2012-13")), "2015-16", class = "aemo_no_data")
})

test_that("financial years are checked", {
  expect_error(aemo_mlf("2025"), class = "aemo_bad_argument")
  expect_error(aemo_mlf("2025-27"), class = "aemo_bad_argument")
  expect_equal(aemo_fy_label(as.Date(c("2026-06-30", "2026-07-01", "1999-12-31"))),
               c("2025-26", "2026-27", "1999-00"))
  expect_silent(aemo_validate_fy("1999-00"))
})

test_that("price caps cover every day once", {
  x <- aemo_price_caps()
  n <- nrow(x)
  expect_equal(x$effective_from[-1L], x$effective_to[-n] + 1)
  expect_equal(x$effective_from[1L], as.Date("2008-07-01"))
  on <- function(d) x[x$effective_from <= as.Date(d) & x$effective_to >= as.Date(d), ]
  # From AEMO's MARKET_PRICE_THRESHOLDS and REGIONAPCINTERVALS tables
  expect_equal(on("2025-12-01")$market_price_cap_aud_per_mwh, 20300)
  expect_equal(on("2025-12-01")$cumulative_price_threshold_aud, 1823600)
  expect_equal(on("2021-09-30")$cumulative_price_threshold_aud, 226500)
  expect_equal(on("2021-10-01")$cumulative_price_threshold_aud, 1359100)
  expect_equal(on("2022-11-30")$administered_price_cap_aud_per_mwh, 300)
  expect_equal(on("2022-12-01")$administered_price_cap_aud_per_mwh, 600)
})
