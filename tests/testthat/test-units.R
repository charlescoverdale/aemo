test_that("the register has one row for each unit on the day", {
  local_nemweb()
  u <- quietly(aemo_units("2026-12-01"))
  expect_false(anyDuplicated(u$duid) > 0L)
  bw <- u[u$duid == "BW01", ]
  expect_equal(bw$stationname, "Bayswater Power Station")
  expect_equal(bw$regionid, "NSW1")
  expect_equal(bw$energy_source, "Black coal")
  expect_equal(bw$transmissionlossfactor, 0.9623)
  # The factor for 2025-26, from the record in force then
  old <- quietly(aemo_units("2026-06-30"))
  expect_equal(old$transmissionlossfactor[old$duid == "BW01"], 0.9637)
  expect_match(attr(u, "aemo_title"), "2026-11")
})

test_that("entries that are not power stations are marked", {
  local_nemweb()
  u <- quietly(aemo_units("2026-12-01"))
  count <- setNames(u$count_capacity, u$duid)
  expect_equal(u$registeredcapacity[u$duid == "RT_NSW1"], 3000)
  expect_equal(count[["RT_NSW1"]], FALSE)
  # A machine of the Murray station, which has its own row
  expect_equal(count[["MURR1-1"]], FALSE)
  expect_equal(count[["MURRAY"]], TRUE)
})

test_that("station supply, pumps and parts of a station are not counted", {
  # Codes, types and capacities as in the register for November 2026
  u <- data.frame(
    duid = c("LIDDNL1", "TORNL1", "TUMT3NL3", "DRYCNL", "WYA252B1", "SNOWYGJP", "SNUG1", "SNUG2", "SNUG3", "BW01", "ANL1"),
    dispatchtype = c(rep("GENERATOR", 10), "LOAD"),
    schedule_type = c(rep("NON-SCHEDULED", 6), "SCHEDULED", rep("NON-SCHEDULED", 2), "SCHEDULED", "NON-SCHEDULED"),
    participantid = "X", registeredcapacity = c(25, 100, 25, 25, 25, 70, 63, 21, 21, 660, 5))
  expect_equal(u$duid[aemo_count_capacity(u)], c("SNUG1", "BW01", "ANL1"))
})

test_that("an old register gives a warning, and a day outside it an error", {
  local_nemweb()
  # The first record in AEMO's table starts on 25 October 1998
  expect_error(aemo_units("1998-10-24"), "25 October 1998", class = "aemo_bad_argument")
  expect_error(aemo_units("2027-01-01"), "future", class = "aemo_bad_argument")
  local_nemweb(now = "2027-03-10")
  expect_warning(quietly(aemo_units()), "2026-11", class = "aemo_old_register")
})
