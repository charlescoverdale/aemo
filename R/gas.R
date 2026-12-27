# Gas markets

#' Gas prices
#'
#' Daily prices in the Short Term Trading Market (Adelaide, Brisbane and
#' Sydney) or prices for each schedule in Victoria's Declared Wholesale Gas
#' Market.
#'
#' NEMweb keeps only recent gas prices: about five weeks for the Short Term
#' Trading Market and 13 months for Victoria. Older prices are in spreadsheets
#' on AEMO's website. If only part of the period is there, you get that part
#' with a warning.
#'
#' @param market `"sttm"` for the Short Term Trading Market or `"dwgm"` for
#'   Victoria.
#' @param hub For `"sttm"`: `"adelaide"`, `"brisbane"` or `"sydney"`, or
#'   AEMO's codes `"ADL"`, `"BRI"` and `"SYD"`. The default is all three.
#' @param start,end Gas days, from `start` up to but not including `end`, so
#'   one day is `start = "2026-12-20", end = "2026-12-21"`. A gas day begins at
#'   6 am.
#'
#' @return An `aemo_tbl` data frame. Prices are in AUD per GJ.
#'
#'   For `"sttm"`, one row per gas day and hub:
#'   \describe{
#'     \item{gas_date, hub, hub_name}{Gas day and hub.}
#'     \item{ex_ante_market_price}{Price set the day before.}
#'     \item{ex_post_imbalance_price}{Price set the day after, once flows are
#'       known. Missing for the last two days.}
#'     \item{imbalance_qty}{How far flows were from the schedule, in GJ:
#'       above zero if the market was short of gas, below if it was long.}
#'     \item{administered_price_period}{`"Y"` if the day was in an administered
#'       price period, when a price cap applies.}
#'   }
#'
#'   For `"dwgm"`, one row per gas day and schedule:
#'   \describe{
#'     \item{gas_date, schedule_interval}{Gas day and schedule: 1 starts at
#'       6 am, 2 at 10 am, 3 at 2 pm, 4 at 6 pm and 5 at 10 pm.}
#'     \item{price_value}{Price for the schedule, without GST.}
#'     \item{administered_price}{Administered price, if there was one.}
#'     \item{sched_inj_gj, sched_wdl_gj}{Gas scheduled in and out, in GJ.}
#'     \item{actual_inj_gj, actual_wdl_gj}{Actual flows for the whole day,
#'       repeated on each row, in GJ. Missing for the latest days.}
#'   }
#'
#' @source AEMO, reports INT651 and INT657 (Short Term Trading Market) and
#'   INT310 (Victoria), from <https://nemweb.com.au>. Column meanings are from
#'   AEMO's *STTM Reports Specifications*, version 18 (2019).
#'
#' @family gas
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   today <- Sys.Date()
#'   aemo_gas("sttm", hub = "sydney", start = today - 7, end = today)
#' })
#' options(op)
#' }
aemo_gas <- function(market = c("sttm", "dwgm"), hub = NULL, start, end) {
  market <- match.arg(market)
  period <- aemo_validate_period(start, end)
  first <- as.Date(period$start, tz = AEMO_TIMEZONE)
  days <- seq(first, as.Date(period$end - 1, tz = AEMO_TIMEZONE), by = "day")
  if (market == "dwgm" && !is.null(hub)) {
    cli::cli_abort("{.arg hub} is only for {.code market = \"sttm\"}: Victoria has one price.",
                   class = "aemo_bad_argument", call = NULL)
  }
  df <- if (market == "sttm") {
    aemo_gas_sttm(days, aemo_validate_hub(hub))
  } else {
    aemo_gas_dwgm(days)
  }
  files <- attr(df, "aemo_files")
  # A price for tomorrow is out by noon; there is none for later days.
  due <- days[days <= aemo_today()]
  lost <- due[!due %in% df$gas_date]
  if (nrow(df) == 0L) {
    cli::cli_abort(c(
      "NEMweb has no gas prices from {format(days[1L])} to {format(days[length(days)])}.",
      "i" = if (length(due) > 0L) "It keeps about {if (market == 'sttm') 'five weeks' else '13 months'}. AEMO's website has older prices in spreadsheets."
    ), class = "aemo_no_data", call = NULL)
  }
  if (length(lost) > 0L) {
    cli::cli_warn(c(
      "NEMweb has no gas prices for {length(lost)} of {length(days)} days.",
      "i" = "The first is {format(lost[1L])}."
    ), class = "aemo_partial_period", call = NULL)
  }
  attr(df, "aemo_files") <- files
  new_aemo_tbl(df, title = if (market == "sttm") {
    "Gas prices: Short Term Trading Market"
  } else {
    "Gas prices: Victoria's Declared Wholesale Gas Market"
  })
}

#' @noRd
aemo_validate_hub <- function(hub) {
  codes <- c(ADELAIDE = "ADL", BRISBANE = "BRI", SYDNEY = "SYD")
  if (is.null(hub)) return(unname(codes))
  hub <- aemo_validate_ids(hub, "hub")
  named <- hub %in% names(codes)
  hub[named] <- codes[hub[named]]
  bad <- setdiff(hub, codes)
  if (length(bad) > 0L) {
    cli::cli_abort(c(
      "Unknown hub: {.val {bad}}.",
      "i" = "The hubs are {.val {tolower(names(codes))}}."
    ), class = "aemo_bad_argument", call = NULL)
  }
  hub
}

#' Prices at the three hubs.
#'
#' Each report covers seven gas days. NEMweb has today's, and a zip for each
#' day of the month (`Day01.zip` to `Day31.zip`) with that day's, written over
#' a month later. So a period is pieced together from a zip for every few days.
#' @noRd
aemo_gas_sttm <- function(days, hub) {
  folder <- "/Reports/Current/STTM/"
  today <- aemo_today()
  before <- list(aemo_read_gas_csv(folder, "int651_v1_ex_ante_market_price_rpt_1.csv"))
  after <- list(aemo_read_gas_csv(folder, "int657_v2_ex_post_market_data_rpt_1.csv"))
  files <- c(attr(before[[1L]], "aemo_files"), attr(after[[1L]], "aemo_files"))
  dates <- function(x) unique(do.call(c, lapply(x, `[[`, "gas_date")))
  tried <- as.Date(character(0))
  repeat {
    # The zip of the third day after a gas day has both its prices.
    lost <- days[days <= today - 2 & days > today - 38 &
                   !(days %in% dates(before) & days %in% dates(after))]
    at <- lost + 3
    at <- at[!at %in% tried & at <= today - 1]
    if (length(at) == 0L) break
    # A zip reaches back a week, so take the latest day it can cover.
    pick <- max(at[at <= min(at) + 4])
    tried <- c(tried, pick)
    url <- paste0(aemo_base_url(), folder, "Day", format(pick, "%d"), ".zip")
    got <- aemo_read_gas_zip(url, c("int651_v1_", "int657_v2_"))
    if (is.null(got)) next
    files <- c(files, url)
    before <- c(before, list(got[[1L]]))
    after <- c(after, list(got[[2L]]))
  }
  latest <- function(x) {
    x <- do.call(rbind, x)
    # A final price ("XPOST") replaces a provisional one ("PPOST").
    final <- x$schedule_type_code %||% rep("", nrow(x)) == "XPOST"
    x <- x[order(final, x$report_datetime), , drop = FALSE]
    x[!duplicated(x[c("gas_date", "hub_identifier")], fromLast = TRUE), , drop = FALSE]
  }
  before <- latest(before)
  after <- latest(after)
  key <- function(x) paste(x$gas_date, x$hub_identifier)
  row <- match(key(before), key(after))
  before$ex_post_imbalance_price <- after$ex_post_imbalance_price[row]
  before$imbalance_qty <- after$imbalance_qty[row]
  before$hub <- before$hub_identifier
  df <- before[before$gas_date %in% days & before$hub %in% hub, , drop = FALSE]
  df <- df[order(df$gas_date, df$hub), c(
    "gas_date", "hub", "hub_name", "ex_ante_market_price",
    "ex_post_imbalance_price", "imbalance_qty", "administered_price_period"),
    drop = FALSE]
  rownames(df) <- NULL
  attr(df, "aemo_files") <- files
  df
}

#' Prices in Victoria.
#' @noRd
aemo_gas_dwgm <- function(days) {
  df <- aemo_read_gas_csv("/Reports/Current/VicGas/",
                          "int310_v4_price_and_withdrawals_1.csv")
  files <- attr(df, "aemo_files")
  df <- df[df$gas_date %in% days, , drop = FALSE]
  df <- df[order(df$gas_date, df$schedule_interval), c(
    "gas_date", "schedule_interval", "price_value", "administered_price",
    "sched_inj_gj", "sched_wdl_gj", "actual_inj_gj", "actual_wdl_gj"),
    drop = FALSE]
  rownames(df) <- NULL
  attr(df, "aemo_files") <- files
  df
}

#' Read a gas report. Its address does not change from day to day, so it is
#' never taken from the cache.
#' @noRd
aemo_read_gas_csv <- function(folder, name) {
  url <- paste0(aemo_base_url(), folder, name)
  df <- aemo_parse_gas(aemo_download_cached(url, cache = FALSE, quiet = TRUE))
  attr(df, "aemo_files") <- url
  df
}

#' @noRd
aemo_read_gas_zip <- function(url, starts) {
  zip <- tryCatch(aemo_download_cached(url, cache = FALSE, quiet = TRUE),
                  aemo_http_404 = function(e) NULL)
  if (is.null(zip)) return(NULL)
  inside <- utils::unzip(zip, list = TRUE)$Name
  tmp <- tempfile("aemo_gas_")
  dir.create(tmp)
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
  out <- lapply(starts, function(s) {
    # A report can be there more than once: the last one is the newest.
    hit <- sort(inside[startsWith(basename(inside), s)])
    if (length(hit) == 0L) return(NULL)
    hit <- hit[length(hit)]
    utils::unzip(zip, files = hit, exdir = tmp, junkpaths = TRUE)
    aemo_parse_gas(file.path(tmp, basename(hit)))
  })
  if (any(vapply(out, is.null, logical(1)))) return(NULL)
  out
}

#' Read a gas report's CSV. Dates are written "27 Dec 2026".
#' @noRd
aemo_parse_gas <- function(file) {
  df <- utils::read.csv(file, colClasses = "character", check.names = FALSE,
                        na.strings = "", strip.white = TRUE)
  names(df) <- aemo_clean_names(names(df))
  if (!"gas_date" %in% names(df)) {
    cli::cli_abort(c(
      "AEMO's gas report is not laid out as expected.",
      "i" = "Please report this at {.url https://github.com/charlescoverdale/aemo/issues}."
    ), class = "aemo_missing_table", call = NULL)
  }
  text <- c("hub_identifier", "hub_name", "administered_price_period",
            "schedule_type_code", "imbalance_type", "cap_applied")
  for (nm in setdiff(names(df), text)) {
    df[[nm]] <- if (grepl("date", nm)) {
      aemo_parse_gas_time(df[[nm]])
    } else {
      as.numeric(df[[nm]])
    }
  }
  df$gas_date <- as.Date(df$gas_date, tz = AEMO_TIMEZONE)
  df
}

#' Read "27 Dec 2026" or "27 Dec 2026 08:06:29" in any language setting.
#' @noRd
aemo_parse_gas_time <- function(x) {
  month <- match(tolower(substr(x, 4L, 6L)), tolower(month.abb))
  time <- ifelse(nchar(x) > 11L, substr(x, 13L, 20L), "00:00:00")
  as.POSIXct(sprintf("%s-%02d-%s %s", substr(x, 8L, 11L), month,
                     substr(x, 1L, 2L), time),
             format = "%Y-%m-%d %H:%M:%S", tz = AEMO_TIMEZONE)
}
