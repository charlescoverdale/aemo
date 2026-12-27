# Price functions

# Five-minute settlement began with the interval after midnight on
# 1 October 2021. The half-hour ending at that midnight is the last one
# settled on a 30-minute price.
#' @noRd
FIVE_MS_START <- as.POSIXct("2021-10-01 00:00:00", tz = "Australia/Brisbane")

#' @noRd
AEMO_FCAS_SERVICES <- c(
  "raise1sec", "raise6sec", "raise60sec", "raise5min", "raisereg",
  "lower1sec", "lower6sec", "lower60sec", "lower5min", "lowerreg"
)

#' Wholesale electricity prices
#'
#' Five-minute dispatch prices or 30-minute trading prices for the regions of
#' the National Electricity Market (NEM).
#'
#' @section Times:
#' Every time is market time: Australian Eastern Standard Time (UTC+10) all
#' year, with no daylight saving. A row is stamped with the **end** of its
#' interval, so `00:05` is the five minutes from 00:00 to 00:05.
#'
#' `start` and `end` pick the intervals that end after `start` and up to
#' `end`. One whole day is `start = "2026-11-15", end = "2026-11-16"`, which
#' gives 288 five-minute intervals for each region.
#'
#' @section Which price:
#' `rrp` is the regional reference price, the one the market settles on, after
#' any cap or administered price. `rop` is the price before those were
#' applied, and `apcflag` is above zero where one was.
#'
#' Prices come from AEMO's monthly archive when it has the month (from January
#' 2015 to about a month ago), because prices there include later revisions.
#' More recent ones come from NEMweb's daily files.
#'
#' @section 30-minute prices:
#' Until 30 September 2021 the market settled on 30-minute prices, each the
#' average of six five-minute ones. For that period `interval = "30min"`
#' returns AEMO's own `TRADINGPRICE` table. From 1 October 2021 the market
#' settles every five minutes, so 30-minute prices are worked out here as the
#' plain average of the six five-minute prices. Half-hours with a missing
#' five-minute price are left out, with a warning.
#'
#' @param region One or more of `"NSW1"`, `"QLD1"`, `"SA1"`, `"TAS1"` and
#'   `"VIC1"`. `NULL` gives all five.
#' @param start,end The period, as dates, date-times or text such as
#'   `"2026-11-15 14:30"`. See **Times**.
#' @param interval `"5min"` (default) or `"30min"`.
#' @param market `"energy"` (default), or `"fcas"` for frequency control
#'   ancillary services.
#' @param intervention Logical. When AEMO intervenes in the market it runs
#'   dispatch twice: a pricing run, which sets the price, and a physical run,
#'   which sets what units are told to do. `FALSE` (default) returns the
#'   pricing run. `TRUE` returns both, told apart by the `intervention` column
#'   (0 for pricing, 1 for physical). It applies to five-minute prices only.
#'
#' @return An `aemo_tbl` data frame sorted by time and region.
#'   \describe{
#'     \item{settlementdate}{End of the interval, in market time.}
#'     \item{regionid}{Region.}
#'     \item{rrp}{Energy price, AUD per MWh.}
#'     \item{rop}{Price before any cap or override, AUD per MWh.}
#'     \item{raise6secrrp, ...}{With `market = "fcas"`, the price of each
#'       service in AUD per MW per hour. The one-second services started on
#'       9 October 2023 and are `NA` before then.}
#'   }
#'   Five-minute results also have `intervention`, `apcflag`,
#'   `marketsuspendedflag` and `price_status`, as published.
#'
#' @source AEMO, `DISPATCHPRICE` and `TRADINGPRICE` tables, from
#'   <https://nemweb.com.au>.
#'
#' @family price
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   now <- Sys.time()
#'   p <- aemo_price("NSW1", now - 3600, now)
#'   p[, c("settlementdate", "regionid", "rrp")]
#' })
#' options(op)
#' }
aemo_price <- function(region, start, end,
                       interval = c("5min", "30min"),
                       market = c("energy", "fcas"),
                       intervention = FALSE) {
  region <- aemo_validate_region(region)
  interval <- match.arg(interval)
  market <- match.arg(market)
  aemo_validate_flag(intervention, "intervention")
  when <- aemo_validate_period(start, end)

  if (interval == "30min" && intervention) {
    cli::cli_abort(c(
      "30-minute prices come from the pricing run only.",
      "i" = "Use {.code interval = \"5min\"} with {.code intervention = TRUE}."
    ), class = "aemo_bad_argument")
  }
  values <- if (market == "energy") {
    c("rrp", "rop")
  } else {
    paste0(AEMO_FCAS_SERVICES, "rrp")
  }

  if (interval == "5min") {
    df <- aemo_dispatch_price(region, when$start, when$end, intervention)
    flags <- if (market == "energy") {
      c("intervention", "apcflag", "marketsuspendedflag", "price_status")
    } else {
      "intervention"
    }
    df <- aemo_columns(df, c("settlementdate", "regionid", values, flags))
  } else {
    df <- aemo_price_30min(region, when$start, when$end, values)
  }

  new_aemo_tbl(df, title = sprintf(
    "%s %s prices, %s", interval,
    if (market == "energy") "energy" else "FCAS", paste(region, collapse = ", ")
  ))
}

#' @noRd
aemo_dispatch_price <- function(region, start, end, intervention = FALSE) {
  df <- aemo_fetch("price", start, end)
  df <- aemo_keep_run(aemo_keep(df, "regionid", region), intervention)
  df <- aemo_dedupe(df, c("settlementdate", "regionid", "intervention"))
  aemo_arrange(df, c("settlementdate", "regionid", "intervention"))
}

#' Pick columns in a fixed order, adding any AEMO did not yet publish.
#' @noRd
aemo_columns <- function(df, cols) {
  files <- attr(df, "aemo_files")
  for (nm in setdiff(cols, names(df))) {
    df[[nm]] <- rep(if (nm %in% AEMO_TEXT_COLS) NA_character_ else NA_real_,
                    nrow(df))
  }
  df <- df[, cols, drop = FALSE]
  rownames(df) <- NULL
  attr(df, "aemo_files") <- files
  df
}

#' 30-minute prices on either side of five-minute settlement.
#' @noRd
aemo_price_30min <- function(region, start, end, values) {
  # Half-hours that end in (start, end] need every five minutes in them.
  from <- aemo_floor_30(start)
  to <- aemo_floor_30(end)
  if (from >= to) {
    cli::cli_abort(c(
      "No half-hour ends in that period.",
      "i" = "Half-hours end on the hour and at half past."
    ), class = "aemo_bad_argument", call = NULL)
  }
  cols <- c("settlementdate", "regionid", values)
  parts <- list()
  files <- character(0)
  if (from < FIVE_MS_START) {
    old <- aemo_fetch("trading_price", from, min(to, FIVE_MS_START))
    files <- attr(old, "aemo_files")
    old <- aemo_dedupe(aemo_keep(old, "regionid", region),
                       c("settlementdate", "regionid"))
    parts$old <- aemo_columns(old, cols)
  }
  if (to > FIVE_MS_START) {
    new <- aemo_dispatch_price(region, max(from, FIVE_MS_START), to)
    files <- c(files, attr(new, "aemo_files"))
    parts$new <- aemo_mean_30min(new, values)
  }
  out <- aemo_stack_typed(unname(parts))
  attr(out, "aemo_files") <- files
  aemo_arrange(out, c("settlementdate", "regionid"))
}

#' @noRd
aemo_floor_30 <- function(x) {
  as.POSIXct((as.numeric(x) %/% 1800) * 1800, origin = "1970-01-01",
             tz = AEMO_TIMEZONE)
}

#' Average five-minute rows into the half-hour they end in.
#'
#' The half-hour ending at 14:30 holds the intervals ending 14:05, 14:10,
#' 14:15, 14:20, 14:25 and 14:30.
#' @noRd
aemo_mean_30min <- function(df, values) {
  values <- intersect(values, names(df))
  df <- df[order(df$settlementdate, df$regionid), , drop = FALSE]
  half <- (ceiling(as.numeric(df$settlementdate) / 1800)) * 1800
  key <- paste(half, df$regionid)
  first <- !duplicated(key)
  group <- match(key, key[first])
  n <- tabulate(group, sum(first))
  sums <- rowsum(as.matrix(df[, values, drop = FALSE]), group, reorder = FALSE)
  out <- data.frame(
    settlementdate = as.POSIXct(half[first], origin = "1970-01-01",
                                tz = AEMO_TIMEZONE),
    regionid = df$regionid[first], stringsAsFactors = FALSE)
  out <- cbind(out, as.data.frame(sums / n))
  out <- out[n == 6L, , drop = FALSE]
  rownames(out) <- NULL
  out
}

#' Frequency control ancillary services (FCAS) prices
#'
#' Prices for the services that keep the power system at 50 hertz: raise and
#' lower, each at 1 second, 6 seconds, 60 seconds and 5 minutes, plus
#' regulation. It is a shortcut for `aemo_price(market = "fcas")`.
#'
#' The one-second (very fast) services started on 9 October 2023, so their
#' prices are `NA` before then.
#'
#' @inheritParams aemo_price
#' @param service Optional. One or more of `"RAISE1SEC"`, `"RAISE6SEC"`,
#'   `"RAISE60SEC"`, `"RAISE5MIN"`, `"RAISEREG"`, `"LOWER1SEC"`,
#'   `"LOWER6SEC"`, `"LOWER60SEC"`, `"LOWER5MIN"` and `"LOWERREG"`. The
#'   default is all ten.
#'
#' @return An `aemo_tbl` data frame with `settlementdate`, `regionid`, one
#'   column per service (for example `raise6secrrp`, in AUD per MW per hour)
#'   and `intervention`.
#'
#' @seealso [aemo_fcas_enablement()] for the amounts each unit provided.
#' @source AEMO, `DISPATCHPRICE` table, from <https://nemweb.com.au>.
#' @family price
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   now <- Sys.time()
#'   aemo_fcas("NSW1", now - 3600, now, service = "RAISEREG")
#' })
#' options(op)
#' }
aemo_fcas <- function(region, start, end, service = NULL,
                      intervention = FALSE) {
  service <- aemo_validate_service(service)
  df <- aemo_price(region = region, start = start, end = end,
                   interval = "5min", market = "fcas",
                   intervention = intervention)
  drop <- setdiff(AEMO_FCAS_SERVICES, service)
  for (nm in paste0(drop, "rrp")) df[[nm]] <- NULL
  df
}

#' @noRd
aemo_validate_service <- function(service) {
  if (is.null(service)) return(AEMO_FCAS_SERVICES)
  service <- tolower(aemo_validate_ids(service, "service"))
  bad <- setdiff(service, AEMO_FCAS_SERVICES)
  if (length(bad) > 0L) {
    cli::cli_abort(c(
      "Unknown FCAS service{?s}: {.val {toupper(bad)}}.",
      "i" = "Valid services: {.val {toupper(AEMO_FCAS_SERVICES)}}."
    ), class = "aemo_bad_argument", call = NULL)
  }
  service
}
