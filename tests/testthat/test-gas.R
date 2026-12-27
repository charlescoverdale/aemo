test_that("hub prices are pieced together from several reports", {
  local_nemweb()
  g <- quietly(aemo_gas("sttm", start = "2026-12-14", end = "2026-12-27"))
  expect_equal(nrow(g), 13L * 3L)
  expect_false(anyDuplicated(g[c("gas_date", "hub")]) > 0L)
  s <- g[g$hub == "SYD" & g$gas_date == as.Date("2026-12-25"), ]
  expect_equal(s$ex_post_imbalance_price, 10.7829)
  expect_equal(s$imbalance_qty, 3990)
  # The price before the day is out first; the price after it is not known yet
  last <- quietly(aemo_gas("sttm", start = "2026-12-27", end = "2026-12-28"))
  expect_false(anyNA(last$ex_ante_market_price))
  expect_true(all(is.na(last$ex_post_imbalance_price)))
  syd <- quietly(aemo_gas("sttm", "sydney", "2026-12-14", "2026-12-27"))
  expect_equal(unique(syd$hub_name), "Sydney")
  expect_equal(syd$ex_ante_market_price[7:9], c(13.9321, 13.2596, 12.9600))
})

test_that("Victoria has a price for each of five schedules a day", {
  local_nemweb()
  g <- quietly(aemo_gas("dwgm", start = "2026-12-25", end = "2026-12-26"))
  expect_equal(g$schedule_interval, 1:5)
  expect_equal(g$price_value, c(9.50, 9.31, 9.58, 9.70, 9.52))
})

test_that("gas arguments are checked and gaps reported", {
  local_nemweb()
  expect_error(aemo_gas("sttm", "perth", "2026-12-20", "2026-12-21"), class = "aemo_bad_argument")
  expect_error(aemo_gas("dwgm", "sydney", "2026-12-20", "2026-12-21"), class = "aemo_bad_argument")
  expect_error(quietly(aemo_gas("sttm", start = "2025-01-01", end = "2025-01-02")),
               class = "aemo_no_data")
  expect_warning(quietly(aemo_gas("dwgm", start = "2026-12-18", end = "2026-12-21")),
                 class = "aemo_partial_period")
})

test_that("gas dates are read in any language", {
  withr::local_locale(LC_TIME = "C")
  expect_equal(aemo_parse_gas_time("27 Dec 2026 08:06:29"),
               as.POSIXct("2026-12-27 08:06:29", tz = "Australia/Brisbane"))
  expect_equal(as.Date(aemo_parse_gas_time("01 May 2026"), tz = "Australia/Brisbane"),
               as.Date("2026-05-01"))
})
