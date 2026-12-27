# These use the network. They check that NEMweb still answers as it did, with
# values from the permanent monthly archive.

live <- function(env = parent.frame()) {
  skip_on_cran()
  skip_if_offline("nemweb.com.au")
  withr::local_options(aemo.cache_dir = withr::local_tempdir(.local_envir = env),
                       .local_envir = env)
}

test_that("archived prices are unchanged", {
  live()
  p <- quietly(aemo_price("SA1", "2019-03-10 07:30", "2019-03-10 07:45",
                          intervention = TRUE))
  expect_equal(p$rrp, c(65.47524, 65.47524, 72.93063, 71.00001, 85.69337, 84.7106))
})

test_that("archived notices are unchanged", {
  live()
  n <- quietly(aemo_market_notices("2022-06-15 14:00", "2022-06-15 14:10",
                                   notice_type = "MARKET SUSPENSION"))
  expect_true("Declaration of electricity market suspension" %in% n$externalreference)
})

test_that("current files are still there", {
  live()
  now <- Sys.time()
  p <- quietly(aemo_price("NSW1", now - 3600, now - 1200))
  expect_true(all(p$rrp >= -1000 & p$rrp <= 23200))
  f <- quietly(aemo_predispatch("SA1", horizon = "p5min"))
  expect_equal(nrow(f), 12L)
  o <- quietly(aemo_outages(now, now + 86400))
  expect_gt(nrow(o), 50L)
  g <- quietly(aemo_gas("sttm", start = now - 3 * 86400, end = now))
  expect_setequal(g$hub, c("ADL", "BRI", "SYD"))
})
