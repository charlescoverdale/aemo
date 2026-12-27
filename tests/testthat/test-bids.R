test_that("daily offers have one row for each service and direction", {
  local_nemweb()
  b <- quietly(aemo_bids("HPR1", "2026-12-20 23:45", "2026-12-21 00:15"))
  expect_equal(nrow(b), 14L)
  # The market day runs from 04:00, so just after midnight is still the 20th
  expect_equal(unique(b$settlementdate), as.Date("2026-12-20"))
  gen <- b[b$bidtype == "ENERGY" & b$direction == "GEN", ]
  expect_equal(gen$priceband1, -969.1)
  expect_equal(gen$priceband10, 22483.12)
})

test_that("a battery's prices are joined to the right direction", {
  local_nemweb()
  j <- quietly(aemo_bids("HPR1", "2026-12-20 23:45", "2026-12-21 00:15", "joined"))
  expect_equal(nrow(j), 14L * 6L)
  e <- j[j$bidtype == "ENERGY", ]
  expect_equal(unique(e$priceband1[e$direction == "GEN"]), -969.1)
  expect_equal(unique(e$priceband1[e$direction == "LOAD"]), -975)
  expect_equal(e$bandavail1[e$direction == "LOAD"], c(120, 120, 120, 120, 120, 115))
  expect_equal(unique(e$maxavail[e$direction == "GEN"]), 75)
  p <- quietly(aemo_bids("HPR1", "2026-12-20 23:45", "2026-12-21 00:15", "period"))
  expect_false("priceband1" %in% names(p))
  expect_equal(p$bandavail10, j$bandavail10)
})

test_that("a unit is required", {
  expect_error(aemo_bids(start = "2026-12-20", end = "2026-12-21"),
               class = "aemo_bad_argument")
})
