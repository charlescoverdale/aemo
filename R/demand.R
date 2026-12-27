#' Regional electricity demand
#'
#' Demand in each NEM region, on the definition you choose.
#'
#' @section Which measure:
#' AEMO defines several kinds of demand. All leave out rooftop solar, which
#' lowers the demand the grid sees; add [aemo_rooftop_pv()] to get closer to
#' what people used.
#' \describe{
#'   \item{`"total"` (default)}{`TOTALDEMAND` from each five-minute dispatch
#'     run: the demand to be met at the end of the interval by the region's
#'     scheduled and semi-scheduled generation and by imports, less scheduled
#'     loads. It is the demand that sets the price. It is a forecast for the
#'     next five minutes, not a meter reading.}
#'   \item{`"operational"`}{AEMO's operational demand: an average over each
#'     half-hour, as measured. It also counts large wind and solar farms that
#'     are not scheduled, and it leaves out scheduled loads and the charging
#'     of large batteries. AEMO's demand forecasts and records use it.}
#'   \item{`"operational_less_snsg"`}{Operational demand less significant
#'     non-scheduled generation. NEMweb keeps it for about 13 months.}
#' }
#' AEMO does not publish native demand on NEMweb, so it is not offered here.
#'
#' `"operational"` is available from August 2024, or for about 13 months if
#' that is longer.
#'
#' @inheritParams aemo_price
#' @param measure `"total"` (default), `"operational"` or
#'   `"operational_less_snsg"`. See **Which measure**.
#' @param intervention Logical, for `measure = "total"` only. `TRUE` returns
#'   both the pricing run and the physical run when AEMO intervenes. See
#'   [aemo_price()].
#'
#' @return An `aemo_tbl` data frame sorted by time and region.
#'   \describe{
#'     \item{settlementdate}{End of the interval, in market time: every five
#'       minutes for `"total"`, every half-hour for the others.}
#'     \item{regionid}{Region.}
#'     \item{demand_mw}{The measure asked for, in MW.}
#'   }
#'   For `"total"`, the main columns of AEMO's `DISPATCHREGIONSUM` table
#'   follow: `demand_and_nonschedgen`, `initialsupply`, `clearedsupply`,
#'   `availablegeneration`, `dispatchablegeneration`, `dispatchableload`,
#'   `netinterchange` (exports are positive),
#'   `totalintermittentgeneration`, `semischedule_clearedmw`, `uigf` (the
#'   forecast of what semi-scheduled wind and solar could produce),
#'   `ss_solar_uigf`, `ss_wind_uigf`, `ss_solar_clearedmw`,
#'   `ss_wind_clearedmw` and `intervention`. For the other two,
#'   `demand_adjustment` is AEMO's estimate of load shedding and reserves
#'   called on, and `wdr_estimate` its estimate of wholesale demand response.
#'   Neither is included in `demand_mw`.
#'
#' @source AEMO, `DISPATCHREGIONSUM` and `DEMANDOPERATIONALACTUAL` tables and
#'   operational demand reports, from <https://nemweb.com.au>. Definitions:
#'   AEMO (2024), *Demand Terms in EMMS Data Model*.
#'
#' @family demand
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   now <- Sys.time()
#'   d <- aemo_demand("VIC1", now - 3600, now)
#'   d[, c("settlementdate", "regionid", "demand_mw")]
#' })
#' options(op)
#' }
aemo_demand <- function(region, start, end,
                        measure = c("total", "operational",
                                    "operational_less_snsg"),
                        intervention = FALSE) {
  region <- aemo_validate_region(region)
  if (identical(measure, "native")) {
    cli::cli_abort(c(
      "{.code measure = \"native\"} has been removed.",
      "i" = "It returned total demand, not native demand. AEMO does not publish native demand on NEMweb."
    ), class = "aemo_removed")
  }
  measure <- match.arg(measure)
  aemo_validate_flag(intervention, "intervention")
  when <- aemo_validate_period(start, end)

  if (measure == "total") {
    df <- aemo_fetch("regionsum", when$start, when$end)
    df <- aemo_keep_run(aemo_keep(df, "regionid", region), intervention)
    df <- aemo_dedupe(df, c("settlementdate", "regionid", "intervention"))
    df$demand_mw <- df$totaldemand
    cols <- c("settlementdate", "regionid", "demand_mw", AEMO_REGIONSUM_COLS,
              "intervention")
  } else {
    if (intervention) {
      cli::cli_abort("{.arg intervention} applies to {.code measure = \"total\"} only.",
                     class = "aemo_bad_argument")
    }
    less <- measure == "operational_less_snsg"
    df <- aemo_fetch(if (less) "operational_demand_less_snsg" else "operational_demand",
                     when$start, when$end)
    df <- aemo_keep(df, "regionid", region)
    df$settlementdate <- df$interval_datetime
    df$demand_mw <- df[[if (less) "operational_demand_less_snsg" else "operational_demand"]]
    adj <- if (less) "demand_adjustment" else "operational_demand_adjustment"
    df$demand_adjustment <- df[[adj]]
    df <- aemo_dedupe(df, c("settlementdate", "regionid"))
    cols <- c("settlementdate", "regionid", "demand_mw", "demand_adjustment",
              "wdr_estimate")
  }
  df <- aemo_arrange(aemo_columns(df, cols),
                     c("settlementdate", "regionid", if (intervention) "intervention"))
  what <- c(total = "Total demand", operational = "Operational demand",
            operational_less_snsg = "Operational demand less non-scheduled generation")
  new_aemo_tbl(df, title = paste0(what[[measure]], ", ",
                                  paste(region, collapse = ", ")))
}

# Columns kept from the region tables of dispatch and of the forecasts.
AEMO_REGIONSUM_COLS <- c(
  "demand_and_nonschedgen", "initialsupply", "clearedsupply",
  "availablegeneration", "dispatchablegeneration", "dispatchableload",
  "netinterchange", "totalintermittentgeneration", "semischedule_clearedmw",
  "uigf", "ss_solar_uigf", "ss_wind_uigf", "ss_solar_clearedmw",
  "ss_wind_clearedmw"
)
