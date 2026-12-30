# Times, rows and the class of the tables that are returned

# Market time is UTC+10 all year. Brisbane keeps that clock. Sydney would move
# every summer interval by an hour.
AEMO_TIMEZONE <- "Australia/Brisbane"

AEMO_LICENCE <- "AEMO Copyright Permissions"

`%||%` <- function(x, y) if (is.null(x)) y else x

# The time now. Tests put the clock back.
aemo_now <- function() Sys.time()

aemo_day <- function(x) as.Date(x, tz = AEMO_TIMEZONE)

aemo_midnight <- function(day) as.POSIXct(format(day), format = "%Y-%m-%d", tz = AEMO_TIMEZONE)

aemo_say_time <- function(x) format(x, "%Y-%m-%d %H:%M", tz = AEMO_TIMEZONE)

aemo_say_size <- function(bytes) {
  if (bytes >= 1e9) return(sprintf("%.1f GB", bytes / 1e9))
  if (bytes >= 1e6) return(sprintf("%.0f MB", bytes / 1e6))
  sprintf("%.0f KB", max(bytes / 1e3, 1))
}

# A number for each combination of values in some columns. Much faster than
# duplicated() on a data frame, which matters for millions of rows.
aemo_key <- function(df, by) {
  key <- numeric(nrow(df))
  for (x in df[by]) {
    u <- unique(x)
    key <- key * length(u) + match(x, u)
  }
  key
}

# One row for each key: the one AEMO changed last. A corrected row is published
# beside the one it replaces.
aemo_newest_row <- function(df, by) {
  if ("lastchanged" %in% names(df)) {
    df <- df[order(df$lastchanged, na.last = FALSE), , drop = FALSE]
  }
  df[!duplicated(aemo_key(df, by), fromLast = TRUE), , drop = FALSE]
}

# When AEMO intervenes it solves an interval twice. Rows with intervention 0
# set the price. Rows with 1 are what units and lines were told to do, and exist
# only then.
aemo_choose_run <- function(df, run, by) {
  if (run == "both") return(df)
  if (run == "pricing") return(df[!df$intervention %in% 1, , drop = FALSE])
  df <- df[order(df$intervention, na.last = FALSE), , drop = FALSE]
  df[!duplicated(aemo_key(df, by), fromLast = TRUE), , drop = FALSE]
}

aemo_sort <- function(df, by) {
  df <- df[do.call(order, unname(as.list(df[by]))), , drop = FALSE]
  rownames(df) <- NULL
  df
}

new_aemo_tbl <- function(df, title, files) {
  rownames(df) <- NULL
  attr(df, "aemo_title") <- title
  attr(df, "aemo_source") <- files
  attr(df, "aemo_licence") <- AEMO_LICENCE
  attr(df, "aemo_retrieved") <- Sys.time()
  class(df) <- c("aemo_tbl", "data.frame")
  df
}

#' @export
print.aemo_tbl <- function(x, n = 10L, ...) {
  files <- attr(x, "aemo_source")
  count <- function(n, what) paste0(format(n, big.mark = ","), " ", what, if (n != 1L) "s")
  cat("# ", attr(x, "aemo_title"), "\n", sep = "")
  if (length(files) > 0L) {
    cat("# Source:  ", files[1L], "\n", sep = "")
    if (length(files) > 1L) {
      cat("#          and ", count(length(files) - 1L, "more file"), "\n", sep = "")
    }
  }
  cat("# Licence: ", AEMO_LICENCE, "\n", sep = "")
  cat("# ", count(nrow(x), "row"), ", ", count(ncol(x), "column"), "\n\n", sep = "")
  y <- x
  class(y) <- "data.frame"
  print(utils::head(y, n), ...)
  if (nrow(y) > n) cat("# ... ", count(nrow(y) - n, "more row"), "\n", sep = "")
  invisible(x)
}

# Rows or columns taken from a table keep the note of where it came from.
#' @export
`[.aemo_tbl` <- function(x, ...) {
  out <- NextMethod()
  if (is.data.frame(out)) {
    for (a in c("aemo_title", "aemo_source", "aemo_licence", "aemo_retrieved")) {
      attr(out, a) <- attr(x, a)
    }
  }
  out
}

# rbind() would leave the first table's title and files on top of all the rows. The
# heading of a stack names every table and has the files of all of them.
#' @export
rbind.aemo_tbl <- function(..., deparse.level = 1, make.row.names = TRUE,
                           stringsAsFactors = FALSE, factor.exclude = TRUE) {
  out    <- rbind.data.frame(..., make.row.names = make.row.names,
                             stringsAsFactors = stringsAsFactors,
                             factor.exclude = factor.exclude)
  tables <- Filter(length, list(...))
  titles <- lapply(tables, attr, "aemo_title")
  if (any(vapply(titles, is.null, NA))) {
    # Rows that did not come from this package
    for (a in c("aemo_title", "aemo_source", "aemo_licence", "aemo_retrieved")) attr(out, a) <- NULL
    class(out) <- "data.frame"
    return(out)
  }
  titles <- unique(unlist(titles))
  attr(out, "aemo_title") <- if (length(titles) > 2L) {
    paste0(titles[1L], " and ", length(titles) - 1L, " other tables")
  } else {
    paste(titles, collapse = " + ")
  }
  attr(out, "aemo_source") <- unique(unlist(lapply(tables, attr, "aemo_source")))
  attr(out, "aemo_retrieved") <- min(do.call(c, lapply(tables, attr, "aemo_retrieved")))
  out
}
