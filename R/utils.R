# Internal helpers

#' @noRd
`%||%` <- function(x, y) if (is.null(x)) y else x

#' NEM market timezone: fixed AEST (UTC+10), no daylight saving.
#'
#' AEMO's files are stamped in Australian Eastern Standard Time all year.
#' `"Australia/Brisbane"` keeps that clock; `"Australia/Sydney"` would move
#' every summer interval by an hour.
#' @noRd
AEMO_TIMEZONE <- "Australia/Brisbane"

#' The time and the market's date. Tests put the clock back.
#' @noRd
aemo_now <- function() Sys.time()

#' @noRd
aemo_today <- function() as.Date(aemo_now(), tz = AEMO_TIMEZONE)

#' @noRd
AEMO_REGIONS <- c("NSW1", "QLD1", "SA1", "TAS1", "VIC1")

#' @noRd
AEMO_LICENCE <- "AEMO Copyright Permissions Notice"

#' @noRd
aemo_format_bytes <- function(x) {
  if (is.na(x) || x < 1000) return(paste0(x, " B"))
  units <- c("KB", "MB", "GB", "TB")
  for (i in seq_along(units)) {
    x <- x / 1000
    if (x < 1000 || i == length(units)) {
      return(sprintf("%.1f %s", x, units[i]))
    }
  }
}

#' A few identifiers for a title.
#' @noRd
aemo_list_some <- function(x, n = 4L) {
  if (length(x) <= n) return(paste(x, collapse = ", "))
  paste0(paste(x[seq_len(n)], collapse = ", "), " and ", length(x) - n, " more")
}

#' @noRd
aemo_say_time <- function(x) format(x, "%Y-%m-%d %H:%M", tz = AEMO_TIMEZONE)

#' @noRd
aemo_clean_names <- function(x) {
  x <- tolower(x)
  x <- gsub("[^a-z0-9]+", "_", x)
  gsub("^_+|_+$", "", x)
}

# --- Arguments ---------------------------------------------------------------

#' Check region codes. `NULL` means every region.
#' @noRd
aemo_validate_region <- function(region) {
  if (is.null(region)) return(AEMO_REGIONS)
  if (!is.character(region) || length(region) == 0L || anyNA(region)) {
    cli::cli_abort("{.arg region} must be region codes such as {.val NSW1}.",
                   class = "aemo_bad_argument", call = NULL)
  }
  region <- toupper(trimws(region))
  short <- region %in% sub("1$", "", AEMO_REGIONS)
  region[short] <- paste0(region[short], "1")
  bad <- setdiff(region, AEMO_REGIONS)
  if (length(bad) > 0L) {
    cli::cli_abort(c(
      "Unknown NEM region{?s}: {.val {bad}}.",
      "i" = "Valid regions: {.val {AEMO_REGIONS}}.",
      "i" = "Western Australia and the Northern Territory are not in the NEM."
    ), class = "aemo_bad_argument", call = NULL)
  }
  unique(region)
}

#' Check a vector of identifiers (units, constraints, interconnectors).
#' @noRd
aemo_validate_ids <- function(x, arg, required = FALSE, upper = TRUE) {
  if (is.null(x)) {
    if (!required) return(NULL)
    cli::cli_abort("{.arg {arg}} is required.", class = "aemo_bad_argument",
                   call = NULL)
  }
  if (!is.character(x) || length(x) == 0L || anyNA(x) || !all(nzchar(trimws(x)))) {
    cli::cli_abort("{.arg {arg}} must be a character vector with no missing values.",
                   class = "aemo_bad_argument", call = NULL)
  }
  x <- unique(trimws(x))
  if (upper) toupper(x) else x
}

#' @noRd
aemo_validate_flag <- function(x, arg) {
  if (!is.logical(x) || length(x) != 1L || is.na(x)) {
    cli::cli_abort("{.arg {arg}} must be {.code TRUE} or {.code FALSE}.",
                   class = "aemo_bad_argument", call = NULL)
  }
  x
}

#' Read a time given by the user, in market time.
#'
#' A date means midnight at its start. Text without a time zone is market
#' time. A date-time object is an instant and is converted.
#' @noRd
aemo_parse_time <- function(x, arg = "time") {
  fail <- function() {
    cli::cli_abort(c(
      "{.arg {arg}} must be one date or date-time.",
      "i" = "Use {.val 2026-11-15} or {.val 2026-11-15 14:30}, in market time (UTC+10)."
    ), class = "aemo_bad_argument", call = NULL)
  }
  if (length(x) != 1L || is.na(x)) fail()
  if (inherits(x, "POSIXt")) {
    x <- as.POSIXct(x)
    attr(x, "tzone") <- AEMO_TIMEZONE
    return(x)
  }
  if (inherits(x, "Date")) return(aemo_midnight(x))
  if (!is.character(x)) fail()
  x <- gsub("/", "-", sub("T", " ", trimws(x), fixed = TRUE), fixed = TRUE)
  utc <- grepl("Z$", x)
  x <- sub("Z$", "", x)
  if (!grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$", x)) {
    fail()
  }
  full <- switch(as.character(nchar(x)),
                 "10" = paste0(x, " 00:00:00"), "16" = paste0(x, ":00"), x)
  out <- as.POSIXct(full, format = "%Y-%m-%d %H:%M:%S",
                    tz = if (utc) "UTC" else AEMO_TIMEZONE)
  if (is.na(out)) fail()
  attr(out, "tzone") <- AEMO_TIMEZONE
  out
}

#' Check a period.
#' @noRd
aemo_validate_period <- function(start, end) {
  start <- aemo_parse_time(start, "start")
  end <- aemo_parse_time(end, "end")
  if (end <= start) {
    cli::cli_abort(c(
      "{.arg start} must be before {.arg end}.",
      "i" = "A date means midnight at its start, so one day is {.code start = \"2026-11-15\", end = \"2026-11-16\"}."
    ), class = "aemo_bad_argument", call = NULL)
  }
  list(start = start, end = end)
}

# --- Column types ------------------------------------------------------------

#' Columns that AEMO's data model defines as text.
#'
#' Kept as text even when every value looks like a number: an identifier
#' such as "0123" is not 123. Built from the MMS Data Model Report by
#' `data-raw/text_columns.R`.
#' @noRd
AEMO_TEXT_COLS <- c(
  "acn", "additionalnotes", "address1", "address2", "address3", "address4",
  "adg_id", "agccapability", "agcflag", "authorisedby", "bidtype",
  "cdindicator", "city", "co2e_data_source", "co2e_energy_source",
  "companyrefcode", "connectionpointid", "constraintid", "constrainttype",
  "contractid", "demand_poe_type", "description", "direction", "dispatch",
  "dispatchinterval", "dispatchsubtype", "dispatchtype", "duid", "dynamicrhs",
  "emsmeasurand", "entrytype", "equipmentid", "equipmenttype",
  "exportgenconid", "externalreference", "fromregionid", "genconid",
  "gensetid", "gensetname", "gensettype", "ictype", "impact",
  "importgenconid", "interconnectorid", "intermittentflag", "invalidflag",
  "limittype", "lor", "lrc", "mii_status", "mktgeneratorind", "modifications",
  "mtpasa", "name", "normallyonflag", "normalstatus", "noticetype",
  "ocd_status", "operation", "outagestatuscode", "ownerid",
  "p5min_scope_override", "parameterterm1", "parameterterm2",
  "parameterterm3", "participantclassid", "participantid", "paymenttype",
  "physicaldetailsflag", "postcode", "predispatch", "predispatchseqno",
  "price_confidence", "price_status", "primarybusiness", "reason",
  "rebidexplanation", "regionfrom", "regionid", "regionto",
  "resubmitreason", "rsoid", "runtype", "schedule_type", "scope", "service",
  "source", "spd_id", "spd_type", "spinningflag", "spinningreserveflag",
  "ssm_groupid", "ssm_regionid", "starttype", "state", "stationid",
  "stationname", "status", "stpasa", "substationid", "systemsecurity",
  "type", "typeid", "voltage", "voltlevel"
)

AEMO_TIME_RX <- "^[0-9]{4}[/-][0-9]{2}[/-][0-9]{2}( [0-9]{2}:[0-9]{2}:[0-9]{2}([.][0-9]+)?)?$"
AEMO_TIME_COLS_RX <- "date$|datetime$|time$|^lastchanged$|^day$|^start_$|^valid(from|to)$"

#' Give the text columns of a table their types.
#'
#' Whole columns are converted or left alone. A column becomes a number only
#' when every value in it is one, so nothing turns into `NA` on the way.
#' @noRd
aemo_types <- function(df) {
  if (!is.data.frame(df)) return(df)
  keep <- attributes(df)
  for (nm in names(df)) {
    x <- df[[nm]]
    if (!is.character(x) || nm %in% AEMO_TEXT_COLS) next
    u <- unique(x)
    v <- u[!is.na(u)]
    if (length(v) == 0L) {
      df[[nm]] <- if (grepl(AEMO_TIME_COLS_RX, nm)) {
        as.POSIXct(rep(NA_real_, length(x)), origin = "1970-01-01",
                   tz = AEMO_TIMEZONE)
      } else {
        rep(NA_real_, length(x))
      }
    } else if (all(grepl(AEMO_TIME_RX, v))) {
      df[[nm]] <- aemo_parse_col_time(u)[match(x, u)]
    } else {
      num <- suppressWarnings(as.numeric(u))
      if (!anyNA(num[!is.na(u)]) && !any(grepl("^0[xX]|^[iInN]", v))) {
        df[[nm]] <- num[match(x, u)]
      }
    }
  }
  attr(df, "aemo_files") <- keep$aemo_files
  df
}

#' Read AEMO's timestamps.
#'
#' Market time is always UTC+10, so the sum can be done on numbers, which is
#' many times faster than `strptime()` for the millions of times in a big file.
#' R's Brisbane zone had summer time for three years to 1992, so older dates
#' take the slow way.
#' @noRd
aemo_parse_col_time <- function(x) {
  x <- as.character(x)
  day <- substr(x, 1L, 10L)
  u <- unique(day)
  date <- as.Date(gsub("/", "-", u, fixed = TRUE), format = "%Y-%m-%d")
  at <- match(day, u)
  part <- function(i) {
    v <- suppressWarnings(as.integer(substr(x, i, i + 1L)))
    v[!is.na(x) & nchar(x) == 10L] <- 0L
    v
  }
  secs <- as.numeric(date)[at] * 86400 + part(12L) * 3600 + part(15L) * 60 +
    part(18L) - 36000
  out <- as.POSIXct(secs, origin = "1970-01-01", tz = AEMO_TIMEZONE)
  old <- which(date[at] < as.Date("1993-01-01"))
  if (length(old) > 0L) {
    text <- gsub("/", "-", x[old], fixed = TRUE)
    bare <- nchar(text) == 10L
    text[bare] <- paste(text[bare], "00:00:00")
    out[old] <- as.POSIXct(text, format = "%Y-%m-%d %H:%M:%S", tz = AEMO_TIMEZONE)
  }
  out
}

#' Stack typed data frames, keeping every column.
#' @noRd
aemo_stack_typed <- function(parts) {
  parts <- parts[!vapply(parts, is.null, logical(1))]
  if (length(parts) == 1L) {
    rownames(parts[[1L]]) <- NULL
    return(parts[[1L]])
  }
  # Column order follows the newest file; dropped columns go to the end.
  cols <- unique(unlist(lapply(rev(parts), names), use.names = FALSE))
  n <- vapply(parts, nrow, integer(1))
  out <- lapply(cols, function(nm) {
    vals <- lapply(parts, `[[`, nm)
    here <- !vapply(vals, is.null, logical(1))
    kinds <- unique(vapply(vals[here & n > 0L], function(v) class(v)[1L],
                           character(1)))
    if (length(kinds) == 0L) kinds <- class(vals[here][[1L]])[1L]
    kind <- if (length(kinds) == 1L) kinds else "character"
    blank <- switch(kind,
      POSIXct = function(k) as.POSIXct(rep(NA_real_, k), origin = "1970-01-01",
                                       tz = AEMO_TIMEZONE),
      numeric = function(k) rep(NA_real_, k),
      function(k) rep(NA_character_, k))
    vals <- Map(function(v, k) {
      if (is.null(v) || k == 0L) return(blank(k))
      if (kind == "character") as.character(v) else v
    }, vals, n)
    v <- do.call(c, vals)
    if (kind == "POSIXct") attr(v, "tzone") <- AEMO_TIMEZONE
    v
  })
  names(out) <- cols
  as.data.frame(out, stringsAsFactors = FALSE, optional = TRUE)
}

#' Add the run time to predispatch rows.
#'
#' `PREDISPATCHSEQNO` is the market day and the half-hour of the run: run 01
#' is the half-hour ending 04:30 and run 48 the one ending 04:00 next day.
#' @noRd
aemo_add_run_time <- function(df) {
  if (is.null(df) || !"predispatchseqno" %in% names(df) ||
      "run_datetime" %in% names(df)) {
    return(df)
  }
  s <- df$predispatchseqno
  run <- as.POSIXct(substr(s, 1L, 8L), format = "%Y%m%d", tz = AEMO_TIMEZONE) +
    4 * 3600 + as.numeric(substr(s, 9L, 10L)) * 1800
  df <- cbind(run_datetime = run, df)
  df
}

# --- Rows --------------------------------------------------------------------

#' Keep the rows of some regions.
#' @noRd
aemo_keep <- function(df, col, values) {
  if (is.null(values) || nrow(df) == 0L) return(df)
  df[toupper(df[[col]]) %in% toupper(values), , drop = FALSE]
}

#' Drop intervention pricing runs unless asked for.
#'
#' When AEMO intervenes it runs dispatch twice. The run with
#' `intervention = 0` sets prices; the one with `1` is what the units were
#' told to do.
#' @noRd
aemo_keep_run <- function(df, intervention) {
  if (intervention || !"intervention" %in% names(df)) return(df)
  df[is.na(df$intervention) | df$intervention == 0, , drop = FALSE]
}

#' Drop repeated rows, keeping the one changed last.
#'
#' Rollups and monthly files overlap by a few hours, and a corrected row is
#' published beside the one it replaces.
#' @noRd
aemo_dedupe <- function(df, by) {
  by <- intersect(by, names(df))
  if (nrow(df) == 0L || length(by) == 0L) return(df)
  files <- attr(df, "aemo_files")
  if ("lastchanged" %in% names(df)) {
    ord <- order(df$lastchanged, na.last = FALSE)
    df <- df[ord, , drop = FALSE]
  }
  key <- do.call(paste, c(lapply(df[by], function(x) {
    if (inherits(x, "POSIXct")) as.numeric(x) else x
  }), sep = "\r"))
  df <- df[!duplicated(key, fromLast = TRUE), , drop = FALSE]
  attr(df, "aemo_files") <- files
  df
}

#' Sort by the named columns and tidy row names.
#' @noRd
aemo_arrange <- function(df, by) {
  files <- attr(df, "aemo_files")
  by <- intersect(by, names(df))
  if (nrow(df) > 1L && length(by) > 0L) {
    df <- df[do.call(order, unname(as.list(df[by]))), , drop = FALSE]
  }
  first <- by
  df <- df[, c(first, setdiff(names(df), first)), drop = FALSE]
  rownames(df) <- NULL
  attr(df, "aemo_files") <- files
  df
}

# --- File names --------------------------------------------------------------

#' The time written in a NEMweb file name.
#'
#' `PUBLIC_DISPATCHIS_202612270830_<sequence>.zip`, or a date alone for a
#' day's file. The first run of 14, 12 or 8 digits that is a real date is
#' used; sequence numbers have 16 digits and are passed over.
#' @noRd
aemo_file_timestamp <- function(filenames) {
  out <- rep(as.POSIXct(NA_real_, origin = "1970-01-01", tz = AEMO_TIMEZONE),
             length(filenames))
  m <- regexpr("(?<![0-9])([0-9]{14}|[0-9]{12}|[0-9]{8})(?![0-9])",
               filenames, perl = TRUE)
  ok <- !is.na(m) & m > 0L
  txt <- substring(filenames, m, m + attr(m, "match.length") - 1L)[ok]
  txt <- substr(paste0(txt, "000000"), 1L, 14L)
  out[ok] <- as.POSIXct(txt, format = "%Y%m%d%H%M%S", tz = AEMO_TIMEZONE)
  out
}

#' Calendar days named by each NEMweb Archive rollup.
#'
#' Daily rollups (`PUBLIC_DISPATCHIS_20260902.zip`) are named by their day.
#' Weekly and monthly ones are named by their first day, or by both ends
#' (`PUBLIC_TRADINGIS_20251012_20251018.zip`).
#' @return A list of Date vectors, one per file.
#' @noRd
aemo_archive_days <- function(filenames) {
  dates <- lapply(filenames, function(f) {
    d <- regmatches(f, gregexpr("(?<![0-9])[0-9]{8}(?![0-9])", f, perl = TRUE))[[1L]]
    d <- as.Date(d, format = "%Y%m%d")
    d[!is.na(d)]
  })
  # A rollup named by one date runs up to the next one with the same stem.
  stem <- sub("_[0-9]{8}.*$", "", filenames)
  single <- lengths(dates) == 1L
  out <- vector("list", length(filenames))
  for (s in unique(stem)) {
    idx <- which(stem == s)
    starts <- sort(unique(do.call(c, c(list(as.Date(character(0))),
                                       dates[intersect(idx, which(single))]))))
    gap <- if (length(starts) > 1L) stats::median(as.numeric(diff(starts))) else 1
    for (i in idx) {
      d <- dates[[i]]
      out[[i]] <- if (length(d) == 0L) {
        as.Date(character(0))
      } else if (length(d) > 1L) {
        seq(min(d), max(d), by = "day")
      } else {
        nxt <- starts[starts > d]
        # A missing rollup must not stretch the one before it.
        len <- if (length(nxt) > 0L) min(as.numeric(nxt[1L] - d), max(gap, 31)) else gap
        if (gap <= 7) len <- min(len, gap)
        seq(d, d + max(len, 1) - 1, by = "day")
      }
    }
  }
  out
}
