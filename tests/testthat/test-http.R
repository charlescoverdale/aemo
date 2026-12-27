answer <- function(...) function(req) httr2::response(...)

test_that("NEMweb's refusals become classed errors", {
  httr2::local_mocked_responses(answer(status_code = 404L))
  expect_error(aemo_perform("https://nemweb.com.au/x.zip"), class = "aemo_http_404")
  httr2::local_mocked_responses(answer(status_code = 403L))
  expect_error(aemo_perform("https://nemweb.com.au/x.zip"), class = "aemo_download_error")
})

test_that("a long wait is not slept through", {
  busy <- function(wait) httr2::response(503L, headers = paste0("Retry-After: ", wait))
  expect_true(aemo_is_transient(busy(5)))
  expect_false(aemo_is_transient(busy(3600)))
  expect_true(aemo_is_transient(httr2::response(503L)))
  expect_false(aemo_is_transient(httr2::response(404L)))
})

test_that("a damaged download is refused and the good copy kept", {
  withr::local_options(aemo.cache_dir = withr::local_tempdir())
  url <- "https://nemweb.com.au/a.zip"
  good <- readBin(system.file("extdata", "PUBLIC_DISPATCHIS_202611151430.zip", package = "aemo"),
                  "raw", 1e6)
  httr2::local_mocked_responses(answer(200L, body = good))
  f <- quietly(aemo_nemweb_download(url))
  expect_equal(file.size(f), length(good))
  for (bad in list(raw(0), charToRaw("<html>busy</html>"), good[1:5000])) {
    httr2::local_mocked_responses(answer(200L, body = bad))
    expect_error(quietly(aemo_nemweb_download(url, cache = FALSE)), class = "aemo_damaged_file")
    expect_equal(file.size(f), length(good))
  }
  # From the cache, with no request
  httr2::local_mocked_responses(function(req) stop("asked again"))
  expect_equal(quietly(aemo_nemweb_download(url)), f)
})

test_that("a file changed on disk is downloaded again", {
  withr::local_options(aemo.cache_dir = withr::local_tempdir())
  url <- "https://nemweb.com.au/notes.txt"
  httr2::local_mocked_responses(answer(200L, body = charToRaw("one")))
  f <- quietly(aemo_nemweb_download(url))
  writeLines("spoiled", f)
  expect_message(aemo_nemweb_download(url), "changed on disk")
  expect_equal(readLines(f, warn = FALSE), "one")
})

test_that("a hash sign in a file name survives", {
  withr::local_options(aemo.cache_dir = withr::local_tempdir())
  seen <- NULL
  httr2::local_mocked_responses(function(req) {
    seen <<- req$url
    httr2::response(200L, body = charToRaw("x"))
  })
  quietly(aemo_nemweb_download("https://nemweb.com.au/PUBLIC_ARCHIVE#X#FILE01#1.csv"))
  expect_equal(seen, "https://nemweb.com.au/PUBLIC_ARCHIVE%23X%23FILE01%231.csv")
})

test_that("requests say who is asking and nothing personal", {
  expect_match(aemo_user_agent(), "^aemo R package/")
  expect_no_match(aemo_user_agent(), "@")
})
