# Network outages

#' Planned outages on the transmission network
#'
#' Lines, transformers and other equipment that their owners took, or plan to
#' take, out of service. With [aemo_constraints()] this helps explain why part
#' of the network was at its limit.
#'
#' @section What is in it:
#' * AEMO's list is of *planned* outages that owners submit. It has no record
#'   of faults: look for those in [aemo_market_notices()].
#' * About half of the entries never went ahead: they were withdrawn, or
#'   submitted again with new dates. They are left out unless
#'   `withdrawn = TRUE`.
#' * Where `issecondary` is 1 the work is on secondary equipment, such as
#'   protection, and the line or transformer itself stays in service.
#' * A line has a row for each end, with the same `outageid`.
#'
#' @section Times:
#' An outage counts as in the period if any part of it is. The actual start
#' and end are used where AEMO has them, and the planned ones otherwise. For
#' outages still to come, only the plan is known, and plans can be years
#' ahead.
#'
#' @param start,end Period. A date means midnight at its start, so one day is
#'   `start = "2026-11-15", end = "2026-11-16"`. Times are market time (UTC+10,
#'   no daylight saving). Dates in the future are allowed.
#' @param equipment_id Equipment, as in the column `equipmentid`, such as
#'   `"275KV_8869"`. The default is all. Owners reuse short names such as
#'   `"89"`, so check the substation too.
#' @param region Region codes. The default is all. About one outage in eight is
#'   at a place that AEMO's list of substations does not have, so its region is
#'   not known: asking for a region leaves those out, and says how many.
#' @param withdrawn Whether to include outages that were withdrawn or
#'   replaced.
#'
#' @return An `aemo_tbl` data frame with one row per outage and piece of
#'   equipment:
#'   \describe{
#'     \item{outageid}{AEMO's number for the outage.}
#'     \item{starttime, endtime}{Planned start and end.}
#'     \item{actual_starttime, actual_endtime}{Actual start and end, where
#'       recorded.}
#'     \item{status}{Such as `"Completed"`, `"Submitted"`, `"Permission to
#'       Proceed"`, `"Unlikely to proceed"` or `"Withdrawn"`.}
#'     \item{regionid, substationid, substation}{Where it is.}
#'     \item{equipmenttype}{`"LINE"`, `"TRANS"` (transformer), `"CB"` (circuit
#'       breaker), `"BUS"` (busbar), `"CAP"` (capacitor), `"REAC"` (reactor)
#'       and others.}
#'     \item{equipmentid, equipment}{Name and description.}
#'     \item{issecondary}{1 if the equipment itself stays in service.}
#'     \item{reason}{Reason the owner gave.}
#'     \item{recalltimeday, recalltimenight}{Minutes needed to bring the
#'       equipment back, by day and by night.}
#'     \item{submitteddate}{When it was first submitted.}
#'     \item{resubmitoutageid}{Number of the outage that replaced it.}
#'   }
#'
#' @source AEMO, `NETWORK_OUTAGEDETAIL`, `NETWORK_SUBSTATIONDETAIL` and
#'   `NETWORK_EQUIPMENTDETAIL` tables, from <https://nemweb.com.au>. The full
#'   list, back to 2003, is one file of about 25 MB.
#'
#' @family dispatch
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   o <- aemo_outages("2026-11-15", "2026-11-16", region = "SA1")
#'   o[o$equipmenttype == "LINE", c("starttime", "endtime", "equipment")]
#' })
#' options(op)
#' }
aemo_outages <- function(start, end, equipment_id = NULL, region = NULL,
                         withdrawn = FALSE) {
  period <- aemo_validate_period(start, end)
  equipment_id <- aemo_validate_ids(equipment_id, "equipment_id")
  if (!is.null(region)) region <- aemo_validate_region(region)
  aemo_validate_flag(withdrawn, "withdrawn")

  df <- aemo_register("NETWORK_OUTAGEDETAIL")
  files <- attr(df, "aemo_files")
  new <- aemo_recent_outages()
  # The monthly file has the whole list. NEMweb's file has the last two months
  # and what is planned, and is updated every half hour.
  key <- function(x) {
    paste(x$outageid, x$substationid, x$equipmenttype, x$equipmentid,
          x$elementid, sep = "\r")
  }
  df <- aemo_stack_typed(list(df[!key(df) %in% key(new), , drop = FALSE], new))

  from <- df$actual_starttime
  from[is.na(from)] <- df$starttime[is.na(from)]
  to <- df$actual_endtime
  to[is.na(to)] <- df$endtime[is.na(to)]
  keep <- !is.na(from) & from < period$end & (is.na(to) | to > period$start)
  if (!withdrawn) {
    keep <- keep & !(df$outagestatuscode %in% c("WDRAWN", "RESUBMIT"))
  }
  df <- df[keep, , drop = FALSE]
  if (!is.null(equipment_id)) {
    df <- df[toupper(df$equipmentid) %in% equipment_id, , drop = FALSE]
  }

  place <- aemo_register("NETWORK_SUBSTATIONDETAIL")
  place <- place[order(place$validfrom), , drop = FALSE]
  place <- place[!duplicated(place$substationid, fromLast = TRUE), , drop = FALSE]
  row <- match(df$substationid, place$substationid)
  df$regionid <- place$regionid[row]
  df$substation <- place$description[row]
  if (!is.null(region)) {
    unknown <- length(unique(df$outageid[is.na(df$regionid)]))
    if (unknown > 0L) {
      cli::cli_inform("{unknown} outage{?s} in this period {?is/are} left out because AEMO's list does not give {cli::qty(unknown)}{?its/their} region.")
    }
    df <- df[df$regionid %in% region, , drop = FALSE]
  }
  what <- aemo_register("NETWORK_EQUIPMENTDETAIL")
  what <- what[order(what$validfrom), , drop = FALSE]
  what <- what[!duplicated(what$elementid, fromLast = TRUE), , drop = FALSE]
  df$equipment <- what$description[match(df$elementid, what$elementid)]
  code <- aemo_register("NETWORK_OUTAGESTATUSCODE")
  df$status <- code$description[match(df$outagestatuscode, code$outagestatuscode)]
  df$status[is.na(df$status)] <- df$outagestatuscode[is.na(df$status)]

  df <- df[order(df$starttime, df$outageid, df$substationid, df$equipmentid), ,
           drop = FALSE]
  attr(df, "aemo_files") <- c(files, attr(new, "aemo_files"))
  df <- aemo_columns(df, c(
    "outageid", "starttime", "endtime", "actual_starttime", "actual_endtime",
    "status", "regionid", "substationid", "substation", "equipmenttype",
    "equipmentid", "equipment", "issecondary", "reason", "recalltimeday",
    "recalltimenight", "submitteddate", "resubmitoutageid"))
  # AEMO sometimes has the same equipment under two element numbers.
  files <- attr(df, "aemo_files")
  df <- df[!duplicated(df), , drop = FALSE]
  rownames(df) <- NULL
  attr(df, "aemo_files") <- files
  new_aemo_tbl(df, title = "NEM planned network outages")
}

#' The newest list of recent and planned outages.
#'
#' Every half hour NEMweb gets a file with the list. At 10 am each day it gets
#' two more, with the same kind of name, that hold only the tables of
#' substations and equipment.
#' @noRd
aemo_recent_outages <- function() {
  files <- aemo_list_dir("/Reports/Current/Network/")
  files$at <- aemo_file_timestamp(files$name)
  files <- files[!is.na(files$at), , drop = FALSE]
  files <- files[order(files$at, decreasing = TRUE), , drop = FALSE]
  for (url in utils::head(files$url, 6L)) {
    df <- tryCatch(
      aemo_read_zip(aemo_download_cached(url, quiet = TRUE),
                    c("NETWORK", "OUTAGEDETAIL")),
      aemo_missing_table = function(e) NULL)
    if (is.null(df)) next
    df <- aemo_types(df)
    attr(df, "aemo_files") <- url
    return(df)
  }
  cli::cli_abort("NEMweb has no recent file of network outages.",
                 class = "aemo_no_data", call = NULL)
}
