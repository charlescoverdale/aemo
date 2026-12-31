# The first interval settled on its own five-minute price ends at 00:05 on this
# day. The half-hour that ends at midnight is the last one settled whole.
FIVE_MINUTE_START <- as.POSIXct("2021-10-01", tz = "Australia/Brisbane")

# When the one-second services began: 13:00 on 9 October 2023.
ONE_SECOND_START <- as.POSIXct("2023-10-09 13:00", tz = "Australia/Brisbane")

AEMO_FCAS <- c("raise1secrrp", "raise6secrrp", "raise60secrrp", "raise5minrrp", "raiseregrrp",
               "lower1secrrp", "lower6secrrp", "lower60secrrp", "lower5minrrp", "lowerregrrp")

#' Wholesale electricity prices
#'
#' Prices in the regions of the National Electricity Market (NEM), every five
#' minutes or every half-hour, for energy or for frequency control services.
#'
#' @section Times:
#' Every time is market time: Australian Eastern Standard Time (UTC+10) all
#' year, with no daylight saving. A row has the time its interval **ends**, so
#' `00:05` is the five minutes from 00:00 to 00:05.
#'
#' `start` and `end` pick the intervals that end after `start` and up to `end`.
#' One whole day is `start = "2026-11-15", end = "2026-11-16"`, which gives 288
#' five-minute intervals for each region. A date-time object such as
#' [Sys.time()] is converted to market time.
#'
#' @section Where the prices come from:
#' `rrp` is the regional reference price, the one the market settles on, after
#' any cap or administered price. `rop` is the price before those were applied,
#' and `apcflag` is above zero where one was.
#'
#' A suspension of the market is different. AEMO then replaces the price as well, but
#' often leaves `apcflag` at 0: in June 2022 at two thirds of the prices that it replaced.
#' `marketsuspendedflag` was 2 while AEMO replaced prices, and 1 in the last day and a
#' half, when it did not. AEMO's archive has it from January 2018, and it is `NA` before.
#' To find every price that was changed, compare `rrp` with `rop`.
#'
#' Prices come from AEMO's monthly archive when it has the month, because those
#' include later revisions. It starts in January 2015, and a month usually appears
#' there by the middle of the next one. Newer prices come from NEMweb's daily and
#' five-minute files. The addresses read are in `attr(x, "aemo_source")`.
#'
#' If NEMweb lacks part of the period, a warning says which part. If it has none
#' of it, there is an error. One month of prices is a download of about 2 MB. A
#' request that needs more than 500 MB stops and says so: see
#' `options(aemo.max_download_mb = )` in [aemo-package].
#'
#' @section Half-hour prices:
#' Until 30 September 2021 the market settled on half-hour prices, each the
#' average of six five-minute ones. For that period `interval = "30min"` returns
#' AEMO's own `TRADINGPRICE` table. Since then the market has settled every five
#' minutes, so half-hour prices are worked out here, as the plain average of the
#' six five-minute prices. A half-hour that lacks one of them is left out, with a
#' warning.
#'
#' @section Interventions:
#' When AEMO intervenes in the market it runs dispatch twice: a pricing run, which
#' sets the price, and a physical run, which sets what units are told to do.
#'
#' @param region One or more of `"NSW1"`, `"QLD1"`, `"SA1"`, `"TAS1"` and
#'   `"VIC1"`. `NULL` (default) gives all five.
#' @param start,end The period, as dates, date-times or text such as
#'   `"2026-11-15 14:30"`. See **Times**.
#' @param interval `"5min"` (default) or `"30min"`.
#' @param market `"energy"` (default), or `"fcas"` for the frequency control
#'   ancillary services that keep the power system at 50 hertz.
#' @param intervention `FALSE` (default) returns the pricing run. `TRUE` returns
#'   both runs, told apart by the column `intervention` (0 for pricing, 1 for
#'   physical). It applies to five-minute prices only.
#'
#' @return A data frame sorted by time and region.
#'   \describe{
#'     \item{settlementdate}{End of the interval, in market time.}
#'     \item{regionid}{Region.}
#'     \item{rrp}{Energy price, AUD per MWh.}
#'     \item{rop}{Energy price before any cap or override, AUD per MWh.}
#'     \item{raise1secrrp, raise6secrrp, raise60secrrp, raise5minrrp,
#'       raiseregrrp, lower1secrrp, lower6secrrp, lower60secrrp, lower5minrrp,
#'       lowerregrrp}{With `market = "fcas"`, in place of `rrp` and `rop`: the
#'       price of each service, AUD per MW per hour. The one-second services
#'       began at 13:00 on 9 October 2023 and are `NA` before that. AEMO's
#'       monthly archive leaves them out until August 2024, so they are also `NA`
#'       from then to 31 July 2024, with a warning.}
#'   }
#'   Five-minute tables also have `intervention`. Those for energy have
#'   `apcflag`, `marketsuspendedflag` and `price_status` (`"FIRM"` or
#'   `"NOT FIRM"`) too, as AEMO publishes them.
#'
#' @source AEMO, tables `DISPATCHPRICE` and `TRADINGPRICE`, from
#'   <https://nemweb.com.au/Reports/Current/>.
#'
#' @export
#' @examplesIf interactive()
#' p <- aemo_price("NSW1", "2026-11-15", "2026-11-16")
#' head(p)
aemo_price <- function(region = NULL, start, end,
                       interval = c("5min", "30min"),
                       market = c("energy", "fcas"),
                       intervention = FALSE) {
  region <- aemo_check_region(region)
  interval <- aemo_check_choice(interval, c("5min", "30min"), "interval")
  market <- aemo_check_choice(market, c("energy", "fcas"), "market")
  aemo_check_flag(intervention, "intervention")
  when <- aemo_check_period(start, end)
  values <- if (market == "energy") c("rrp", "rop") else AEMO_FCAS

  if (interval == "5min") {
    df <- aemo_fetch("price", when$start, when$end, region, if (intervention) "both" else "pricing")
    files <- attr(df, "files")
    df <- df[c("settlementdate", "regionid", values, "intervention",
               if (market == "energy") c("apcflag", "marketsuspendedflag", "price_status"))]
  } else {
    if (intervention) {
      aemo_bad("{.code intervention = TRUE} needs {.code interval = \"5min\"}.")
    }
    df <- aemo_half_hours(region, when$start, when$end, values)
    files <- attr(df, "files")
  }

  if (market == "fcas" && anyNA(df$raise1secrrp[df$settlementdate > ONE_SECOND_START])) {
    cli::cli_warn(c(
      "The one-second prices are {.code NA} for part of that period.",
      "i" = "They began on 2023-10-09, and AEMO's monthly archive leaves them out until August 2024."
    ), class = "aemo_incomplete", call = NULL)
  }
  new_aemo_tbl(df, sprintf("NEM %s prices, %s, %s", if (market == "energy") "energy" else "FCAS",
                           interval, paste(region, collapse = ", ")), files)
}

# Half-hour prices, from either side of the start of five-minute settlement.
aemo_half_hours <- function(region, start, end, values) {
  # A half-hour that ends in the period needs all of its five minutes.
  start <- aemo_half_hour_before(start)
  end <- aemo_half_hour_before(end)
  if (start >= end) {
    aemo_bad(c(
      "No half-hour ends between {.arg start} and {.arg end}.",
      "i" = "Half-hours end on the hour and at half past."
    ))
  }
  columns <- c("settlementdate", "regionid", values)
  old <- new <- NULL
  files <- character(0)
  if (start < FIVE_MINUTE_START) {
    old <- aemo_fetch("half_hour_price", start, min(end, FIVE_MINUTE_START), region)
    files <- attr(old, "files")
    old <- old[columns]
  }
  if (end > FIVE_MINUTE_START) {
    new <- aemo_fetch("price", max(start, FIVE_MINUTE_START), end, region, "pricing")
    files <- c(files, attr(new, "files"))
    new <- aemo_mean_of_six(new, values)
  }
  df <- aemo_sort(rbind(old, new), c("settlementdate", "regionid"))
  attr(df, "files") <- files
  df
}

aemo_half_hour_before <- function(x) {
  as.POSIXct(as.numeric(x) %/% 1800 * 1800, origin = "1970-01-01", tz = AEMO_TIMEZONE)
}

# The half-hour ending 14:30 is the mean of the intervals ending 14:05, 14:10,
# 14:15, 14:20, 14:25 and 14:30.
aemo_mean_of_six <- function(df, values) {
  half <- as.POSIXct(ceiling(as.numeric(df$settlementdate) / 1800) * 1800,
                     origin = "1970-01-01", tz = AEMO_TIMEZONE)
  by <- data.frame(settlementdate = half, regionid = df$regionid, stringsAsFactors = FALSE)
  key <- aemo_key(by, names(by))
  first <- !duplicated(key)
  group <- match(key, key[first])
  n <- tabulate(group, sum(first))
  means <- rowsum(as.matrix(df[values]), group, reorder = FALSE) / n
  out <- cbind(by[first, , drop = FALSE], as.data.frame(means))
  out[n == 6L, , drop = FALSE]
}
