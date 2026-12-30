#' Output of each generating unit
#'
#' What each scheduled and semi-scheduled unit in the National Electricity Market
#' (NEM) was producing, and what it was told to produce, every five minutes.
#'
#' @section Which number:
#' \describe{
#'   \item{`"scada_mw"` (default)}{`scadavalue`: output from AEMO's control system
#'     at the **start** of the interval. The row for 14:05 is the output at 14:00.
#'     Some non-scheduled units are included.}
#'   \item{`"target_mw"`}{`totalcleared`: the output that the unit was told to
#'     reach by the **end** of the interval, with `initialmw` (output at its
#'     start) and `availability`.}
#'   \item{`"both"`}{The two joined, one row for each unit and interval. A unit
#'     that is in only one of them has `NA` in the columns of the other.}
#' }
#' AEMO publishes targets the morning after, for days that end at 04:00. So
#' `"target_mw"` and `"both"` stop at 04:00 today or earlier, with a warning.
#'
#' @section Units that take power:
#' A battery that is one unit (`dispatchtype` `"BIDIRECTIONAL"` in [aemo_units()]) is
#' negative while it charges. A unit that only takes power (`dispatchtype` `"LOAD"`) is
#' **positive** while it does: the pumps of a hydro station, and the charging half of a
#' battery registered as two units, as batteries were until 2024. Take those away when you
#' add up output.
#'
#' @section Download size:
#' AEMO's files are not split by unit, so asking for one unit downloads the file
#' for all of them: about 1 MB for a day of output or 35 MB for a month, and 8 MB
#' for a day of targets or 130 MB for a month. A request that needs more than 500
#' MB stops and says so: see `options(aemo.max_download_mb = )` in
#' [aemo-package].
#'
#' If NEMweb lacks part of the period, a warning says which part. If it has none
#' of it, there is an error.
#'
#' @inheritSection aemo_price Times
#'
#' @inheritParams aemo_price
#' @param duid One or more dispatchable unit identifiers, such as `"BW01"`.
#'   `NULL` (default) gives every unit. [aemo_units()] lists them.
#' @param measure `"scada_mw"` (default), `"target_mw"` or `"both"`.
#' @param intervention For targets. When AEMO intervenes in the market it runs
#'   dispatch twice. `FALSE` (default) returns the physical run, which is what
#'   units were told to do. `TRUE` returns both, told apart by the column
#'   `intervention` (0 for the pricing run, 1 for the physical run).
#'
#' @return A data frame sorted by time and unit.
#'   \describe{
#'     \item{settlementdate}{End of the interval, in market time.}
#'     \item{duid}{Unit.}
#'     \item{scadavalue}{Output at the start of the interval, MW.}
#'     \item{initialmw}{The same, as the dispatch run used it, MW.}
#'     \item{totalcleared}{Target for the end of the interval, MW.}
#'     \item{availability}{The most that the unit offered, MW. For wind and solar
#'       farms it is capped by the forecast.}
#'     \item{rampuprate, rampdownrate}{MW per hour.}
#'     \item{semidispatchcap}{1 if a wind or solar farm was told to stay at or
#'       below its target.}
#'     \item{intervention}{Which run the row is from.}
#'   }
#'   `"scada_mw"` has the first three columns, `"target_mw"` all but
#'   `scadavalue`, and `"both"` all of them.
#'
#' @source AEMO, tables `DISPATCH_UNIT_SCADA` and `DISPATCHLOAD`, from
#'   <https://nemweb.com.au/Reports/Current/>.
#'
#' @export
#' @examplesIf interactive()
#' aemo_dispatch_units("BW01", "2026-12-20", "2026-12-21")
aemo_dispatch_units <- function(duid = NULL, start, end,
                                measure = c("scada_mw", "target_mw", "both"),
                                intervention = FALSE) {
  duid <- aemo_check_codes(duid, "duid")
  measure <- aemo_check_choice(measure, c("scada_mw", "target_mw", "both"), "measure")
  aemo_check_flag(intervention, "intervention")
  if (intervention && measure == "scada_mw") {
    aemo_bad("{.code intervention = TRUE} needs {.code measure = \"target_mw\"} or {.code \"both\"}.")
  }
  when <- aemo_check_period(start, end)

  by <- c("settlementdate", "duid")
  output <- target <- NULL
  if (measure != "scada_mw") {
    target <- aemo_fetch("target", when$start, when$end, duid, if (intervention) "both" else "physical")
    files <- attr(target, "files")
    target <- target[c(by, "initialmw", "totalcleared", "availability", "rampuprate",
                       "rampdownrate", "semidispatchcap", "intervention")]
  }
  if (measure != "target_mw") {
    output <- aemo_fetch("output", when$start, when$end, duid)
    files <- c(attr(output, "files"), if (measure == "both") files)
    output <- output[c(by, "scadavalue")]
  }
  df <- switch(measure, scada_mw = output, target_mw = target, both = {
    df <- merge(output, target, by = by, all = TRUE, sort = FALSE)
    aemo_sort(df, c(by, if (intervention) "intervention"))
  })
  title <- c(scada_mw = "NEM unit output", target_mw = "NEM unit targets",
             both = "NEM unit output and targets")
  new_aemo_tbl(df, title[[measure]], files)
}

#' Flows between regions
#'
#' Flow, limits and losses on the interconnectors between regions of the National
#' Electricity Market (NEM), every five minutes.
#'
#' @section Direction and timing:
#' A positive flow runs in the direction of the first column below.
#'
#' | Code | Positive flow | Name |
#' |:--|:--|:--|
#' | `N-Q-MNSP1` | New South Wales to Queensland | Terranora (Directlink) |
#' | `NSW1-QLD1` | New South Wales to Queensland | QNI |
#' | `NSW1-SA1` | New South Wales to South Australia | Project EnergyConnect, from 1 October 2026 |
#' | `T-V-MNSP1` | Tasmania to Victoria | Basslink |
#' | `V-S-MNSP1` | Victoria to South Australia | Murraylink |
#' | `V-SA` | Victoria to South Australia | Heywood |
#' | `VIC1-NSW1` | Victoria to New South Wales | VNI |
#'
#' `meteredmwflow` is what was measured at the **start** of the interval.
#' `mwflow` is the target for the **end** of it.
#'
#' @inheritSection aemo_price Times
#'
#' @section Missing periods:
#' If NEMweb lacks part of the period, a warning says which part. If it has none
#' of it, there is an error. One month is a download of about 2 MB. A request
#' that needs more than 500 MB stops and says so: see
#' `options(aemo.max_download_mb = )` in [aemo-package].
#'
#' @inheritParams aemo_price
#' @param flow One or more interconnector codes, such as `"VIC1-NSW1"`. `NULL`
#'   (default) gives all of them.
#' @param intervention When AEMO intervenes in the market it runs dispatch twice.
#'   `FALSE` (default) returns the physical run, the one that was carried out.
#'   `TRUE` returns both, told apart by the column `intervention` (0 for the
#'   pricing run, 1 for the physical run).
#'
#' @return A data frame sorted by time and interconnector.
#'   \describe{
#'     \item{settlementdate}{End of the interval, in market time.}
#'     \item{interconnectorid}{Interconnector code.}
#'     \item{meteredmwflow}{Measured flow at the start of the interval, MW.}
#'     \item{mwflow}{Target flow for the end of the interval, MW.}
#'     \item{mwlosses}{Calculated losses, MW.}
#'     \item{exportlimit, importlimit}{The most that could flow in the positive
#'       direction, and the limit in the other direction, MW.}
#'     \item{marginalvalue}{Shadow price of the interconnector's own limit, AUD
#'       per MWh. It is nearly always zero, because the limits printed here come from
#'       network constraints (`exportgenconid` and `importgenconid`), and what those
#'       cost is not in this table.}
#'     \item{marginalloss}{Marginal loss factor between the regions.}
#'     \item{exportgenconid, importgenconid}{AEMO's code for the network
#'       constraint that set each limit.}
#'     \item{violationdegree}{How far the interconnector's constraints were
#'       broken.}
#'     \item{intervention}{Which run the row is from.}
#'   }
#'
#' @source AEMO, table `DISPATCHINTERCONNECTORRES`, from
#'   <https://nemweb.com.au/Reports/Current/>. Names and directions: AEMO's
#'   table `INTERCONNECTOR`, and AEMO (2024), *Interconnector Capabilities*.
#'
#' @export
#' @examplesIf interactive()
#' f <- aemo_interconnector("NSW1-QLD1", "2026-12-20", "2026-12-21")
#' f[1:6, c("settlementdate", "meteredmwflow", "exportlimit", "importlimit")]
aemo_interconnector <- function(flow = NULL, start, end, intervention = FALSE) {
  flow <- aemo_check_codes(flow, "flow")
  aemo_check_flag(intervention, "intervention")
  when <- aemo_check_period(start, end)
  df <- aemo_fetch("flow", when$start, when$end, flow, if (intervention) "both" else "physical")
  files <- attr(df, "files")
  df <- df[c("settlementdate", "interconnectorid", "meteredmwflow", "mwflow", "mwlosses",
             "exportlimit", "importlimit", "marginalvalue", "marginalloss", "exportgenconid",
             "importgenconid", "violationdegree", "intervention")]
  new_aemo_tbl(df, paste0("NEM interconnector flows",
                          if (!is.null(flow)) paste0(", ", paste(flow, collapse = ", "))), files)
}
