test_that("archived notices are decoded and can be searched", {
  local_nemweb()
  n <- quietly(aemo_market_notices("2022-06-15 13:00", "2022-06-15 15:00"))
  expect_equal(nrow(n), 44L)
  s <- quietly(aemo_market_notices("2022-06-15 13:00", "2022-06-15 15:00",
                                   notice_type = "market suspension"))
  one <- s[s$noticeid == 97704, ]
  expect_equal(one$externalreference, "Declaration of electricity market suspension")
  expect_match(one$reason, "AEMO declares the spot market suspended in New South Wales")
  tas <- quietly(aemo_market_notices("2022-06-15 13:00", "2022-06-15 15:00",
                                     region = "TAS1"))
  expect_true(97704 %in% tas$noticeid)
  expect_lt(nrow(tas), nrow(n))
})

test_that("recent notices are read from their text files", {
  local_nemweb()
  n <- quietly(aemo_market_notices("2026-12-26 12:00", "2026-12-26 16:00"))
  expect_equal(n$noticeid, 147613:147616)
  expect_equal(unique(n$typeid), "RECLASSIFY CONTINGENCY")
  # This title runs over two lines in the file
  expect_match(n$externalreference[1L], "due to Lightning\\.$")
})

test_that("base64 is decoded and plain text left alone", {
  text <- c("Lack of reserve", "a", "ab", "abc", "Line 1\nLine 2")
  coded <- vapply(text, function(x) openssl::base64_encode(charToRaw(x)), "")
  expect_equal(aemo_decode_text(unname(coded)), text)
  expect_equal(aemo_decode_text(c("Not coded, plain.", NA)), c("Not coded, plain.", NA))
})

test_that("months with no public notices are reported", {
  local_nemweb()
  expect_error(quietly(aemo_market_notices("2025-03-01", "2025-03-02")),
               "January 2015 to July 2024", class = "aemo_no_data")
})

test_that("withdrawn outages are left out unless asked for", {
  local_nemweb()
  o <- quietly(aemo_outages("2026-11-15", "2026-11-16", region = "SA1"))
  w <- quietly(aemo_outages("2026-11-15", "2026-11-16", region = "SA1", withdrawn = TRUE))
  expect_equal(nrow(o), 34L)
  expect_equal(nrow(w), 70L)
  expect_false("Withdrawn" %in% o$status)
  expect_true(all(o$starttime < as.POSIXct("2026-11-16", tz = "Australia/Brisbane") |
                    o$actual_starttime < as.POSIXct("2026-11-16", tz = "Australia/Brisbane")))
  line <- quietly(aemo_outages("2026-11-15", "2026-11-16", region = "SA1",
                               equipment_id = "tabses_1"))
  expect_gt(nrow(line), 0L)
  expect_equal(unique(line$equipmentid), "TABSES_1")
})

test_that("a NEMweb outage file without the list is passed over", {
  # At 10 am each day two files of lookup tables arrive beside the list.
  local_nemweb()
  files <- aemo_list_dir("/Reports/Current/Network/")
  expect_match(attr(quietly(aemo_recent_outages()), "aemo_files"), "PUBLIC_NETWORK")
  expect_gt(nrow(files), 1L)
})
