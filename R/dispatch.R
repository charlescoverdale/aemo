#' Output of each generating unit
#'
#' What every scheduled and semi-scheduled unit in the NEM was producing, and
#' what it was told to produce, every five minutes.
#'
#' @section Which number:
#' \describe{
#'   \item{`"scada_mw"` (default)}{`scadavalue`: the unit's output from AEMO's
#'     control system at the **start** of the interval. The row stamped 14:05
#'     is the output at 14:00. Some non-scheduled units are included.}
#'   \item{`"target_mw"`}{`totalcleared`: the output the unit was told to
#'     reach by the **end** of the interval, with `initialmw` (output at its
#'     start) and `availability`.}
#'   \item{`"both"`}{The two joined, one row per unit and interval.}
#' }
#' AEMO publishes targets the morning after, so `"target_mw"` and `"both"`
#' stop at 04:00 today or earlier.
#'
#' Batteries and pumps can be negative: they are taking power from the grid.
#'
#' @section Download size:
#' AEMO files are not split by unit, so asking for one unit downloads the file
#' for all of them: about 1 MB a day for output and 8 MB a day for targets.
#'
#' @inheritParams aemo_price
#' @param duid Optional. One or more dispatchable unit identifiers, such as
#'   `"BW01"`. The default is every unit. [aemo_units()] lists them.
#' @param measure `"scada_mw"` (default), `"target_mw"` or `"both"`.
#' @param intervention Logical, for targets. When AEMO intervenes it runs
#'   dispatch twice. `FALSE` (default) returns the physical run, which is
#'   what units were told to do. `TRUE` returns both, told apart by the
#'   `intervention` column (0 for the pricing run, 1 for the physical run).
#'
#' @return An `aemo_tbl` data frame sorted by time and unit, with
#'   `settlementdate` (end of the interval, in market time), `duid` and:
#'   \describe{
#'     \item{scadavalue}{Output at the start of the interval, MW.}
#'     \item{initialmw}{The same, as used by the dispatch run, MW.}
#'     \item{totalcleared}{Target for the end of the interval, MW.}
#'     \item{availability}{The most the unit offered, MW; for wind and solar
#'       farms, capped by the forecast.}
#'     \item{rampuprate, rampdownrate}{MW per hour.}
#'     \item{semidispatchcap}{1 if a wind or solar farm was told to stay at or
#'       below its target.}
#'     \item{intervention}{Which run the row is from.}
#'   }
#'
#' @source AEMO, `DISPATCH_UNIT_SCADA` and `DISPATCHLOAD` tables, from
#'   <https://nemweb.com.au>.
#'
#' @family dispatch
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   now <- Sys.time()
#'   aemo_dispatch_units("BW01", now - 3600, now)
#' })
#' options(op)
#' }
aemo_dispatch_units <- function(duid = NULL, start, end,
                                measure = c("scada_mw", "target_mw", "both"),
                                intervention = FALSE) {
  duid <- aemo_validate_ids(duid, "duid")
  measure <- match.arg(measure)
  aemo_validate_flag(intervention, "intervention")
  when <- aemo_validate_period(start, end)

  by <- c("settlementdate", "duid")
  scada <- target <- NULL
  if (measure != "target_mw") {
    scada <- aemo_fetch("scada", when$start, when$end, contains = duid)
    scada <- aemo_keep(scada, "duid", duid)
    scada <- aemo_columns(aemo_dedupe(scada, by), c(by, "scadavalue"))
  }
  if (measure != "scada_mw") {
    target <- aemo_unit_solution(duid, when$start, when$end, intervention)
    target <- aemo_columns(target, c(
      by, "initialmw", "totalcleared", "availability", "rampuprate",
      "rampdownrate", "semidispatchcap", "intervention"))
  }
  if (measure == "both") {
    files <- c(attr(scada, "aemo_files"), attr(target, "aemo_files"))
    df <- merge(target, scada, by = by, all = TRUE, sort = FALSE)
    df <- df[, c(by, "scadavalue", setdiff(names(df), c(by, "scadavalue"))),
             drop = FALSE]
    attr(df, "aemo_files") <- files
  } else {
    df <- if (is.null(scada)) target else scada
  }
  if (!is.null(duid)) aemo_check_known(duid, df$duid, "unit")
  df <- aemo_arrange(df, c(by, if (intervention && !is.null(target)) "intervention"))
  what <- c(scada_mw = "Unit output", target_mw = "Unit dispatch targets",
            both = "Unit output and dispatch targets")
  new_aemo_tbl(df, title = what[[measure]])
}

#' @noRd
aemo_unit_solution <- function(duid, start, end, intervention) {
  df <- aemo_fetch("unit_solution", start, end, contains = duid)
  df <- aemo_keep(df, "duid", duid)
  df <- aemo_dedupe(df, c("settlementdate", "duid", "intervention"))
  if (!intervention) df <- aemo_physical_run(df, c("settlementdate", "duid"))
  df
}

#' FCAS amounts enabled for each unit
#'
#' How much of each frequency control ancillary service (FCAS) every unit was
#' enabled to provide, every five minutes. These are targets from the
#' dispatch run, not measured responses.
#'
#' AEMO publishes them the morning after, about 8 MB for each day.
#'
#' @inheritParams aemo_dispatch_units
#' @inheritParams aemo_fcas
#'
#' @return An `aemo_tbl` data frame with `settlementdate` (end of the
#'   interval, in market time), `duid`, one column per service in MW (for
#'   example `raise6sec`) and `intervention`. The one-second services are
#'   `NA` before 9 October 2023.
#'
#' @seealso [aemo_fcas()] for prices.
#' @source AEMO, `DISPATCHLOAD` table, from <https://nemweb.com.au>.
#' @family dispatch
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   day <- Sys.Date() - 3
#'   aemo_fcas_enablement("HPR1", day, day + 1, service = "RAISEREG")
#' })
#' options(op)
#' }
aemo_fcas_enablement <- function(duid = NULL, start, end, service = NULL,
                                 intervention = FALSE) {
  duid <- aemo_validate_ids(duid, "duid")
  service <- aemo_validate_service(service)
  aemo_validate_flag(intervention, "intervention")
  when <- aemo_validate_period(start, end)
  df <- aemo_unit_solution(duid, when$start, when$end, intervention)
  if (!is.null(duid)) aemo_check_known(duid, df$duid, "unit")
  df <- aemo_columns(df, c("settlementdate", "duid", service, "intervention"))
  df <- aemo_arrange(df, c("settlementdate", "duid",
                           if (intervention) "intervention"))
  new_aemo_tbl(df, title = "FCAS amounts enabled, by unit")
}
