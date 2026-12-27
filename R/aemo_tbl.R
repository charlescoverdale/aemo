# aemo_tbl S3 class

#' @noRd
new_aemo_tbl <- function(df, title, source = NULL, licence = AEMO_LICENCE,
                         retrieved = Sys.time()) {
  files <- attr(df, "aemo_files")
  if (length(files) == 0L) files <- NULL
  attr(df, "aemo_source") <- source %||% files %||% aemo_base_url()
  attr(df, "aemo_files") <- NULL
  attr(df, "aemo_licence") <- licence
  attr(df, "aemo_retrieved") <- retrieved
  attr(df, "aemo_title") <- title
  rownames(df) <- NULL
  class(df) <- c("aemo_tbl", setdiff(class(df), "aemo_tbl"))
  df
}

#' Print an aemo_tbl
#'
#' Shows what the data are, where they came from and the first rows. The full
#' list of files read is in `attr(x, "aemo_source")`.
#'
#' @param x An `aemo_tbl`.
#' @param n Number of rows to show.
#' @param ... Passed to the data frame print method.
#' @return `x`, invisibly.
#' @export
#' @examples
#' aemo_regions()
print.aemo_tbl <- function(x, n = 10L, ...) {
  source <- attr(x, "aemo_source") %||% "https://nemweb.com.au"
  retrieved <- attr(x, "aemo_retrieved")
  cat("# ", attr(x, "aemo_title") %||% "AEMO data", "\n", sep = "")
  cat("# Source:  ", source[1L], "\n", sep = "")
  if (length(source) > 1L) {
    cat("#          and ", length(source) - 1L, " more file",
        if (length(source) > 2L) "s", "\n", sep = "")
  }
  cat("# Licence: ", attr(x, "aemo_licence") %||% AEMO_LICENCE, "\n", sep = "")
  if (!is.null(retrieved)) {
    cat("# Read:    ", format(retrieved, "%Y-%m-%d %H:%M %Z"), "\n", sep = "")
  }
  some <- function(n, what) {
    paste0(format(n, big.mark = ","), " ", what, if (n != 1L) "s")
  }
  cat("# ", some(nrow(x), "row"), ", ", some(ncol(x), "column"), "\n\n", sep = "")
  y <- x
  class(y) <- setdiff(class(y), "aemo_tbl")
  print(utils::head(y, n), ...)
  if (nrow(y) > n) {
    cat("# ... ", some(nrow(y) - n, "more row"), "\n", sep = "")
  }
  invisible(x)
}

#' @export
`[.aemo_tbl` <- function(x, ...) {
  out <- NextMethod()
  if (is.data.frame(out)) {
    for (a in c("aemo_source", "aemo_licence", "aemo_retrieved", "aemo_title")) {
      attr(out, a) <- attr(x, a)
    }
  }
  out
}
