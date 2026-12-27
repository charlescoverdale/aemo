#' Rooftop solar output
#'
#' AEMO's half-hourly estimates of rooftop solar generation in each NEM
#' region, or its forecasts.
#'
#' @section Actuals:
#' Rooftop solar is not metered centrally, so AEMO estimates it, up to three
#' ways for the same half-hour. One row is returned for each half-hour and
#' region, from the best estimate there is: `DAILY` (made the next day), then
#' `MEASUREMENT` (from sample systems), then `SATELLITE`. The `type` column
#' says which. Set `estimates = "all"` for every row.
#'
#' @section Forecasts:
#' With `type = "forecast"`, `start` and `end` pick when a forecast was
#' **made**. AEMO makes one every half-hour, reaching about eight days ahead,
#' so an hour of forecasts already holds many rows.
#'
#' @inheritParams aemo_price
#' @param type `"actual"` (default) or `"forecast"`.
#' @param estimates For actuals: `"best"` (default) or `"all"`.
#'
#' @return An `aemo_tbl` data frame.
#'   \describe{
#'     \item{settlementdate}{End of the half-hour, in market time.}
#'     \item{regionid}{Region.}
#'     \item{power}{Actuals: estimated output in MW.}
#'     \item{type, qi}{Actuals: how it was estimated, and AEMO's quality
#'       score from 0 to 1.}
#'     \item{version_datetime}{Forecasts: when it was made.}
#'     \item{powermean, powerpoe50}{Forecasts: mean and median, in MW.}
#'     \item{powerpoelow, powerpoehigh}{Forecasts: the levels with a 90% and
#'       a 10% chance of being exceeded, in MW.}
#'   }
#'
#' @source AEMO, `ROOFTOP_PV_ACTUAL` and `ROOFTOP_PV_FORECAST` tables, from
#'   <https://nemweb.com.au>.
#'
#' @family demand
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   now <- Sys.time()
#'   aemo_rooftop_pv("NSW1", now - 6 * 3600, now)
#' })
#' options(op)
#' }
aemo_rooftop_pv <- function(region, start, end,
                            type = c("actual", "forecast"),
                            estimates = c("best", "all")) {
  region <- aemo_validate_region(region)
  type <- match.arg(type)
  estimates <- match.arg(estimates)
  when <- aemo_validate_period(start, end)

  df <- aemo_fetch(paste0("rooftop_", type), when$start, when$end)
  df <- aemo_keep(df, "regionid", region)
  df$settlementdate <- df$interval_datetime
  if (type == "actual") {
    df <- aemo_dedupe(df, c("settlementdate", "regionid", "type"))
    if (estimates == "best") df <- aemo_best_rooftop(df)
    df <- aemo_columns(df, c("settlementdate", "regionid", "power", "type", "qi"))
    df <- aemo_arrange(df, c("settlementdate", "regionid"))
  } else {
    df <- aemo_dedupe(df, c("version_datetime", "settlementdate", "regionid"))
    df <- aemo_columns(df, c("version_datetime", "settlementdate", "regionid",
                             "powermean", "powerpoe50", "powerpoelow",
                             "powerpoehigh"))
    df <- aemo_arrange(df, c("version_datetime", "settlementdate", "regionid"))
  }
  new_aemo_tbl(df, title = paste0("Rooftop solar ", type, "s, ",
                                  paste(region, collapse = ", ")))
}

#' @noRd
aemo_best_rooftop <- function(df) {
  files <- attr(df, "aemo_files")
  df <- df[!is.na(df$power), , drop = FALSE]
  rank <- match(df$type, c("DAILY", "MEASUREMENT", "SATELLITE"), nomatch = 4L)
  df <- df[order(rank), , drop = FALSE]
  df <- df[!duplicated(paste(as.numeric(df$settlementdate), df$regionid)), ,
           drop = FALSE]
  attr(df, "aemo_files") <- files
  df
}
