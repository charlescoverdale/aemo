# Talking to NEMweb

#' @noRd
AEMO_BASE_URL <- "https://nemweb.com.au"

#' @noRd
aemo_base_url <- function() {
  sub("/+$", "", getOption("aemo.base_url", default = AEMO_BASE_URL))
}

#' @noRd
aemo_user_agent <- function() {
  paste0("aemo R package/", utils::packageVersion("aemo"),
         " (+https://github.com/charlescoverdale/aemo)")
}

# A server may ask for a wait of minutes or hours. httr2 would sleep that
# long without a word, so retry only when the wait asked for is short.
#' @noRd
aemo_is_transient <- function(resp) {
  if (!httr2::resp_status(resp) %in% c(429L, 500L, 502L, 503L, 504L)) {
    return(FALSE)
  }
  wait <- tryCatch(httr2::resp_retry_after(resp), error = function(e) NA_real_)
  is.na(wait) || wait <= 20
}

#' @noRd
aemo_request <- function(url, timeout = 600) {
  delay <- getOption("aemo.throttle_delay", 1)
  httr2::request(url) |>
    httr2::req_user_agent(aemo_user_agent()) |>
    httr2::req_throttle(capacity = 1, fill_time_s = delay, realm = "aemo") |>
    httr2::req_timeout(timeout) |>
    httr2::req_retry(max_tries = 3, is_transient = aemo_is_transient,
                     retry_on_failure = TRUE) |>
    httr2::req_error(is_error = function(r) FALSE)
}

#' Perform a request, turning every kind of failure into one error class.
#' @noRd
aemo_perform <- function(url, path = NULL, timeout = 600) {
  resp <- tryCatch(
    httr2::req_perform(aemo_request(url, timeout = timeout), path = path),
    error = function(e) {
      cli::cli_abort(c(
        "Could not reach NEMweb.",
        "x" = "{conditionMessage(e)}",
        "i" = "Address: {.url {url}}"
      ), class = "aemo_download_error", call = NULL)
    }
  )
  status <- httr2::resp_status(resp)
  if (status >= 400L) {
    why <- switch(as.character(status),
      "403" = "NEMweb refused the request. It does this at busy times; wait a few minutes.",
      "404" = "There is no such file or folder on NEMweb.",
      "429" = "Too many requests. Wait a few minutes, or raise {.fn aemo_throttle}.",
      "NEMweb is having trouble answering. Try again later."
    )
    cli::cli_abort(c(
      "NEMweb answered with HTTP status {status}.",
      "i" = why,
      "i" = "Address: {.url {url}}"
    ), class = c(paste0("aemo_http_", status), "aemo_download_error"),
    status = status, call = NULL)
  }
  resp
}

#' Download a file to the cache and return its path.
#'
#' The file is written under a temporary name and moved into place only when
#' it is complete, so an interrupted download never replaces a good copy.
#' @noRd
aemo_download_cached <- function(url, cache = TRUE, quiet = FALSE) {
  d <- aemo_cache_dir()
  ext <- tolower(tools::file_ext(url))
  ext <- if (grepl("^[a-z0-9]{1,5}$", ext)) paste0(".", ext) else ""
  slug <- aemo_digest_url(url)
  file <- file.path(d, paste0(slug, ext))
  hash_file <- file.path(d, paste0(slug, ".sha256"))

  if (cache && file.exists(file) && file.size(file) > 0) {
    actual <- aemo_sha256_file(file)
    stored <- if (file.exists(hash_file)) {
      trimws(readLines(hash_file, n = 1L, warn = FALSE))
    } else {
      character(0)
    }
    if (length(stored) == 1L && identical(stored, actual)) return(file)
    if (length(stored) == 0L && aemo_file_complete(file, ext)) {
      writeLines(actual, hash_file)
      return(file)
    }
    cli::cli_inform("A cached file has changed on disk, so it is being downloaded again.")
  }

  if (!quiet) cli::cli_inform("Downloading {.url {url}}")
  part <- file.path(d, paste0(slug, ".part", Sys.getpid()))
  on.exit(unlink(part), add = TRUE)
  resp <- aemo_perform(url, path = part)
  # Mocked responses carry their body in memory rather than in the file.
  if (!file.exists(part) && httr2::resp_has_body(resp)) {
    writeBin(httr2::resp_body_raw(resp), part)
  }
  if (!aemo_file_complete(part, ext)) {
    cli::cli_abort(c(
      "NEMweb sent an incomplete or damaged file.",
      "i" = "Address: {.url {url}}",
      "i" = "Try again in a few minutes. Nothing was saved."
    ), class = c("aemo_damaged_file", "aemo_download_error"), call = NULL)
  }
  if (!file.rename(part, file)) {
    file.copy(part, file, overwrite = TRUE)
  }
  writeLines(aemo_sha256_file(file), hash_file)
  file
}

# A zip that opens, or any other file that is not empty and not a web page.
#' @noRd
aemo_file_complete <- function(path, ext) {
  if (!file.exists(path) || file.size(path) == 0) return(FALSE)
  if (ext == ".zip") {
    inside <- tryCatch(suppressWarnings(utils::unzip(path, list = TRUE)),
                       error = function(e) NULL)
    return(is.data.frame(inside) && nrow(inside) > 0L)
  }
  first <- tolower(rawToChar(readBin(path, "raw", n = 200L)[
    readBin(path, "raw", n = 200L) != as.raw(0)]))
  !grepl("^\\s*(<!doctype html|<html)", first, useBytes = TRUE)
}

#' SHA-256 of a file, as a plain string.
#' @noRd
aemo_sha256_file <- function(path) {
  # Open the connection here so it can be closed: openssl::sha256() reads a
  # connection but leaves closing it to the caller.
  con <- file(path, open = "rb")
  on.exit(close(con), add = TRUE)
  out <- as.character(openssl::sha256(con))
  attributes(out) <- NULL
  out
}

#' Cache name for an address: the first 16 characters of its SHA-256.
#' @noRd
aemo_digest_url <- function(url) {
  substr(as.character(openssl::sha256(charToRaw(enc2utf8(url)))), 1L, 16L)
}
