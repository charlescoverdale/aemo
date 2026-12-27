#' Interconnector flows
#'
#' Flow, limits, losses and shadow prices on the links between NEM regions,
#' every five minutes.
#'
#' @section Direction and timing:
#' A positive flow runs from the interconnector's `from_region` to its
#' `to_region`, as listed by [aemo_interconnectors()]. For `NSW1-QLD1`, a
#' positive number is power going north into Queensland.
#'
#' `meteredmwflow` is what was measured at the **start** of the interval.
#' `mwflow` is the target for the **end** of it.
#'
#' @inheritParams aemo_price
#' @param flow Optional. One or more interconnector codes, such as
#'   `"VIC1-NSW1"`. The default is all of them.
#' @param intervention Logical. When AEMO intervenes it runs dispatch twice.
#'   `FALSE` (default) returns the physical run, the one that was carried
#'   out. `TRUE` returns both, told apart by the `intervention` column (0 for
#'   the pricing run, 1 for the physical run).
#'
#' @return An `aemo_tbl` data frame sorted by time and interconnector.
#'   \describe{
#'     \item{settlementdate}{End of the interval, in market time.}
#'     \item{interconnectorid}{Interconnector code.}
#'     \item{meteredmwflow}{Measured flow at the start of the interval, MW.}
#'     \item{mwflow}{Target flow for the end of the interval, MW.}
#'     \item{mwlosses}{Calculated losses, MW.}
#'     \item{exportlimit, importlimit}{The most that could flow in the
#'       positive direction, and the limit in the other direction, MW.}
#'     \item{marginalvalue}{Shadow price of the link's own limit, AUD per
#'       MWh; zero unless it binds.}
#'     \item{marginalloss}{Marginal loss factor between the regions.}
#'     \item{exportgenconid, importgenconid}{The constraint that set each
#'       limit. Look it up with [aemo_gencon()].}
#'     \item{violationdegree, intervention}{As published.}
#'   }
#'
#' @source AEMO, `DISPATCHINTERCONNECTORRES` table, from
#'   <https://nemweb.com.au>.
#'
#' @family dispatch
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   now <- Sys.time()
#'   f <- aemo_interconnector("NSW1-QLD1", now - 3600, now)
#'   f[, c("settlementdate", "meteredmwflow", "exportlimit", "importlimit")]
#' })
#' options(op)
#' }
aemo_interconnector <- function(flow = NULL, start, end,
                                intervention = FALSE) {
  flow <- aemo_validate_ids(flow, "flow")
  aemo_validate_flag(intervention, "intervention")
  when <- aemo_validate_period(start, end)
  df <- aemo_fetch("interconnector", when$start, when$end)
  if (!is.null(flow)) aemo_check_known(flow, df$interconnectorid, "interconnector")
  df <- aemo_keep(df, "interconnectorid", flow)
  df <- aemo_dedupe(df, c("settlementdate", "interconnectorid", "intervention"))
  if (!intervention) df <- aemo_physical_run(df, c("settlementdate", "interconnectorid"))
  df <- aemo_columns(df, c("settlementdate", "interconnectorid", "meteredmwflow",
                           "mwflow", "mwlosses", "exportlimit", "importlimit",
                           "marginalvalue", "marginalloss", "exportgenconid",
                           "importgenconid", "violationdegree", "intervention"))
  df <- aemo_arrange(df, c("settlementdate", "interconnectorid",
                           if (intervention) "intervention"))
  new_aemo_tbl(df, title = paste0("Interconnector flows",
                                  if (!is.null(flow)) paste0(", ", paste(flow, collapse = ", "))))
}

#' Keep the run that was carried out.
#'
#' Rows with `intervention = 1` exist only when AEMO intervened; where they
#' do, they describe what happened and the `0` rows what would have.
#' @noRd
aemo_physical_run <- function(df, by) {
  if (nrow(df) == 0L || !"intervention" %in% names(df)) return(df)
  files <- attr(df, "aemo_files")
  df <- df[order(df$intervention, na.last = FALSE), , drop = FALSE]
  key <- do.call(paste, c(lapply(df[by], function(x) {
    if (inherits(x, "POSIXct")) as.numeric(x) else x
  }), sep = "\r"))
  df <- df[!duplicated(key, fromLast = TRUE), , drop = FALSE]
  attr(df, "aemo_files") <- files
  df
}

#' Say so when an identifier matches nothing, rather than return no rows.
#' @noRd
aemo_check_known <- function(x, seen, what) {
  lost <- setdiff(toupper(x), toupper(unique(seen)))
  if (length(lost) == 0L) return(invisible())
  near <- utils::head(sort(unique(seen)), 10L)
  cli::cli_warn(c(
    "AEMO's data for this period has no {what} {.val {lost}}.",
    "i" = if (length(near) > 0L) "Codes in the data include {.val {near}}."
  ), class = "aemo_unknown_code", call = NULL)
  invisible()
}
