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

test_that("a station that was there twice on a past date is counted once", {
  # Codes and capacities as in AEMO's register for the day
  units <- function(mw, participantid = "X") {
    data.frame(duid = names(mw), dispatchtype = "GENERATOR", schedule_type = "SCHEDULED",
               participantid = participantid, registeredcapacity = unname(mw))
  }
  counted <- function(u) u$duid[aemo_count_capacity(u)]

  # Tasmania, 1 July 2005: 761 MW were counted twice
  tas <- units(c(GORDON = 432, GORDON1 = 144, GORDON2 = 144, GORDON3 = 144, TREVALLN = 80,
                 TREV_1 = 20, TREV_2 = 20, TREV_3 = 20, TREV_4 = 20, POAT110 = 100,
                 POATINA1 = 50, POATINA2 = 50, POAT220 = 200, TUNGATIN = 125, TUNGA_3 = 25,
                 TUNGA_4 = 25, LI_WY_CA = 170, CATA_1 = 24, CATA_2 = 24, LEM_WIL = 82,
                 LEMONTME = 51))
  expect_equal(counted(tas), c("GORDON", "TREVALLN", "POAT110", "POAT220", "TUNGATIN",
                               "LI_WY_CA", "LEM_WIL"))
  expect_equal(sum(tas$registeredcapacity[!aemo_count_capacity(tas)]), 761)
  # Diesels brought in for 2016 are extra
  expect_equal(counted(units(c(LI_WY_CA = 170, CATAGUN1 = 24, MEADOWBK = 40, MEADOWB2 = 24))),
               c("LI_WY_CA", "CATAGUN1", "MEADOWBK", "MEADOWB2"))

  # Valley Power, before, during and after its row for the whole station
  six <- setNames(rep(50, 6), paste0("VPGS", 1:6))
  expect_equal(counted(units(six)), names(six))
  expect_equal(counted(units(c(VPGS = 300, six))), names(six))

  expect_equal(counted(units(c(SHGEN = 240, SHGEN2 = 240))), "SHGEN")
  expect_equal(counted(units(c(SNUG1 = 63, SNUG2 = 21, SNUG3 = 21, SNUG4 = 21))), "SNUG1")
})

test_that("the Snowy scheme is counted once, however AEMO listed it", {
  units <- function(mw) {
    data.frame(duid = names(mw), dispatchtype = "GENERATOR", schedule_type = "SCHEDULED",
               participantid = "SNOWY", registeredcapacity = unname(mw))
  }
  total <- function(mw) {
    u <- units(mw)
    sum(u$registeredcapacity[aemo_count_capacity(u)])
  }
  small <- c("GUTH-1" = 30, "GUTH-2" = 30, SNWYGJP2 = 70, BLOWER = 80)
  whole <- setNames(rep(3756, 5), paste0("SNOWY", 1:5))
  # 1 June 1999, 1 July 2001 and 1 December 2001: 950 + 550 MW at Murray, 616 at Tumut
  # 1 and 2, 1,500 at Tumut 3, 60 at Guthega and 80 at Blowering
  expect_equal(total(c(whole, SNOWY6 = 80, small)), 3756)
  expect_equal(total(c(whole, UPPTUMUT = 3756, TUMUT3 = 3756, GUTHEGA = 3756, SNOWY6 = 80,
                       BLOWERNG = 80, small)), 3756)
  expect_equal(total(c(MURRAY = 1500, "MURR1-1" = 95, UPPTUMUT = 616, "TUMUT1-1" = 82,
                       TUMUT3 = 1500, GUTHEGA = 60, BLOWERNG = 80, small)), 3756)
})

test_that("an old register gives a warning, and a day outside it an error", {
  local_nemweb()
  # The first record in AEMO's table starts on 25 October 1998
  expect_error(aemo_units("1998-10-24"), "25 October 1998", class = "aemo_bad_argument")
  expect_error(aemo_units("2027-01-01"), "future", class = "aemo_bad_argument")
  local_nemweb(now = "2027-03-10")
  expect_warning(quietly(aemo_units()), "2026-11", class = "aemo_old_register")
})
