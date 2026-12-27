# Which files hold a stretch of time
#
# AEMO publishes the same tables in up to three places:
#   Reports/Current   one small file per run, kept for days to months
#   Reports/Archive   the same files rolled up by day, week or month, kept
#                     for about 13 months
#   MMSDM             one file per table per month, from January 2015. It
#                     holds the final figures, after any price revision.
# For each stretch of a request the cheapest place that holds it is used.

AEMO_MMSDM_BASE <- "https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM"

#' @noRd
aemo_mmsdm_base <- function() {
  sub("/+$", "", getOption("aemo.mmsdm_base", default = AEMO_MMSDM_BASE))
}

# First month for which MMSDM has one file per table. Earlier months are
# single zips of about 2 GB.
AEMO_MMSDM_FIRST <- as.Date("2015-01-01")

AEMO_BID_GAP <- "AEMO's archive has no tables of offers from March 2021 to July 2024."

# One entry per table.
#   key        report and table names inside the file
#   time       column that places a row in time
#   current    folder under Reports/Current, with file pattern
#   step       minutes covered by one Current file
#   lag        minutes from the end of the interval to the time in its name
#   archive    folder under Reports/Archive
#   shift      minutes from midnight on the day in a rollup's name to the
#              start of what it covers
#   mmsdm      table name in the monthly archive
#   monthly    "always" uses MMSDM whenever it has the month (final prices)
#   grid       minutes between rows, to spot missing intervals
#   day_start  hours from midnight on the 1st to the start of a monthly file
#   ahead      minutes by which the label of a run is ahead of the clock
#   note       what to tell the user when nothing is found
#' @noRd
aemo_report <- function(name) {
  dispatchis <- function(table, mmsdm, monthly = "cheapest") {
    list(key = c("DISPATCH", table), time = "settlementdate",
         current = "DispatchIS_Reports", archive = "DispatchIS_Reports",
         pattern = "^PUBLIC_DISPATCHIS_[0-9]", step = 5, lag = 0, shift = 0,
         mmsdm = mmsdm, monthly = monthly, grid = 5)
  }
  switch(name,
    price = dispatchis("PRICE", "DISPATCHPRICE", "always"),
    regionsum = dispatchis("REGIONSUM", "DISPATCHREGIONSUM"),
    interconnector = dispatchis("INTERCONNECTORRES", "DISPATCHINTERCONNECTORRES"),
    constraint = dispatchis("CONSTRAINT", "DISPATCHCONSTRAINT"),
    trading_price = list(
      key = c("TRADING", "PRICE"), time = "settlementdate",
      mmsdm = "TRADINGPRICE", monthly = "always", grid = 30),
    scada = list(
      key = c("DISPATCH", "UNIT_SCADA"), time = "settlementdate",
      current = "Dispatch_SCADA", archive = "Dispatch_SCADA",
      pattern = "^PUBLIC_DISPATCHSCADA_[0-9]", step = 5, lag = 0, shift = 0,
      mmsdm = "DISPATCH_UNIT_SCADA", monthly = "cheapest", grid = 5),
    unit_solution = list(
      key = c("DISPATCH", "UNIT_SOLUTION"), time = "settlementdate",
      current = "Next_Day_Dispatch", pattern = "^PUBLIC_NEXT_DAY_DISPATCH_[0-9]",
      market_day = TRUE, mmsdm = "DISPATCHLOAD", monthly = "cheapest", grid = 5),
    bid_day = list(
      key = c("BID", "BIDDAYOFFER_D"), time = "settlementdate",
      current = "Bidmove_Complete", pattern = "^PUBLIC_BIDMOVE_COMPLETE_[0-9]",
      market_day = TRUE, mmsdm = "BIDDAYOFFER_D", monthly = "cheapest",
      day_start = 4, note = AEMO_BID_GAP),
    bid_period = list(
      key = c("BID", "BIDPEROFFER_D"), time = "interval_datetime",
      current = "Bidmove_Complete", pattern = "^PUBLIC_BIDMOVE_COMPLETE_[0-9]",
      market_day = TRUE, mmsdm = "BIDPEROFFER_D", monthly = "cheapest", grid = 5,
      day_start = 4, note = AEMO_BID_GAP),
    rooftop_actual = list(
      key = c("ROOFTOP", "ACTUAL"), time = "interval_datetime",
      current = "ROOFTOP_PV/ACTUAL", archive = "ROOFTOP_PV/ACTUAL",
      pattern = "^PUBLIC_ROOFTOP_PV_ACTUAL_[A-Z]+_[0-9]", step = 30, lag = 30,
      shift = -60, mmsdm = "ROOFTOP_PV_ACTUAL", monthly = "cheapest", grid = 30),
    rooftop_forecast = list(
      key = c("ROOFTOP", "FORECAST"), time = "version_datetime",
      current = "ROOFTOP_PV/FORECAST", archive = "ROOFTOP_PV/FORECAST",
      pattern = "^PUBLIC_ROOFTOP_PV_FORECAST_[0-9]", step = 30, lag = 0,
      shift = -30, mmsdm = "ROOFTOP_PV_FORECAST", monthly = "cheapest"),
    operational_demand = list(
      key = c("OPERATIONAL_DEMAND", "ACTUAL"), time = "interval_datetime",
      current = "Operational_Demand/ACTUAL_HH",
      archive = "Operational_Demand/ACTUAL_HH",
      pattern = "^PUBLIC_ACTUAL_OPERATIONAL_DEMAND_HH_[0-9]", step = 30, lag = 0,
      shift = -30, mmsdm = "DEMANDOPERATIONALACTUAL", monthly = "cheapest",
      grid = 30),
    operational_demand_less_snsg = list(
      key = c("OPERATIONAL_DEM_LESS_SNSG", "ACTUAL"), time = "interval_datetime",
      current = "Operational_Demand_Less_SNSG/ACTUAL_HH",
      archive = "Operational_Demand_Less_SNSG/ACTUAL_HH",
      pattern = "^PUBLIC_ACTUAL_OPERATIONAL_DEM_LESS_SNSG_HH_[0-9]", step = 30,
      lag = 0, shift = -30, grid = 30),
    predispatch_price = list(
      key = c("PREDISPATCH", "REGION_PRICES"), time = "run_datetime",
      current = "PredispatchIS_Reports", archive = "PredispatchIS_Reports",
      pattern = "^PUBLIC_PREDISPATCHIS_[0-9]", step = 30, lag = 0, shift = 0,
      mmsdm = "PREDISPATCHPRICE", mmsdm_dir = "PREDISP_ALL_DATA",
      monthly = "cheapest", grid = 30, day_start = 4, ahead = 30),
    predispatch_region = list(
      key = c("PREDISPATCH", "REGION_SOLUTION"), time = "run_datetime",
      current = "PredispatchIS_Reports", archive = "PredispatchIS_Reports",
      pattern = "^PUBLIC_PREDISPATCHIS_[0-9]", step = 30, lag = 0, shift = 0,
      mmsdm = "PREDISPATCHREGIONSUM", mmsdm_dir = "PREDISP_ALL_DATA",
      monthly = "cheapest", grid = 30, day_start = 4, ahead = 30),
    p5min = list(
      key = c("P5MIN", "REGIONSOLUTION"), time = "run_datetime",
      current = "P5_Reports", archive = "P5_Reports",
      pattern = "^PUBLIC_P5MIN_[0-9]", step = 5, lag = 0, shift = 0,
      mmsdm = "P5MIN_REGIONSOLUTION", monthly = "cheapest", grid = 5,
      ahead = 5),
    pasa_short = list(
      key = c("STPASA", "REGIONSOLUTION"), time = "run_datetime",
      current = "Short_Term_PASA_Reports", archive = "Short_Term_PASA_Reports",
      pattern = "^PUBLIC_STPASA_[0-9]", step = 60, lag = 0, shift = 0,
      mmsdm = "STPASA_REGIONSOLUTION", monthly = "cheapest", grid = 60),
    pasa_medium = list(
      key = c("MTPASA", "REGIONRESULT"), time = "run_datetime",
      current = "Medium_Term_PASA_Reports", archive = "Medium_Term_PASA_Reports",
      pattern = "^PUBLIC_MTPASA_[0-9]", step = 60, lag = 0, shift = 0,
      mmsdm = "MTPASA_REGIONRESULT", monthly = "cheapest", sparse = TRUE),
    cli::cli_abort("Internal error: unknown report {.val {name}}.")
  )
}

# Folder listings, kept for a short while so that one call does not ask for
# the same listing several times.
.aemo_listings <- new.env(parent = emptyenv())

#' @noRd
aemo_list_dir <- function(path) {
  key <- paste0(aemo_base_url(), aemo_mmsdm_base(), path)
  keep_for <- if (grepl("/Current/", path, ignore.case = TRUE)) 60 else 3600
  hit <- .aemo_listings[[key]]
  if (!is.null(hit) && difftime(Sys.time(), hit$at, units = "secs") < keep_for) {
    return(hit$files)
  }
  files <- aemo_nemweb_ls(path)
  assign(key, list(at = Sys.time(), files = files), envir = .aemo_listings)
  files
}

#' Files of one MMSDM table in one month.
#'
#' Reads the folder listing rather than building the name: names changed in
#' August 2024 (`PUBLIC_DVD_X_202407010000.zip`, then
#' `PUBLIC_ARCHIVE#X#FILE01#202408010000.zip`), and big tables are split.
#' @param month First day of the month, as a Date.
#' @return A listing with zero rows when AEMO has not published the table for
#'   that month.
#' @noRd
aemo_mmsdm_files <- function(table, month, dir = "DATA") {
  none <- data.frame(name = character(0), modified = character(0),
                     size = numeric(0), url = character(0))
  if (month < AEMO_MMSDM_FIRST) return(none)
  path <- sprintf("%s/%s/MMSDM_%s/MMSDM_Historical_Data_SQLLoader/%s/",
                  aemo_mmsdm_base(), format(month, "%Y"),
                  format(month, "%Y_%m"), dir)
  files <- tryCatch(aemo_list_dir(path),
                    aemo_http_404 = function(e) none)
  rx <- sprintf("^PUBLIC_(ARCHIVE#%s#(ALL#)?FILE[0-9]+#|DVD_%s[0-9]?_)[0-9]{12}\\.zip$",
                table, table)
  files[grepl(rx, files$name, ignore.case = TRUE), , drop = FALSE]
}

#' The newest month for which MMSDM has a table, looking back from today.
#' @noRd
aemo_mmsdm_latest <- function(table, before = aemo_today(), months = 4L) {
  first <- aemo_month_start(as.Date(before))
  for (i in seq_len(months)) {
    first <- aemo_month_start(first - 1)
    files <- aemo_mmsdm_files(table, first)
    if (nrow(files) > 0L) return(list(month = first, files = files))
  }
  cli::cli_abort(c(
    "AEMO's monthly archive has no {.val {table}} file in the {months} months before {format(as.Date(before), '%B %Y')}.",
    "i" = "Looked under {.url {aemo_mmsdm_base()}}."
  ), class = "aemo_no_data", call = NULL)
}

#' @noRd
aemo_month_start <- function(d) as.Date(format(d, "%Y-%m-01"))

#' @noRd
aemo_next_month <- function(d) aemo_month_start(aemo_month_start(d) + 31)

#' Read a whole MMSDM table for one month.
#' @noRd
aemo_mmsdm_table <- function(table, key, files, contains = NULL) {
  aemo_check_size(files)
  parts <- lapply(files$url, function(u) {
    aemo_read_zip(aemo_download_cached(u), key, contains)
  })
  df <- aemo_types(aemo_stack(parts))
  attr(df, "aemo_files") <- files$url
  df
}

#' What each file covers, as an open start and a closed end.
#' @noRd
aemo_file_spans <- function(files, rep, place) {
  utc <- function(x) as.POSIXct(x, tz = AEMO_TIMEZONE)
  if (nrow(files) == 0L) {
    files$from <- files$to <- as.POSIXct(character(0), tz = AEMO_TIMEZONE)
    return(files)
  }
  if (place == "archive") {
    days <- aemo_archive_days(files$name)
    ok <- lengths(days) > 0L
    files <- files[ok, , drop = FALSE]
    days <- days[ok]
    files$from <- aemo_midnight(do.call(c, lapply(days, min))) + rep$shift * 60
    files$to <- aemo_midnight(do.call(c, lapply(days, max)) + 1) + rep$shift * 60
    return(files)
  }
  ts <- aemo_file_timestamp(files$name)
  files <- files[!is.na(ts), , drop = FALSE]
  ts <- ts[!is.na(ts)]
  if (isTRUE(rep$market_day)) {
    # A market day runs from 04:00 to 04:00 the next day.
    files$from <- ts + 4 * 3600
    files$to <- ts + 28 * 3600
  } else {
    files$to <- ts - rep$lag * 60
    files$from <- files$to - rep$step * 60
  }
  files
}

#' @noRd
aemo_midnight <- function(d) {
  as.POSIXct(paste(format(d, "%Y-%m-%d"), "00:00:00"), tz = AEMO_TIMEZONE)
}

#' The window that holds the newest run of a forecast.
#' @noRd
aemo_latest_run <- function(name) {
  rep <- aemo_report(name)
  dir <- sprintf("/Reports/Current/%s/", rep$current)
  f <- aemo_list_dir(dir)
  f <- f[grepl(rep$pattern, f$name, ignore.case = TRUE), , drop = FALSE]
  t <- aemo_file_timestamp(f$name)
  if (length(t) == 0L || all(is.na(t))) {
    cli::cli_abort("NEMweb's folder {.file {dir}} holds no run at the moment.",
                   class = "aemo_no_data", call = NULL)
  }
  last <- max(t, na.rm = TRUE)
  list(start = last - rep$step * 60, end = last)
}

#' Which runs of a forecast to read, from the arguments of a function.
#' @noRd
aemo_run_window <- function(name, start, end, run_datetime = NULL) {
  if (is.null(start) != is.null(end)) {
    cli::cli_abort("Give both {.arg start} and {.arg end}, or neither for the newest run.",
                   class = "aemo_bad_argument", call = NULL)
  }
  when <- if (!is.null(start)) aemo_validate_period(start, end)
  if (!is.null(run_datetime)) {
    run <- aemo_parse_time(run_datetime, "run_datetime")
    if (!is.null(when) && (run <= when$start || run > when$end)) {
      cli::cli_abort(c(
        "{.arg run_datetime} is outside the period from {.arg start} to {.arg end}.",
        "i" = "With {.arg run_datetime} you can leave both out."
      ), class = "aemo_bad_argument", call = NULL)
    }
    step <- aemo_report(name)$step
    if (as.numeric(run) %% (step * 60) != 0) {
      cli::cli_abort("Runs are labelled every {step} minutes, on the hour and after.",
                     class = "aemo_bad_argument", call = NULL)
    }
    return(list(start = run - step * 60, end = run))
  }
  when %||% aemo_latest_run(name)
}

#' Decide which files to read.
#'
#' @return A list with `reads` (a list of `list(files, from, to, place)`) and
#'   `gaps` (stretches nobody holds).
#' @noRd
aemo_plan <- function(rep, start, end, now = aemo_now()) {
  end <- min(end, now + (rep$ahead %||% 0) * 60)
  if (start >= end) {
    return(list(reads = list(), gaps = list(), future = TRUE))
  }
  days <- seq(as.Date(start, tz = AEMO_TIMEZONE),
              as.Date(end, tz = AEMO_TIMEZONE) + 1, by = "day")
  cuts <- aemo_midnight(days)
  if (isTRUE(rep$market_day) || !is.null(rep$day_start)) {
    cuts <- sort(c(cuts, cuts + 4 * 3600))
  }
  cuts <- cuts[cuts > start & cuts < end]
  from <- c(start, cuts)
  to <- c(cuts, end)
  month <- aemo_month_start(as.Date(from, tz = AEMO_TIMEZONE))
  # Some tables are filed by market day, so the small hours of the 1st are in
  # the file of the month before.
  if (!is.null(rep$day_start)) {
    month <- aemo_month_start(as.Date(from - rep$day_start * 3600,
                                      tz = AEMO_TIMEZONE))
  }

  request <- 1e6 # a request costs about as much time as a megabyte
  spans <- list()
  place_files <- function(place) {
    if (is.null(spans[[place]])) {
      dir <- rep[[place]]
      if (is.null(dir)) {
        spans[[place]] <<- FALSE
      } else {
        folder <- if (place == "current") "Current" else "Archive"
        f <- aemo_list_dir(sprintf("/Reports/%s/%s/", folder, dir))
        f <- f[grepl(rep$pattern, f$name, ignore.case = TRUE) &
                 grepl("\\.zip$", f$name, ignore.case = TRUE), , drop = FALSE]
        spans[[place]] <<- aemo_file_spans(f, rep, place)
      }
    }
    if (is.data.frame(spans[[place]])) spans[[place]] else NULL
  }
  # Files of one place that hold a chunk, or NULL if it does not reach it.
  held <- function(place, a, b) {
    f <- place_files(place)
    if (is.null(f) || nrow(f) == 0L) return(NULL)
    hit <- f[f$from < b & f$to > a, , drop = FALSE]
    if (nrow(hit) == 0L) {
      # Runs issued a few times a month: an empty day is not a gap.
      reaches <- min(f$from) <= a && (place == "current" || max(f$to) >= b)
      if (isTRUE(rep$sparse) && reaches) return(hit)
      return(NULL)
    }
    if (!isTRUE(rep$sparse) && min(hit$from) > a &&
        (place == "archive" || min(f$from) > a)) {
      return(NULL)
    }
    if (place == "archive" && max(hit$to) < b) return(NULL)
    hit
  }
  cost <- function(f) sum(f$size, na.rm = TRUE) + request * nrow(f)

  reads <- list()
  gaps <- list()
  for (m in unique(month)) {
    m <- as.Date(m, origin = "1970-01-01")
    idx <- which(month == m)
    monthly <- if (!is.null(rep$mmsdm) && aemo_midnight(aemo_next_month(m)) < now) {
      aemo_mmsdm_files(rep$mmsdm, m, rep$mmsdm_dir %||% "DATA")
    }
    has_month <- !is.null(monthly) && nrow(monthly) > 0L
    if (has_month && identical(rep$monthly, "always")) {
      reads[[length(reads) + 1L]] <- list(
        files = monthly, from = from[min(idx)], to = to[max(idx)], place = "mmsdm")
      next
    }
    picks <- lapply(idx, function(i) {
      opts <- list(archive = held("archive", from[i], to[i]),
                   current = held("current", from[i], to[i]))
      opts <- opts[!vapply(opts, is.null, logical(1))]
      if (length(opts) == 0L) return(NULL)
      best <- which.min(vapply(opts, cost, numeric(1)))
      list(files = opts[[best]], from = from[i], to = to[i],
           place = names(opts)[best])
    })
    missing <- vapply(picks, is.null, logical(1))
    small <- unique(do.call(rbind, lapply(picks[!missing], function(p) p$files)))
    if (has_month && (any(missing) || cost(monthly) < cost(small))) {
      reads[[length(reads) + 1L]] <- list(
        files = monthly, from = from[min(idx)], to = to[max(idx)], place = "mmsdm")
      next
    }
    reads <- c(reads, picks[!missing])
    for (i in idx[missing]) {
      gaps[[length(gaps) + 1L]] <- c(from[i], to[i])
    }
  }
  list(reads = reads, gaps = gaps, future = FALSE)
}

#' Stop before a very large download.
#' @noRd
aemo_check_size <- function(files) {
  files <- files[!duplicated(files$url), , drop = FALSE]
  d <- aemo_cache_dir()
  cached <- file.exists(file.path(d, paste0(
    vapply(files$url, aemo_digest_url, character(1)), ".zip")))
  total <- sum(files$size[!cached], na.rm = TRUE)
  limit <- getOption("aemo.max_download_mb", 500)
  if (total > limit * 1e6) {
    cli::cli_abort(c(
      "This request needs {aemo_format_bytes(total)} of downloads, more than the limit of {limit} MB.",
      "i" = "Ask for a shorter period, or raise the limit with {.code options(aemo.max_download_mb = {ceiling(total / 1e6 / 100) * 100})}."
    ), class = "aemo_too_large", call = NULL)
  }
  n <- sum(!cached)
  if (n > 1L || total > 2e7) {
    cli::cli_inform("Downloading {n} file{?s} from NEMweb ({aemo_format_bytes(total)}).")
  }
  invisible(total)
}

#' Fetch the rows of a report that fall in `(start, end]`.
#'
#' @param name A report known to [aemo_report()].
#' @param contains Values to look for, passed to the reader.
#' @param check_gaps Warn when intervals are missing.
#' @return A data frame with typed columns, and the addresses read in
#'   attribute `"aemo_files"`.
#' @noRd
aemo_fetch <- function(name, start, end, contains = NULL, check_gaps = TRUE,
                       now = aemo_now()) {
  rep <- aemo_report(name)
  plan <- aemo_plan(rep, start, end, now = now)
  if (length(plan$reads) == 0L) aemo_abort_nothing(rep, start, end, plan)

  all_files <- do.call(rbind, lapply(plan$reads, function(r) {
    r$files[, c("name", "url", "size"), drop = FALSE]
  }))
  aemo_check_size(all_files)

  failed <- character(0)
  used <- character(0)
  last_error <- NULL
  parts <- list()
  open <- list() # rollups and monthly files may serve several chunks
  bar <- length(unique(all_files$url)) > 5L
  if (bar) {
    cli::cli_progress_bar("Reading NEMweb files", total = nrow(all_files))
  }
  for (r in plan$reads) {
    for (i in seq_len(nrow(r$files))) {
      url <- r$files$url[i]
      if (bar) cli::cli_progress_update()
      if (url %in% failed) next
      df <- tryCatch({
        path <- aemo_download_cached(url, quiet = TRUE)
        lag <- rep$lag %||% 0
        aemo_read_zip(path, rep$key, contains,
                      from = r$from + lag * 60, to = r$to + lag * 60,
                      step = rep$step)
      },
      aemo_missing_table = function(e) stop(e),
      aemo_damaged_file = function(e) {
        aemo_forget_file(url)
        failed <<- c(failed, url)
        last_error <<- e
        NULL
      },
      aemo_download_error = function(e) {
        failed <<- c(failed, url)
        last_error <<- e
        NULL
      })
      if (is.null(df)) next
      used <- c(used, url)
      df <- aemo_types(aemo_add_run_time(df))
      parts[[length(parts) + 1L]] <- aemo_in_window(df, rep, r$from, r$to)
    }
  }
  if (bar) cli::cli_progress_done()

  if (length(parts) == 0L) {
    if (!is.null(last_error)) stop(last_error)
    aemo_abort_nothing(rep, start, end, plan)
  }
  out <- aemo_stack_typed(parts)
  if (length(failed) > 0L) {
    cli::cli_warn(c(
      "{length(unique(failed))} NEMweb file{?s} could not be read, so the result is missing those times.",
      "i" = "First: {.url {failed[1]}}",
      "i" = "Run the call again to retry; files already downloaded are kept."
    ), class = "aemo_partial_download", call = NULL)
  }
  if (length(plan$gaps) > 0L) {
    first <- min(do.call(c, lapply(plan$gaps, `[`, 1L)))
    last <- max(do.call(c, lapply(plan$gaps, `[`, 2L)))
    cli::cli_warn(c(
      "NEMweb does not hold all of the period asked for.",
      "i" = "Nothing was found for parts of {aemo_say_time(first)} to {aemo_say_time(last)}. The newest days of some reports appear only the next morning."
    ), class = "aemo_partial_period", call = NULL)
  } else if (check_gaps && is.null(contains) && length(failed) == 0L) {
    aemo_warn_gaps(out, rep, start, min(end, now))
  }
  attr(out, "aemo_files") <- unique(used)
  out
}

#' @noRd
aemo_forget_file <- function(url) {
  slug <- aemo_digest_url(url)
  unlink(list.files(aemo_cache_dir(), pattern = paste0("^", slug, "\\."),
                    full.names = TRUE))
}

#' Rows inside `(from, to]`; bids are dated by market day.
#' @noRd
aemo_in_window <- function(df, rep, from, to) {
  if (nrow(df) == 0L) return(df)
  t <- df[[rep$time]]
  if (is.null(t) || !inherits(t, "POSIXct")) {
    cli::cli_abort("AEMO's file has no usable {.field {rep$time}} column.",
                   class = "aemo_missing_table", call = NULL)
  }
  keep <- if (rep$key[2L] == "BIDDAYOFFER_D") {
    t + 4 * 3600 < to & t + 28 * 3600 > from
  } else {
    t > from & t <= to
  }
  df[!is.na(keep) & keep, , drop = FALSE]
}

#' @noRd
aemo_abort_nothing <- function(rep, start, end, plan) {
  early <- as.Date(start, tz = AEMO_TIMEZONE) < AEMO_MMSDM_FIRST
  why <- if (isTRUE(plan$future)) {
    "The period has not happened yet."
  } else if (early) {
    c("AEMO's monthly archive has one file per table from January 2015.",
      "Months from July 2009 to December 2014 are single files of about 2 GB each: see {.url {paste0(aemo_mmsdm_base(), '/2014/')}}.")
  } else if (is.null(rep$mmsdm)) {
    "AEMO keeps this report for about 13 months and does not archive it."
  } else {
    "AEMO's monthly archive has no {.val {rep$mmsdm}} file for that month, and NEMweb's recent files do not reach it."
  }
  if (!isTRUE(plan$future)) why <- c(why, rep$note)
  names(why) <- rep("i", length(why))
  cli::cli_abort(c(
    "NEMweb holds no data from {aemo_say_time(start)} to {aemo_say_time(end)}.",
    why
  ), class = "aemo_no_data", call = NULL)
}

#' Warn about intervals that should be there and are not.
#' @noRd
aemo_warn_gaps <- function(df, rep, start, end) {
  if (is.null(rep$grid) || nrow(df) == 0L) return(invisible())
  step <- rep$grid * 60
  # The newest interval may not be out yet.
  end <- min(end, aemo_now() - 2 * step - (rep$lag %||% 0) * 60)
  first <- (floor(as.numeric(start) / step) + 1) * step
  if (first > as.numeric(end)) return(invisible())
  want <- seq(first, as.numeric(end), by = step)
  lost <- setdiff(want, as.numeric(unique(df[[rep$time]])))
  if (length(lost) > 0L) {
    at <- aemo_say_time(as.POSIXct(lost[1L], origin = "1970-01-01",
                                   tz = AEMO_TIMEZONE))
    cli::cli_warn(c(
      "{length(lost)} of {length(want)} intervals {?is/are} missing from AEMO's files.",
      "i" = "The first missing one ends at {at}."
    ), class = "aemo_missing_intervals", call = NULL)
  }
  invisible()
}
