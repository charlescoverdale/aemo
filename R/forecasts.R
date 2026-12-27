#' Price and demand forecasts
#'
#' AEMO's forecasts of price or demand in each region, from the runs you
#' choose.
#'
#' @section Runs and times:
#' AEMO issues a new forecast every half-hour (`"predispatch"`) or every five
#' minutes (`"p5min"`). Each row has two times:
#' \describe{
#'   \item{`run_datetime`}{The run the forecast comes from. Runs are labelled
#'     by the end of their first interval, so they come out before the time
#'     in the label: the half-hourly run labelled 09:00 is published at about
#'     08:31.}
#'   \item{`interval_datetime`}{The end of the interval that is forecast.}
#' }
#' `start` and `end` select runs by `run_datetime`. The intervals forecast
#' reach well past `end`. To compare forecasts with what happened, join
#' `interval_datetime` to `settlementdate` from [aemo_price()] or
#' [aemo_demand()].
#'
#' @section Horizons:
#' \describe{
#'   \item{`"predispatch"`}{Half-hour intervals to the end of the last market
#'     day for which offers have closed. That is 32 to 79 intervals (16 to
#'     39.5 hours), depending on the time of day.}
#'   \item{`"p5min"`}{Twelve five-minute intervals, the next hour.}
#' }
#' For days and years ahead see [aemo_pasa()].
#'
#' A month of half-hourly price forecasts is one file of about 5 MB; a month
#' of demand forecasts or of five-minute forecasts is about 50 MB.
#'
#' @inheritParams aemo_price
#' @param start,end Which runs: those with `start < run_datetime <= end`, in
#'   market time. Leave both out for the newest run.
#' @param horizon `"predispatch"` (default) or `"p5min"`. See **Horizons**.
#' @param run_datetime One run, by its label, such as `"2026-11-15 15:00"`.
#'   `start` and `end` are then not needed.
#' @param measure `"price"` (default) or `"demand"`.
#'
#' @return An `aemo_tbl` data frame sorted by run, interval and region, with
#'   `run_datetime`, `interval_datetime`, `regionid`, and:
#'   \describe{
#'     \item{`measure = "price"`}{`rrp`, the forecast price in AUD per MWh,
#'       and the FCAS prices such as `raiseregrrp` in AUD per MW per hour, as
#'       in [aemo_fcas()].}
#'     \item{`measure = "demand"`}{`demand_mw`, forecast total demand, and the
#'       columns that follow it in [aemo_demand()] with
#'       `measure = "total"`.}
#'   }
#'   When AEMO intervenes in the market, the figures are from the pricing run.
#'
#' @source AEMO, `PREDISPATCHPRICE`, `PREDISPATCHREGIONSUM` and
#'   `P5MIN_REGIONSOLUTION` tables, from <https://nemweb.com.au>.
#'
#' @family forecasts
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   # The newest run
#'   p <- aemo_predispatch("NSW1")
#'   head(p[, c("run_datetime", "interval_datetime", "rrp")])
#' })
#' options(op)
#' }
aemo_predispatch <- function(region, start = NULL, end = NULL,
                             horizon = c("predispatch", "p5min"),
                             run_datetime = NULL,
                             measure = c("price", "demand")) {
  region <- aemo_validate_region(region)
  horizon <- match.arg(horizon)
  measure <- match.arg(measure)
  name <- if (horizon == "p5min") {
    "p5min"
  } else if (measure == "price") {
    "predispatch_price"
  } else {
    "predispatch_region"
  }
  when <- aemo_run_window(name, start, end, run_datetime)

  df <- aemo_fetch(name, when$start, when$end)
  df <- aemo_keep_run(aemo_keep(df, "regionid", region), FALSE)
  if (horizon == "predispatch") df$interval_datetime <- df$datetime
  df <- aemo_dedupe(df, c("run_datetime", "interval_datetime", "regionid"))
  if (!is.null(run_datetime)) {
    df <- df[df$run_datetime == when$end, , drop = FALSE]
    if (nrow(df) == 0L) {
      every <- if (horizon == "p5min") "five minutes" else "half-hour"
      cli::cli_abort(c(
        "AEMO's files hold no run labelled {aemo_say_time(when$end)}.",
        "i" = "There is a run every {every}."
      ), class = "aemo_no_data", call = NULL)
    }
  }

  ids <- c("run_datetime", "interval_datetime", "regionid")
  if (measure == "price") {
    df <- aemo_columns(df, c(ids, "rrp", paste0(AEMO_FCAS_SERVICES, "rrp")))
  } else {
    df$demand_mw <- df$totaldemand
    df <- aemo_columns(df, c(ids, "demand_mw", AEMO_REGIONSUM_COLS))
  }
  what <- if (horizon == "p5min") "five-minute" else "half-hourly"
  new_aemo_tbl(aemo_arrange(df, ids),
               title = paste0(if (measure == "price") "Price" else "Demand",
                              " forecasts, ", what, ", ",
                              paste(region, collapse = ", ")))
}

#' Outlook for supply and reserves (PASA)
#'
#' AEMO's Projected Assessment of System Adequacy: whether each region will
#' have enough supply over the next week or the next two years.
#'
#' @section Horizons:
#' \describe{
#'   \item{`"short"`}{Half-hour intervals for the days after predispatch ends,
#'     about a week. A new run every hour. Up to 30 July 2025 each run has
#'     three sets of results; this function returns the one for lack of
#'     reserve (`LOR`), the only one AEMO still publishes.}
#'   \item{`"medium"`}{One row a day for about two years: the half-hour of
#'     highest demand. AEMO runs it about once a week. The figures sum up
#'     many simulations, with demand at the level that is exceeded one year
#'     in ten.}
#' }
#'
#' @inheritParams aemo_predispatch
#' @param horizon `"short"` (default) or `"medium"`. See **Horizons**.
#' @param region One or more NEM region codes. `NULL` (default) for all five.
#'
#' @return An `aemo_tbl` data frame sorted by run, interval and region. All
#'   figures are in MW unless it says otherwise.
#'
#'   For `"short"`: `run_datetime`; `interval_datetime`, the end of the
#'   half-hour; `regionid`; `demand10`, `demand50` and `demand90`, the demand
#'   with a 10, 50 and 90 per cent chance of being exceeded;
#'   `aggregatecapacityavailable`; `aggregatepasaavailability`;
#'   `surplusreserve`, the region's surplus reserve; `maxsparecapacity`, the
#'   spare capacity that AEMO compares with the levels for lack of reserve;
#'   `lorcondition`, the forecast lack of reserve condition (0 for none, then
#'   1 to 3); `calculatedlor1level` and `calculatedlor2level`, the reserve
#'   levels used for conditions 1 and 2; `uigf`, `ss_solar_uigf` and
#'   `ss_wind_uigf`, the forecast of what semi-scheduled wind and solar could
#'   produce.
#'
#'   For `"medium"`: `run_datetime`; `day`; `regionid`; `periodid`, the
#'   half-hour of the day reported; `demand`; `aggregateinstalledcapacity`;
#'   `numberofiterations`, the number of simulations;
#'   `use_numberofiterations`, how many of them have demand that is not met,
#'   and `use_average` and `use_max`, the average and largest amount;
#'   `totalavailablegen10`, `totalavailablegen50` and `totalavailablegen90`,
#'   the 10th, 50th and 90th percentiles of the capacity available.
#'
#' @source AEMO, `STPASA_REGIONSOLUTION` and `MTPASA_REGIONRESULT` tables,
#'   from <https://nemweb.com.au>.
#'
#' @family forecasts
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   # The newest run
#'   p <- aemo_pasa("short", "NSW1")
#'   head(p[, c("interval_datetime", "demand50", "surplusreserve")])
#' })
#' options(op)
#' }
aemo_pasa <- function(horizon = c("short", "medium"), region = NULL,
                      start = NULL, end = NULL) {
  horizon <- match.arg(horizon)
  region <- aemo_validate_region(region)
  name <- paste0("pasa_", horizon)
  when <- aemo_run_window(name, start, end)

  df <- aemo_fetch(name, when$start, when$end)
  df <- aemo_keep(df, "regionid", region)
  if (horizon == "short") {
    df <- aemo_keep(df, "runtype", "LOR")
    ids <- c("run_datetime", "interval_datetime", "regionid")
    cols <- c("demand10", "demand50", "demand90",
              "aggregatecapacityavailable", "aggregatepasaavailability",
              "surplusreserve", "maxsparecapacity", "lorcondition", "calculatedlor1level",
              "calculatedlor2level", "uigf", "ss_solar_uigf", "ss_wind_uigf")
  } else {
    ids <- c("run_datetime", "day", "regionid")
    df$day <- as.Date(df$day, tz = AEMO_TIMEZONE)
    cols <- c("periodid", "demand", "aggregateinstalledcapacity",
              "numberofiterations", "use_numberofiterations", "use_average",
              "use_max", "totalavailablegen10", "totalavailablegen50",
              "totalavailablegen90")
  }
  df <- aemo_dedupe(df, ids)
  new_aemo_tbl(aemo_arrange(aemo_columns(df, c(ids, cols)), ids),
               title = paste0(if (horizon == "short") "Short" else "Medium",
                              "-term outlook (PASA)"))
}
