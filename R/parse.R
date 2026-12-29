# Reading AEMO's file format
#
# NEMweb's files are CSV files in which the first field says what a line is:
#   C  a comment. The first describes the file and the last gives its length.
#   I  the headings of a table: I,<report>,<table>,<version>,<names...>
#   D  a row of that table:     D,<report>,<table>,<version>,<values...>
# One file can hold several tables. The archives hold zips inside zips.

# Lines read at a time. A monthly file can unpack to gigabytes, so rows that are
# not wanted are dropped before anything is split into columns.
AEMO_CHUNK <- 200000L

aemo_damaged <- function(message, env = parent.frame()) {
  cli::cli_abort(message, class = "aemo_damaged_file", call = NULL, .envir = env)
}

aemo_changed <- function(message, env = parent.frame()) {
  cli::cli_abort(c(
    message,
    "i" = "AEMO may have changed its files. Please report it at {.url https://github.com/charlescoverdale/aemo/issues}."
  ), class = "aemo_changed_file", call = NULL, .envir = env)
}

# Read one table from an open file.
#
# key: report and table, such as c("DISPATCH", "PRICE").
# ids: if given, keep only rows in which one of them is a whole field. This only
#      saves time: the column itself is checked later.
# Returns a list of list(head, rows), one for each heading line met, with the
# names of all the tables in the file as attribute "tables".
aemo_scan <- function(con, key, ids = NULL, name = "file") {
  table <- paste0(",", key[1L], ",", key[2L], ",")
  if (!is.null(ids)) {
    ids <- gsub("([][{}()+*^$|\\\\?.])", "\\\\\\1", ids)
    ids <- paste0(",\"?(", paste(ids, collapse = "|"), ")\"?(,|$)")
  }
  pieces <- list()
  seen <- character(0)
  head <- NULL
  held <- character(0)
  n_lines <- 0
  promised <- NA

  repeat {
    lines <- readLines(con, n = AEMO_CHUNK, warn = FALSE, skipNul = TRUE)
    last <- length(lines) < AEMO_CHUNK
    n_lines <- n_lines + length(lines)
    lines <- c(held, lines)
    held <- character(0)
    if (length(lines) == 0L) break

    # A quoted field may hold a line break: join the rest back on.
    broken <- !grepl("^[CIDF],", lines, useBytes = TRUE)
    broken[1L] <- FALSE
    if (any(broken)) {
      lines <- vapply(split(lines, cumsum(!broken)), paste, character(1), collapse = " ",
                      USE.NAMES = FALSE)
    }
    if (!last) {
      # The final line may go on in the next lot.
      held <- lines[length(lines)]
      lines <- lines[-length(lines)]
    }

    seen <- c(seen, sub("^I,([^,]*,[^,]*),.*$", "\\1", lines[startsWith(lines, "I,")]))
    foot <- grep("^C,\"?END OF REPORT\"?,", lines, value = TRUE)
    if (length(foot) > 0L) promised <- as.numeric(gsub("[^0-9]", "", sub("^.*,", "", foot[1L])))

    heads <- which(startsWith(lines, paste0("I", table)))
    rows <- which(startsWith(lines, paste0("D", table)))
    under <- findInterval(rows, heads)
    for (b in unique(c(under, seq_along(heads)))) {
      if (b > 0L) head <- lines[heads[b]]
      if (is.null(head)) aemo_damaged("{.file {name}} has rows without headings.")
      take <- lines[rows[under == b]]
      # The version in a row must be the version of its headings.
      if (!all(startsWith(take, sub("^I(,[^,]*,[^,]*,[^,]*,).*$", "D\\1", head)))) {
        aemo_changed("{.file {name}} has rows that do not belong to the headings above them.")
      }
      if (!is.null(ids)) take <- take[grepl(ids, take, useBytes = TRUE)]
      pieces[[length(pieces) + 1L]] <- list(head = head, rows = take)
    }
    if (last) break
  }

  if (is.na(promised)) {
    aemo_damaged("{.file {name}} is cut short: it has no closing line.")
  }
  if (promised != n_lines) {
    aemo_damaged("{.file {name}} is damaged: it should have {promised} lines and has {n_lines}.")
  }
  attr(pieces, "tables") <- sub(",", " ", unique(seen), fixed = TRUE)
  pieces
}

# Turn the pieces kept by aemo_scan() into one data frame with the columns that
# are wanted, found by name.
#
# spec: lists of names of columns, `times`, `text` and `numbers`. Those also in
#       `later` were added to AEMO's files over the years, and are NA before that.
#       Any other column that is not there is an error.
aemo_columns <- function(pieces, spec, name = "file") {
  want <- c(spec$times, spec$text, spec$numbers)
  heads <- vapply(pieces, `[[`, character(1), "head")
  parts <- lapply(unique(heads), function(head) {
    cols <- tolower(scan(text = head, what = "", sep = ",", quote = "\"", quiet = TRUE))
    cols[1:4] <- ""
    gone <- setdiff(want, c(cols, spec$later))
    if (length(gone) > 0L) {
      aemo_changed("{.file {name}} no longer has the column{?s} {.field {toupper(gone)}}.")
    }
    use <- cols %in% want & !duplicated(cols)
    rows <- unlist(lapply(pieces[heads == head], `[[`, "rows"), use.names = FALSE)
    values <- rep(list(character(0)), sum(use))
    if (length(rows) > 0L) {
      # scan() skips the columns whose type is NULL.
      what <- rep(list(NULL), length(cols))
      what[use] <- list("")
      tmp <- tempfile("aemo_rows_")
      on.exit(unlink(tmp))
      writeLines(rows, tmp, useBytes = TRUE)
      values <- tryCatch(
        scan(tmp, what = what, sep = ",", quote = "\"", quiet = TRUE, strip.white = TRUE,
             multi.line = FALSE, na.strings = "", comment.char = "")[use],
        error = function(e) aemo_damaged("{.file {name}} has a row with too many or too few values.")
      )
    }
    names(values) <- cols[use]
    for (col in setdiff(want, cols)) values[[col]] <- rep(NA_character_, length(rows))
    values <- Map(aemo_convert, values[want], want, MoreArgs = list(spec = spec, name = name))
    as.data.frame(values, stringsAsFactors = FALSE)
  })
  do.call(rbind, parts)
}

# Give a column its type, and stop at a value that does not fit.
aemo_convert <- function(x, col, spec, name) {
  if (col %in% spec$text) return(x)
  u <- unique(x)
  out <- if (col %in% spec$times) {
    as.POSIXct(u, format = "%Y/%m/%d %H:%M:%S", tz = AEMO_TIMEZONE)
  } else {
    suppressWarnings(as.numeric(u))
  }
  odd <- u[is.na(out) & !is.na(u)]
  if (length(odd) > 0L) {
    aemo_changed("{.file {name}} has {.val {odd[1L]}} in the column {.field {toupper(col)}}.")
  }
  out[match(x, u)]
}

# Read one table from a NEMweb zip, or from the zips inside it.
#
# from, to: if given, zips inside that are named by a time outside (from, to] are
#           not opened. `prefix` is what their names start with.
aemo_read_zip <- function(path, key, spec, ids = NULL, from = NULL, to = NULL, prefix = NULL) {
  pieces <- list()
  tables <- character(0)
  walk <- function(zip) {
    inside <- sort(utils::unzip(zip, list = TRUE)$Name)
    for (member in inside[grepl("[.]csv$", inside, ignore.case = TRUE)]) {
      con <- unz(zip, member, open = "r")
      got <- tryCatch(aemo_scan(con, key, ids, basename(member)), finally = close(con))
      tables <<- union(tables, attr(got, "tables"))
      pieces <<- c(pieces, got)
    }
    zips <- inside[grepl("[.]zip$", inside, ignore.case = TRUE)]
    if (!is.null(from)) {
      time <- aemo_file_time(zips, prefix)
      zips <- zips[is.na(time) | (time > from & time <= to)]
    }
    if (length(zips) == 0L) return(invisible())
    tmp <- tempfile("aemo_unzip_")
    on.exit(unlink(tmp, recursive = TRUE))
    # junkpaths: a name inside an archive never decides where it is written.
    utils::unzip(zip, files = zips, exdir = tmp, junkpaths = TRUE)
    for (z in file.path(tmp, basename(zips))) walk(z)
  }
  tryCatch(walk(path), error = function(e) {
    if (inherits(e, "rlang_error")) stop(e)
    aemo_damaged("{.file {basename(path)}} could not be unpacked.")
  })
  table <- paste(key, collapse = " ")
  if (length(tables) > 0L && !table %in% tables) {
    aemo_changed(c(
      "{.file {basename(path)}} no longer holds the table {.val {table}}.",
      "i" = "It holds {.val {tables}}."
    ))
  }
  if (length(pieces) == 0L) return(NULL)
  aemo_columns(pieces, spec, basename(path))
}

# The time in a NEMweb file name: PUBLIC_DISPATCHIS_202612270830_<number>.zip, or
# a day alone. NA for a file of another kind.
aemo_file_time <- function(names, prefix) {
  rx <- paste0("^", prefix, "([0-9]{8})([0-9]{4})?[_.].*$")
  digits <- ifelse(grepl(rx, names, ignore.case = TRUE),
                   paste0(sub(rx, "\\1\\2", names, ignore.case = TRUE), "0000"), NA)
  as.POSIXct(substr(digits, 1L, 12L), format = "%Y%m%d%H%M", tz = AEMO_TIMEZONE)
}
