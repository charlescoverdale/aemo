#' Electricity demand by region
#'
#' Demand in the regions of the National Electricity Market (NEM), on the
#' definition you choose.
#'
#' @section Which measure:
#' AEMO defines several kinds of demand. All of them leave out rooftop solar
#' and most other small generators, which lower the demand that the grid sees.
#' \describe{
#'   \item{`"total"` (default)}{`TOTALDEMAND` from each five-minute dispatch
#'     run: the demand to be met at the end of the interval by the region's
#'     scheduled and semi-scheduled generation and by imports, less scheduled
#'     loads. It is the demand that sets the price. It is a forecast for the next
#'     five minutes, not a meter reading.}
#'   \item{`"operational"`}{AEMO's operational demand: an average over each
#'     half-hour, as measured. It also counts large wind and solar farms that are
#'     not scheduled, and leaves out scheduled loads and the charging of large
#'     batteries. AEMO's demand forecasts and records use it. Available from
#'     August 2024.}
#'   \item{`"operational_less_snsg"`}{Operational demand less significant
#'     non-scheduled generation. Available from 31 January 2025. It is not in
#'     AEMO's monthly archive, so older days may go.}
#' }
#'
#' @inheritSection aemo_price Times
#'
#' @section Missing periods:
#' If NEMweb lacks part of the period, a warning says which part. If it has none
#' of it, there is an error. One month of total demand is a download of about 6
#' MB. A request that needs more than 500 MB stops and says so: see
#' `options(aemo.max_download_mb = )` in [aemo-package].
#'
#' @inheritParams aemo_price
#' @param measure `"total"` (default), `"operational"` or
#'   `"operational_less_snsg"`. See **Which measure**.
#' @param intervention For `measure = "total"` only. `TRUE` returns both the
#'   pricing run and the physical run when AEMO intervenes: see [aemo_price()].
#'
#' @return A data frame sorted by time and region.
#'   \describe{
#'     \item{settlementdate}{End of the interval, in market time: every five
#'       minutes for `"total"`, every half-hour for the others.}
#'     \item{regionid}{Region.}
#'     \item{demand_mw}{The measure asked for, MW.}
#'   }
#'   With `"total"`, columns of AEMO's table `DISPATCHREGIONSUM` follow, all in
#'   MW:
#'   \describe{
#'     \item{demand_and_nonschedgen}{Scheduled generation and imports, plus an
#'       allowance for non-scheduled generation.}
#'     \item{initialsupply, clearedsupply}{Generation plus imports, at the start
#'       of the interval and as dispatched for its end.}
#'     \item{availablegeneration}{All the generation that was on offer.}
#'     \item{dispatchablegeneration, dispatchableload}{Generation and load
#'       dispatched.}
#'     \item{netinterchange}{Net flow to other regions: exports are positive.}
#'     \item{totalintermittentgeneration}{The allowance made for non-scheduled
#'       generation.}
#'     \item{semischedule_clearedmw, uigf}{Semi-scheduled wind and solar farms:
#'       their dispatch, and the forecast of what they could produce.}
#'     \item{ss_solar_uigf, ss_wind_uigf, ss_solar_clearedmw,
#'       ss_wind_clearedmw}{The same, for solar and for wind. AEMO added these in
#'       September 2020, and they are `NA` before that.}
#'     \item{intervention}{0 for the pricing run, 1 for the physical run.}
#'   }
#'   With the other two, `demand_adjustment` is AEMO's estimate of load shedding
#'   and of reserves called on, and `wdr_estimate` its estimate of wholesale
#'   demand response, both in MW. Neither is included in `demand_mw`.
#'
#' @source AEMO, tables `DISPATCHREGIONSUM` and `DEMANDOPERATIONALACTUAL` and
#'   the operational demand reports, from
#'   <https://nemweb.com.au/Reports/Current/>. Definitions: AEMO (2024),
#'   *Demand Terms in EMMS Data Model*.
#'
#' @export
#' @examplesIf interactive()
#' d <- aemo_demand("VIC1", "2026-11-15", "2026-11-16")
#' d[1:6, c("settlementdate", "regionid", "demand_mw")]
aemo_demand <- function(region = NULL, start, end,
                        measure = c("total", "operational", "operational_less_snsg"),
                        intervention = FALSE) {
  region <- aemo_check_region(region)
  if (identical(measure, "native")) {
    cli::cli_abort(c(
      "{.code measure = \"native\"} has been removed.",
      "i" = "It returned total demand, not native demand. NEMweb does not have native demand."
    ), class = c("aemo_removed", "aemo_bad_argument"), call = NULL)
  }
  measure <- aemo_check_choice(measure, c("total", "operational", "operational_less_snsg"), "measure")
  aemo_check_flag(intervention, "intervention")
  when <- aemo_check_period(start, end)

  if (measure == "total") {
    df <- aemo_fetch("region", when$start, when$end, region, if (intervention) "both" else "pricing")
    files <- attr(df, "files")
    names(df)[names(df) == "totaldemand"] <- "demand_mw"
    df <- df[c("settlementdate", "regionid", "demand_mw",
               setdiff(AEMO_REPORTS$region$numbers, c("totaldemand", "intervention")), "intervention")]
  } else {
    if (intervention) {
      aemo_bad("{.code intervention = TRUE} needs {.code measure = \"total\"}.")
    }
    df <- aemo_fetch(measure, when$start, when$end, region)
    files <- attr(df, "files")
    df <- df[c("settlementdate", "regionid", AEMO_REPORTS[[measure]]$numbers)]
    names(df)[3:5] <- c("demand_mw", "demand_adjustment", "wdr_estimate")
  }
  what <- c(total = "NEM total demand", operational = "NEM operational demand",
            operational_less_snsg = "NEM operational demand less non-scheduled generation")
  new_aemo_tbl(df, paste0(what[[measure]], ", ", paste(region, collapse = ", ")), files)
}
