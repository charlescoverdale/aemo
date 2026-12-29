# Which NEMweb files hold a stretch of time, and reading them
#
# AEMO publishes the same tables in up to three places:
#   Reports/Current   one small file for each run, kept for days to months
#   Reports/Archive   the same files bundled by day or week, for about 13 months
#   MMSDM             one file for each table and month, from January 2015
# All are found by name in NEMweb's own folder pages.

AEMO_MMSDM <- "/Data_Archive/Wholesale_Electricity/MMSDM"

# What each table is and where it is.
#   what      its name in messages
#   key       report and table names inside the files
#   id        the column that says which region, unit or line a row is for
#   minutes   minutes between rows
#   first     the first day AEMO has it for
#   current, archive   folders under Reports; prefix is how file names start
#   monthly   its name in MMSDM
#   final     TRUE if the monthly file has later revisions, so is used when there
#   market_day  TRUE if a Current file holds a day from 04:00 to 04:00
#   offset    minutes from midnight to the start of an Archive file
#   times, text, numbers, later   its columns: see aemo_columns()
AEMO_REPORTS <- list(
  price = list(
    what = "five-minute prices", key = c("DISPATCH", "PRICE"), id = "regionid",
    minutes = 5, first = "2015-01-01",
    current = "DispatchIS_Reports", archive = "DispatchIS_Reports",
    prefix = "PUBLIC_DISPATCHIS_", monthly = "DISPATCHPRICE", final = TRUE,
    times = "settlementdate", text = c("regionid", "price_status", "lastchanged"),
    numbers = c("intervention", "rrp", "rop", "apcflag", "marketsuspendedflag",
                "raise1secrrp", "raise6secrrp", "raise60secrrp", "raise5minrrp", "raiseregrrp",
                "lower1secrrp", "lower6secrrp", "lower60secrrp", "lower5minrrp", "lowerregrrp"),
    later = c("raise1secrrp", "lower1secrrp")),
  half_hour_price = list(
    what = "half-hour prices", key = c("TRADING", "PRICE"), id = "regionid",
    minutes = 30, first = "2015-01-01", monthly = "TRADINGPRICE", final = TRUE,
    times = "settlementdate", text = c("regionid", "lastchanged"),
    numbers = c("rrp", "rop",
                "raise1secrrp", "raise6secrrp", "raise60secrrp", "raise5minrrp", "raiseregrrp",
                "lower1secrrp", "lower6secrrp", "lower60secrrp", "lower5minrrp", "lowerregrrp"),
    later = c("raise1secrrp", "lower1secrrp")),
  region = list(
    what = "total demand", key = c("DISPATCH", "REGIONSUM"), id = "regionid",
    minutes = 5, first = "2015-01-01",
    current = "DispatchIS_Reports", archive = "DispatchIS_Reports",
    prefix = "PUBLIC_DISPATCHIS_", monthly = "DISPATCHREGIONSUM",
    times = "settlementdate", text = c("regionid", "lastchanged"),
    numbers = c("intervention", "totaldemand", "demand_and_nonschedgen", "initialsupply",
                "clearedsupply", "availablegeneration", "dispatchablegeneration",
                "dispatchableload", "netinterchange", "totalintermittentgeneration",
                "semischedule_clearedmw", "uigf", "ss_solar_uigf", "ss_wind_uigf",
                "ss_solar_clearedmw", "ss_wind_clearedmw"),
    later = c("ss_solar_uigf", "ss_wind_uigf", "ss_solar_clearedmw", "ss_wind_clearedmw")),
  operational = list(
    what = "operational demand", key = c("OPERATIONAL_DEMAND", "ACTUAL"), id = "regionid",
    minutes = 30, first = "2024-08-01",
    current = "Operational_Demand/ACTUAL_HH", archive = "Operational_Demand/ACTUAL_HH",
    prefix = "PUBLIC_ACTUAL_OPERATIONAL_DEMAND_HH_", offset = -30,
    monthly = "DEMANDOPERATIONALACTUAL",
    times = "interval_datetime", text = c("regionid", "lastchanged"),
    numbers = c("operational_demand", "operational_demand_adjustment", "wdr_estimate")),
  operational_less_snsg = list(
    what = "operational demand less significant non-scheduled generation",
    key = c("OPERATIONAL_DEM_LESS_SNSG", "ACTUAL"), id = "regionid",
    minutes = 30, first = "2025-01-31",
    current = "Operational_Demand_Less_SNSG/ACTUAL_HH",
    archive = "Operational_Demand_Less_SNSG/ACTUAL_HH",
    prefix = "PUBLIC_ACTUAL_OPERATIONAL_DEM_LESS_SNSG_HH_", offset = -30,
    times = "interval_datetime", text = c("regionid", "lastchanged"),
    numbers = c("operational_demand_less_snsg", "demand_adjustment", "wdr_estimate")),
  output = list(
    what = "unit output", key = c("DISPATCH", "UNIT_SCADA"), id = "duid",
    minutes = 5, first = "2015-01-01",
    current = "Dispatch_SCADA", archive = "Dispatch_SCADA",
    prefix = "PUBLIC_DISPATCHSCADA_", monthly = "DISPATCH_UNIT_SCADA",
    times = "settlementdate", text = c("duid", "lastchanged"), numbers = "scadavalue",
    later = "lastchanged"),
  target = list(
    what = "unit targets", key = c("DISPATCH", "UNIT_SOLUTION"), id = "duid",
    minutes = 5, first = "2015-01-01",
    current = "Next_Day_Dispatch", prefix = "PUBLIC_NEXT_DAY_DISPATCH_", market_day = TRUE,
    monthly = "DISPATCHLOAD",
    times = "settlementdate", text = c("duid", "lastchanged"),
    numbers = c("intervention", "initialmw", "totalcleared", "availability", "rampuprate",
                "rampdownrate", "semidispatchcap")),
  flow = list(
    what = "interconnector flows", key = c("DISPATCH", "INTERCONNECTORRES"),
    id = "interconnectorid", minutes = 5, first = "2015-01-01",
    current = "DispatchIS_Reports", archive = "DispatchIS_Reports",
    prefix = "PUBLIC_DISPATCHIS_", monthly = "DISPATCHINTERCONNECTORRES",
    times = "settlementdate",
    text = c("interconnectorid", "exportgenconid", "importgenconid", "lastchanged"),
    numbers = c("intervention", "meteredmwflow", "mwflow", "mwlosses", "exportlimit",
                "importlimit", "marginalvalue", "marginalloss", "violationdegree"))
)

# --- Monthly files ----------------------------------------------------------------

aemo_month_folder <- function(month) {
  sprintf("%s/%s/MMSDM_%s/MMSDM_Historical_Data_SQLLoader/DATA/", AEMO_MMSDM,
          format(month, "%Y"), format(month, "%Y_%m"))
}

# The files of one table in one month: none if AEMO has not published it. Names
# changed in August 2024, from PUBLIC_DVD_X_202407010000.zip to
# PUBLIC_ARCHIVE#X#FILE01#202408010000.zip, and big tables may be split.
aemo_month_files <- function(table, month) {
  files <- tryCatch(aemo_folder(aemo_month_folder(month)), aemo_http_404 = function(e) NULL)
  if (is.null(files)) return(NULL)
  rx <- sprintf("^PUBLIC_(ARCHIVE#%s#(ALL#)?FILE[0-9]+#|DVD_%s[0-9]?_)[0-9]{12}[.]zip$", table, table)
  files <- files[grepl(rx, files$name, ignore.case = TRUE), , drop = FALSE]
  if (nrow(files) > 0L) files
}

aemo_month_start <- function(day) as.Date(format(day, "%Y-%m-01"))

aemo_next_month <- function(month) aemo_month_start(month + 31)

# --- Recent files -------------------------------------------------------------------

# The files of a report in Reports/Current or Reports/Archive, with the stretch
# of time each holds: after `from`, up to and including `to`.
aemo_recent_files <- function(report, place) {
  folder <- sprintf("/Reports/%s/%s/", c(current = "Current", archive = "Archive")[[place]], report[[place]])
  all <- aemo_folder(folder)
  time <- aemo_file_time(all$name, report$prefix)
  files <- all[!is.na(time), , drop = FALSE]
  time <- time[!is.na(time)]
  if (nrow(files) == 0L) {
    if (nrow(all) == 0L) return(NULL)
    aemo_changed("NEMweb's folder {.file {folder}} has no files named {.val {report$prefix}}.")
  }
  if (place == "archive") {
    # A bundle runs to the next one. A missing bundle must not stretch the one
    # before it, and the newest is taken to be as long as the one before.
    day <- as.numeric(aemo_day(time))
    days <- sort(unique(day))
    long <- if (length(days) > 1L) diff(days) else 1
    long <- pmin(c(long, long[length(long)]), stats::median(long))
    files$from <- time + (report$offset %||% 0) * 60
    files$to <- files$from + long[match(day, days)] * 86400
  } else if (isTRUE(report$market_day)) {
    files$from <- time + 4 * 3600
    files$to <- time + 28 * 3600
  } else {
    files$from <- time - report$minutes * 60
    files$to <- time
  }
  files
}

# --- Choosing files -----------------------------------------------------------------

# Decide which files to read for the rows after `start`, up to `end`.
#
# Returns `files`, with the stretch to take from each, and `gaps`, the stretches
# that nothing holds.
aemo_plan <- function(report, start, end, now = aemo_now()) {
  cuts <- aemo_midnight(seq(aemo_day(start), aemo_day(end) + 1, by = "day"))
  if (isTRUE(report$market_day)) cuts <- sort(c(cuts, cuts + 4 * 3600))
  cuts <- cuts[cuts > start & cuts < end]
  from <- c(start, cuts)
  to <- c(cuts, end)
  month <- aemo_month_start(aemo_day(from))

  recent <- list()
  holding <- function(a, b) {
    for (place in intersect(c("archive", "current"), names(report))) {
      if (!place %in% names(recent)) recent[place] <<- list(aemo_recent_files(report, place))
      f <- recent[[place]]
      if (is.null(f)) next
      hit <- f[f$from < b & f$to > a, , drop = FALSE]
      if (nrow(hit) == 0L) next
      # The newest files of today may not be out yet, so only the start counts.
      whole <- if (place == "archive") {
        min(hit$from) <= a && max(hit$to) >= b
      } else {
        min(f$from) <= a
      }
      if (whole) return(hit)
    }
    NULL
  }
  # A request costs about as much time as a megabyte.
  cost <- function(f) sum(f$size) + 1e6 * nrow(f)
  take <- function(f, a, b) {
    f$from <- rep(a, nrow(f))
    f$to <- rep(b, nrow(f))
    f
  }

  months <- unique(month)
  if (!is.null(report$monthly) && length(months) > 12L) {
    cli::cli_inform("Looking up {length(months)} months on NEMweb.")
  }
  files <- list()
  gaps <- list()
  for (m in seq_along(months)) {
    i <- which(month == months[m])
    over <- aemo_midnight(aemo_next_month(months[m]))
    monthly <- if (!is.null(report$monthly) && over < now) aemo_month_files(report$monthly, months[m])
    # Recent files reach back about 13 months.
    old <- over < now - 400 * 86400
    if (!is.null(monthly) && (isTRUE(report$final) || old)) {
      files[[length(files) + 1L]] <- take(monthly, from[min(i)], to[max(i)])
      next
    }
    daily <- lapply(i, function(k) holding(from[k], to[k]))
    none <- vapply(daily, is.null, logical(1))
    small <- do.call(rbind, daily)
    if (!is.null(monthly) &&
        (any(none) || cost(monthly) < cost(small[!duplicated(small$url), , drop = FALSE]))) {
      files[[length(files) + 1L]] <- take(monthly, from[min(i)], to[max(i)])
      next
    }
    for (k in which(!none)) {
      files[[length(files) + 1L]] <- take(daily[[k]], from[i[k]], to[i[k]])
    }
    for (k in i[none]) gaps[[length(gaps) + 1L]] <- c(from[k], to[k])
  }

  files <- do.call(rbind, files)
  if (!is.null(files)) {
    # A file may serve two neighbouring stretches: read it once.
    n <- match(files$url, unique(files$url))
    one <- files[!duplicated(n), , drop = FALSE]
    one$from <- do.call(c, lapply(split(files$from, n), min))
    one$to <- do.call(c, lapply(split(files$to, n), max))
    files <- one
  }
  list(files = files, gaps = gaps)
}

# Say how much is to be downloaded, and stop before a very large download.
aemo_check_size <- function(files) {
  file <- vapply(files$url, aemo_saved_path, character(1))
  new <- files[!file.exists(file) | file.mtime(file) < files$modified, , drop = FALSE]
  total <- sum(new$size)
  limit <- aemo_number_option("aemo.max_download_mb", 500)
  if (total > limit * 1e6) {
    raise <- ceiling(total / 1e8) * 100
    cli::cli_abort(c(
      "This needs {aemo_say_size(total)} of downloads, and the limit is {limit} MB.",
      "i" = "Ask for a shorter period, or raise the limit with {.code options(aemo.max_download_mb = {raise})}."
    ), class = "aemo_too_large", call = NULL)
  }
  n <- nrow(new)
  if (n > 1L || total > 2e7) {
    wait <- n * aemo_number_option("aemo.throttle_delay", 1) / 60
    cli::cli_inform(paste0(
      "Downloading {n} file{?s} from NEMweb ({aemo_say_size(total)})",
      if (wait >= 1) ", which takes at least {ceiling(wait)} minute{?s}", "."))
  }
  invisible(total)
}

# --- Fetching -------------------------------------------------------------------------

# The rows of a report after `start`, up to and including `end`.
#
# ids: which regions, units or lines, or NULL for all.
# run: which run to keep when AEMO intervened: "pricing", "physical" or "both".
# Returns a data frame sorted by time and id, always with the same columns. The
# time is `settlementdate` whatever AEMO calls it. The addresses read are in
# attribute "files".
aemo_fetch <- function(name, start, end, ids = NULL, run = NULL) {
  report <- AEMO_REPORTS[[name]]
  now <- aemo_now()
  asked <- c(start, end)
  first <- aemo_midnight(as.Date(report$first))
  if (start >= now || end <= first) aemo_nothing(report, start, end, now)
  if (end > now) {
    cli::cli_inform("That period is not over yet, so the table stops at AEMO's newest interval.")
    end <- now
  }

  told <- FALSE
  once <- function(w) {
    if (told) invokeRestart("muffleWarning")
    told <<- TRUE
  }
  plan <- withCallingHandlers(aemo_plan(report, max(start, first), end, now), aemo_old_list = once)
  if (is.null(plan$files)) aemo_nothing(report, start, end, now)
  if (start < first) plan$gaps <- c(list(c(start, first)), plan$gaps)
  files <- plan$files
  aemo_check_size(files)

  spec <- report[c("times", "text", "numbers", "later")]
  # Files of units are big, so rows for other units are dropped as they are read.
  look_for <- if (report$id == "duid") ids
  read <- function(i) {
    path <- aemo_download(files$url[i], files$modified[i])
    aemo_read_zip(path, report$key, spec, look_for, files$from[i], files$to[i], report$prefix)
  }
  parts <- vector("list", nrow(files))
  failed <- NULL
  if (nrow(files) > 5L) {
    bar <- cli::cli_progress_bar("Reading NEMweb files", total = nrow(files))
  }
  for (i in seq_len(nrow(files))) {
    if (nrow(files) > 5L) cli::cli_progress_update(id = bar)
    df <- tryCatch(
      tryCatch(read(i), aemo_damaged_file = function(e) {
        # A damaged copy on this computer: fetch it again.
        unlink(aemo_saved_path(files$url[i]))
        read(i)
      }),
      aemo_damaged_file = function(e) e, aemo_download_error = function(e) e)
    if (inherits(df, "error")) {
      failed <- c(failed, list(df))
      names(failed)[length(failed)] <- files$url[i]
    } else if (!is.null(df)) {
      time <- df[[report$times]]
      if (anyNA(time) || anyNA(df[[report$id]])) {
        aemo_changed("{.file {basename(files$url[i])}} has rows without a time or a code.")
      }
      parts[[i]] <- df[time > files$from[i] & time <= files$to[i], , drop = FALSE]
    }
  }
  if (length(failed) == nrow(files)) stop(failed[[1L]])

  df <- do.call(rbind, parts)
  if (is.null(df) || (nrow(df) == 0L && is.null(look_for))) {
    aemo_nothing(report, start, end, now)
  }
  names(df)[names(df) == report$times] <- "settlementdate"
  by <- c("settlementdate", report$id)
  if (!is.null(ids)) {
    aemo_check_known(ids, df[[report$id]], report)
    df <- df[df[[report$id]] %in% ids, , drop = FALSE]
  }
  df <- aemo_newest_row(df, c(by, if (!is.null(run)) "intervention"))
  if (!is.null(run)) df <- aemo_choose_run(df, run, by)
  df$lastchanged <- NULL
  df <- aemo_sort(df, c(by, if (!is.null(run)) "intervention"))

  if (length(failed) > 0L) {
    cli::cli_warn(c(
      "{length(failed)} of {nrow(files)} NEMweb files could not be read, so the table is not complete.",
      "i" = "The first is {.url {names(failed)[1L]}}.",
      "i" = "Run the same call to try again. Files already downloaded are kept."
    ), class = "aemo_incomplete", call = NULL)
  } else if (length(plan$gaps) > 0L) {
    a <- do.call(c, lapply(plan$gaps, `[`, 1L))
    b <- do.call(c, lapply(plan$gaps, `[`, 2L))
    cli::cli_warn(c(
      "NEMweb does not hold all of that period, so the table is not complete.",
      "i" = "It has no {report$what} for {if (length(a) > 1L) 'parts of '}{aemo_say_time(min(a))} to {aemo_say_time(max(b))}.",
      "i" = if (isTRUE(report$market_day) && max(b) == end) "It publishes them the morning after."
    ), class = "aemo_incomplete", call = NULL)
  } else {
    aemo_warn_gaps(df, report, ids, start, min(end, now))
  }
  attr(df, "files") <- files$url
  df
}

# Stop when there is nothing to return, and say why.
aemo_nothing <- function(report, start, end, now) {
  first <- as.Date(report$first)
  why <- if (start >= now) {
    "That period has not happened yet. In market time it is {aemo_say_time(now)}."
  } else if (end <= aemo_midnight(first)) {
    c("NEMweb has {report$what} from {format(first, '%Y-%m-%d')}.",
      if (first == as.Date("2015-01-01")) {
        "Before that, AEMO's archive has a single file of about 2 GB for each month, which this package does not read: {.url {aemo_url(paste0(AEMO_MMSDM, '/'))}}."
      })
  } else if (isTRUE(report$market_day)) {
    "AEMO publishes {report$what} for a market day, which ends at 04:00, the morning after."
  } else {
    "The newest files may not be out yet. If the period is older, AEMO may have moved them: look in {.url {aemo_url('/Reports/Current/')}}."
  }
  names(why) <- rep("i", length(why))
  cli::cli_abort(c(
    "NEMweb has no {report$what} for {aemo_say_time(start)} to {aemo_say_time(end)}.", why
  ), class = "aemo_no_data", call = NULL)
}

# Stop at a code that is nowhere in the period, or warn if others are there.
aemo_check_known <- function(ids, seen, report) {
  seen <- unique(seen)
  lost <- setdiff(ids, seen)
  if (length(lost) == 0L) return(invisible())
  hint <- if (report$id == "duid") {
    "{.fn aemo_units} lists the units registered on a date."
  } else {
    "The codes there are {.val {sort(seen, method = 'radix')}}."
  }
  message <- c(
    "NEMweb has no {report$what} for {.val {lost}} in that period.", "i" = hint,
    "i" = if (identical(report$monthly, "DISPATCHLOAD")) {
      "Non-scheduled units have output and no targets: use {.code measure = \"scada_mw\"}."
    }
  )
  if (length(lost) == length(ids)) {
    cli::cli_abort(message, class = "aemo_unknown_code", call = NULL)
  }
  cli::cli_warn(message, class = "aemo_unknown_code", call = NULL)
}

# Warn about intervals that should be there and are not.
aemo_warn_gaps <- function(df, report, ids, start, end) {
  step <- report$minutes * 60
  # The two newest intervals may not be out yet.
  last <- min(as.numeric(end), as.numeric(aemo_now()) - 2 * step)
  first <- (floor(as.numeric(start) / step) + 1) * step
  if (first > last) return(invisible())
  want <- seq(first, last, by = step)
  ids <- intersect(ids, df[[report$id]])
  if (length(ids) == 0L) ids <- NULL
  missing <- function(time) setdiff(want, as.numeric(time))
  lost <- if (is.null(ids)) {
    list(missing(unique(df$settlementdate)))
  } else {
    lapply(ids, function(id) missing(df$settlementdate[df[[report$id]] == id]))
  }
  n <- lengths(lost)
  if (all(n == 0L)) return(invisible())
  worst <- which.max(n)
  at <- aemo_say_time(as.POSIXct(min(lost[[worst]]), origin = "1970-01-01", tz = AEMO_TIMEZONE))
  cli::cli_warn(c(
    "AEMO's files have no row for some of that period, so the table is not complete.",
    "i" = "{if (!is.null(ids)) paste0(ids[worst], ': ')}{n[worst]} of {length(want)} intervals are missing. The first ends at {at}.",
    "i" = if (sum(n > 0L) > 1L) "So are some for {.val {ids[n > 0L][-match(worst, which(n > 0L))]}}."
  ), class = "aemo_incomplete", call = NULL)
}
