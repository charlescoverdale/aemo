# Reading AEMO's file format
#
# NEMweb files are CSV files in which the first field says what a line is:
#   C  a comment; the first line describes the file and the last gives the
#      number of lines in it
#   I  the column names of a table: I,<report>,<table>,<version>,<names...>
#   D  a row of that table:         D,<report>,<table>,<version>,<values...>
# One file usually holds several tables. The archives hold zips inside zips.

# Lines read at a time. The monthly files run to gigabytes unpacked, so lines
# of other tables, and rows the caller does not want, are dropped before
# anything is split into columns.
AEMO_CHUNK <- 200000L

#' Read one table from an open connection.
#'
#' @param con An open text connection.
#' @param key `c(report, table)` as written in the file.
#' @param contains Optional values, at least one of which must be a whole
#'   field of the row (a unit or constraint identifier). Used only to skip
#'   rows early; callers still filter the parsed column.
#' @param name File name, for messages.
#' @return A list of `list(header, lines)` pieces, one per header line met,
#'   with the tables seen in attribute `"tables"`.
#' @noRd
aemo_scan_lines <- function(con, key, contains = NULL, name = "file") {
  # Reports with one table are written "GENCONDATA,NULL" since August 2024
  # and "GENCONDATA," before.
  names2 <- if (key[2L] == "NULL") c("NULL", "") else key[2L]
  row_start <- paste0("D,", key[1L], ",", names2, ",")
  head_start <- paste0("I,", key[1L], ",", names2, ",")
  starts <- function(x, with) Reduce(`|`, lapply(with, startsWith, x = x))
  want <- if (!is.null(contains)) {
    esc <- gsub("([][{}()+*^$|\\\\?.#-])", "\\\\\\1", unique(contains))
    paste0(",\"?(", paste(esc, collapse = "|"), ")\"?(,|$)")
  }
  pieces <- list()
  header <- NULL
  seen <- character(0)
  n_lines <- 0
  promised <- NA_real_
  held <- character(0)

  repeat {
    lines <- readLines(con, n = AEMO_CHUNK, warn = FALSE, skipNul = TRUE)
    last <- length(lines) < AEMO_CHUNK
    n_lines <- n_lines + length(lines)
    lines <- c(held, lines)
    held <- character(0)
    if (length(lines) == 0L) break

    # A quoted field may contain a line break: glue the rest back on.
    cont <- !grepl("^[CIDF],", lines, useBytes = TRUE)
    cont[1L] <- FALSE
    if (any(cont)) {
      group <- cumsum(!cont)
      lines <- vapply(split(lines, group), paste, character(1), collapse = " ",
                      USE.NAMES = FALSE)
    }
    if (!last) {
      # The final line may go on in the next chunk.
      held <- lines[length(lines)]
      lines <- lines[-length(lines)]
    }

    is_head <- startsWith(lines, "I,")
    if (any(is_head)) {
      seen <- c(seen, sub("^I,([^,]*),([^,]*),.*$", "\\1 \\2", lines[is_head]))
    }
    foot <- grep("^C,\"?END OF REPORT\"?,", lines, value = TRUE)
    if (length(foot) > 0L) {
      promised <- suppressWarnings(
        as.numeric(gsub("[^0-9]", "", sub("^.*,", "", foot[length(foot)])))
      )
    }

    at <- which(starts(lines, head_start))
    rows <- starts(lines, row_start)
    block <- findInterval(seq_along(lines), at)
    for (b in unique(block[rows])) {
      if (b > 0L) header <- lines[at[b]]
      if (is.null(header)) next
      take <- lines[rows & block == b]
      if (!is.null(want)) take <- take[grepl(want, take, useBytes = TRUE)]
      pieces[[length(pieces) + 1L]] <- list(header = header, lines = take)
    }
    if (length(at) > 0L) header <- lines[at[length(at)]]
    if (length(at) > 0L && length(pieces) == 0L) {
      pieces[[1L]] <- list(header = header, lines = character(0))
    }
    if (last) break
  }

  if (is.na(promised) || promised != n_lines) {
    cli::cli_abort(c(
      "{.file {name}} is cut short.",
      "i" = if (is.na(promised)) {
        "It has no closing line."
      } else {
        "It should have {promised} lines and has {n_lines}."
      }
    ), class = "aemo_damaged_file", call = NULL)
  }
  attr(pieces, "tables") <- unique(sub(" $", " NULL", seen))
  pieces
}

#' Turn the pieces kept by [aemo_scan_lines()] into one data frame of text.
#' @noRd
aemo_split_lines <- function(pieces) {
  if (length(pieces) == 0L) return(NULL)
  heads <- vapply(pieces, `[[`, character(1), "header")
  out <- lapply(unique(heads), function(h) {
    cols <- scan(text = h, what = "", sep = ",", quote = "\"", quiet = TRUE,
                 strip.white = TRUE)
    lines <- unlist(lapply(pieces[heads == h], `[[`, "lines"), use.names = FALSE)
    n <- length(cols)
    if (length(lines) == 0L) {
      vals <- rep(list(character(0)), n)
    } else {
      tmp <- tempfile("aemo_rows_")
      on.exit(unlink(tmp), add = TRUE)
      writeLines(lines, tmp, useBytes = TRUE)
      vals <- scan(tmp, what = rep(list(""), n), sep = ",", quote = "\"",
                   quiet = TRUE, strip.white = TRUE, multi.line = FALSE,
                   fill = TRUE, na.strings = "", comment.char = "",
                   flush = TRUE, allowEscapes = FALSE, encoding = "latin1")
    }
    names(vals) <- c("tag", "report", "table", "version",
                     aemo_clean_names(cols[-(1:4)]))
    vals <- vals[-(1:4)]
    vals <- vals[nzchar(names(vals)) & !duplicated(names(vals))]
    as.data.frame(vals, stringsAsFactors = FALSE, optional = TRUE)
  })
  aemo_stack(out)
}

#' Stack data frames whose columns differ, filling the gaps with `NA`.
#'
#' AEMO adds columns over the years. Keeping only the shared ones would drop
#' the newer columns from the newer rows without a word.
#' @noRd
aemo_stack <- function(parts) {
  parts <- parts[!vapply(parts, is.null, logical(1))]
  if (length(parts) == 0L) return(NULL)
  if (length(parts) == 1L) return(parts[[1L]])
  cols <- unique(unlist(lapply(rev(parts), names), use.names = FALSE))
  first <- names(parts[[length(parts)]])
  cols <- c(first, setdiff(cols, first))
  parts <- lapply(parts, function(d) {
    for (nm in setdiff(cols, names(d))) d[[nm]] <- rep(NA_character_, nrow(d))
    d[, cols, drop = FALSE]
  })
  out <- do.call(rbind, parts)
  rownames(out) <- NULL
  out
}

#' Read one table from a NEMweb zip (or a zip of zips).
#'
#' @param path Path to the zip.
#' @param key `c(report, table)`.
#' @param contains Passed to [aemo_scan_lines()].
#' @param from,to Optional window. Inner zips named by an interval outside
#'   it are not opened.
#' @param step Minutes covered by each inner zip.
#' @noRd
aemo_read_zip <- function(path, key, contains = NULL, from = NULL, to = NULL,
                          step = NULL) {
  pieces <- list()
  seen <- character(0)
  read_one <- function(zip, member) {
    con <- unz(zip, member, open = "r", encoding = "latin1")
    on.exit(close(con))
    got <- aemo_scan_lines(con, key, contains, name = basename(member))
    seen <<- unique(c(seen, attr(got, "tables")))
    pieces <<- c(pieces, got)
  }
  walk <- function(zip) {
    inside <- utils::unzip(zip, list = TRUE)$Name
    for (m in sort(inside[grepl("\\.csv$", inside, ignore.case = TRUE)])) {
      read_one(zip, m)
    }
    nested <- sort(inside[grepl("\\.zip$", inside, ignore.case = TRUE)])
    if (length(nested) == 0L) return(invisible())
    if (!is.null(step) && !is.null(from)) {
      ts <- aemo_file_timestamp(nested)
      nested <- nested[is.na(ts) | (ts > from & ts - step * 60 < to)]
    }
    if (length(nested) == 0L) return(invisible())
    tmp <- tempfile("aemo_unzip_")
    dir.create(tmp)
    on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
    # junkpaths: a name inside an archive never decides where it is written.
    utils::unzip(zip, files = nested, exdir = tmp, junkpaths = TRUE)
    for (z in file.path(tmp, basename(nested))) walk(z)
  }
  walk(path)
  if (length(seen) == 0L) {
    # Files inside the window may be missing from a rollup.
    return(NULL)
  }
  if (!paste(key, collapse = " ") %in% seen) {
    cli::cli_abort(c(
      "AEMO's file no longer holds the table {.val {paste(key, collapse = ' ')}}.",
      "i" = "It holds: {.val {seen}}.",
      "i" = "Please report this at {.url https://github.com/charlescoverdale/aemo/issues}."
    ), class = "aemo_missing_table", call = NULL)
  }
  aemo_split_lines(pieces)
}
