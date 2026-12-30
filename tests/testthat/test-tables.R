# The heading of a table, and of tables stacked with rbind().

test_that("a stack is headed by every table in it", {
  one <- function(region, file) {
    new_aemo_tbl(data.frame(regionid = region, rrp = 1:2), paste("Prices,", region), file)
  }
  sa <- one("SA1", "a.zip")
  both <- rbind(sa, one("NSW1", "b.zip"))
  expect_s3_class(both, "aemo_tbl")
  out <- capture.output(print(both))
  expect_identical(out[1:4], c("# Prices, SA1 + Prices, NSW1", "# Source:  a.zip", "#          and 1 more file",
                               paste("# Licence:", AEMO_LICENCE)))
  expect_identical(attr(both, "aemo_source"), c("a.zip", "b.zip"))
  three <- do.call(rbind, list(sa, one("NSW1", "b.zip"), one("VIC1", "b.zip")))
  expect_output(print(three), "Prices, SA1 and 2 other tables", fixed = TRUE)
  expect_output(print(rbind(sa[1, ], sa[2, ])), "# Prices, SA1\n", fixed = TRUE)
  expect_identical(as.data.frame(both)$regionid, c("SA1", "SA1", "NSW1", "NSW1"))
})

test_that("a stack with rows from elsewhere is a plain data frame", {
  x <- new_aemo_tbl(data.frame(a = 1:2), "Prices", "a.zip")
  mixed <- rbind(x, data.frame(a = 9L))
  expect_identical(mixed, data.frame(a = c(1L, 2L, 9L)))
  expect_identical(rbind(NULL, x)$a, 1:2)
  expect_identical(attr(rbind(NULL, x), "aemo_title"), "Prices")
  expect_identical(rownames(rbind(a = x, b = x, make.row.names = FALSE)), as.character(1:4))
})
