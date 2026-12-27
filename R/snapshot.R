# Provenance of a table

#' Record where a table came from
#'
#' Gives one row per table with its title, source, size and a fingerprint of
#' its contents, to keep with an analysis or put in an appendix. If you run the
#' same request later and the fingerprint differs, AEMO's data have changed, or
#' the rows or columns are in a different order.
#'
#' The fingerprint is the SHA-256 hash of the column names and values. Numbers
#' are written to 15 significant digits and times in UTC, so it does not depend
#' on your time zone or version of R. Fingerprints from aemo 0.4.3 and earlier
#' were made in another way and will not match.
#'
#' @param x A data frame returned by an aemo function, or a list of them.
#' @return A data frame with one row per table: `title`, `source` (the first
#'   file read), `n_files`, `licence`, `retrieved` (when it was read;
#'   missing for tables that come with the package), `rows`,
#'   `cols` and `sha256`. The addresses of all the files are in
#'   `attr(x, "aemo_source")`.
#'
#' @family reference
#' @export
#' @examples
#' aemo_snapshot(list(aemo_regions(), aemo_price_caps()))
aemo_snapshot <- function(x) {
  if (is.data.frame(x)) x <- list(x)
  if (!is.list(x) || length(x) == 0L ||
        !all(vapply(x, is.data.frame, logical(1)))) {
    cli::cli_abort("{.arg x} must be a data frame or a list of data frames.",
                   class = "aemo_bad_argument", call = NULL)
  }
  out <- do.call(rbind, lapply(unname(x), aemo_snapshot_row))
  rownames(out) <- NULL
  out
}

#' @noRd
aemo_snapshot_row <- function(x) {
  source <- attr(x, "aemo_source") %||% NA_character_
  cols <- lapply(x, aemo_canonical)
  body <- c(paste(names(x), collapse = "\x1f"),
            if (nrow(x) > 0L) do.call(paste, c(unname(cols), sep = "\x1f")))
  data.frame(
    title = attr(x, "aemo_title") %||% NA_character_,
    source = source[1L],
    n_files = sum(!is.na(source)),
    licence = attr(x, "aemo_licence") %||% NA_character_,
    retrieved = attr(x, "aemo_retrieved") %||% as.POSIXct(NA),
    rows = nrow(x),
    cols = ncol(x),
    # paste0() drops the class that openssl gives its text.
    sha256 = paste0(openssl::sha256(
      charToRaw(enc2utf8(paste(body, collapse = "\n"))))),
    stringsAsFactors = FALSE
  )
}

#' Write a column the same way everywhere.
#' @noRd
aemo_canonical <- function(v) {
  out <- if (inherits(v, "POSIXt")) {
    format(as.POSIXct(v), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  } else if (inherits(v, "Date")) {
    format(v, "%Y-%m-%d")
  } else if (is.double(v)) {
    sprintf("%.15g", v + 0)  # + 0 turns -0 into 0
  } else {
    enc2utf8(as.character(v))
  }
  # A missing value differs from the text "NA".
  out[is.na(v)] <- "\x1a"
  out
}
