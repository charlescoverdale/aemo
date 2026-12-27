# Settlement tables that AEMO makes public

#' Settlement by region
#'
#' What AEMO's settlement of the market came to, by region: energy and money,
#' surpluses on interconnectors, and the cost of ancillary services. Amounts
#' for a single company are confidential and are not on NEMweb.
#'
#' @section Runs:
#' AEMO settles each day several times as meter data improve: the next day,
#' then for the preliminary and final statements about one and three weeks
#' later, then in revisions about 20 and 30 weeks later. You get one row for
#' each interval, from the last run made up to five weeks after `end`. That is
#' normally the final statement. `revised = TRUE` also reads the files that
#' hold the revisions, which come months later. For `"energy"` the files stop
#' at about a week after the month, so late days have an earlier run and
#' `revised` makes no difference from August 2026.
#'
#' @section What AEMO's files cover:
#' Files are monthly, by the date of the run. Those for May to November 2021
#' and for January to November of 2022 and 2023 are nearly empty, and the
#' December file has the whole year. For `"fcas_recovery"` those December files
#' are 330 to 870 MB each, so they need a higher `aemo.max_download_mb`. The
#' first runs for January to July 2024 were never archived: the figures for
#' those months are from the revisions. `"energy"` starts on 2 June 2024.
#'
#' @param table Which table:
#'   \describe{
#'     \item{`"energy"`}{Energy bought and sold, in MWh and dollars.}
#'     \item{`"residues"`}{Settlement residue on each interconnector: the
#'       value of the energy arriving less that of the energy leaving.}
#'     \item{`"fcas_recovery"`}{Cost of frequency control services recovered
#'       in each region.}
#'     \item{`"ancillary"`}{Payments for other ancillary services, such as
#'       system restart and reactive power.}
#'   }
#' @param start,end Period. Gives the intervals that end after `start`, up to
#'   and including `end`. A date means midnight at its start, so one day is
#'   `start = "2026-10-15", end = "2026-10-16"`. Times are market time (UTC+10,
#'   no daylight saving). AEMO's monthly files appear about a week after the
#'   month ends.
#' @param revised Whether to look for the revisions made 20 and 30 weeks
#'   later. It takes more downloads.
#'
#' @return An `aemo_tbl` data frame. All have `interval_datetime` (end of the
#'   five-minute interval, or half hour before 1 October 2021), `regionid`,
#'   `run` (settlement run number) and `lastchanged` (when it was run).
#'
#'   `"energy"` adds, as AEMO signs them, consumption as negative and
#'   generation as positive: `ce_mwh` (energy consumed), `ufea_mwh`
#'   (unaccounted-for energy), `ace_mwh` and `ace_amount` (adjusted consumed
#'   energy, and dollars), `asoe_mwh` and `asoe_amount` (adjusted sent-out
#'   energy, and dollars), and `total_mwh` and `total_amount`.
#'
#'   `"residues"` adds `interconnectorid`, `flow_mwh` (energy into the region
#'   at its reference node, negative for energy out), `losses_mwh` and
#'   `surplusvalue` (dollars). Each interval has a row for each end, and the
#'   surplus is the sum of the two. AEMO calls the second and third `MWFLOW`
#'   and `LOSSFACTOR`, though they are energy.
#'
#'   `"fcas_recovery"` adds `bidtype` (the service) and the amounts recovered:
#'   `regionrecovery` until 2 June 2024, and after it `regionrecoveryamount`,
#'   split into `regionrecoveryamount_ace` and `regionrecoveryamount_asoe`,
#'   with the energy it was spread over.
#'
#'   `"ancillary"` adds `service`, `paymenttype` and `paymentamount`
#'   (dollars).
#'
#' @source AEMO, `SET_ENERGY_REGION_SUMMARY`, `SETIRSURPLUS`,
#'   `SETFCASREGIONRECOVERY` and `SET_ANCILLARY_SUMMARY` tables, from
#'   <https://nemweb.com.au>.
#'
#' @family reference
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   # Surplus on each interconnector over a day
#'   s <- aemo_settlement("residues", "2026-10-15", "2026-10-16")
#'   tapply(s$surplusvalue, s$interconnectorid, sum)
#' })
#' options(op)
#' }
aemo_settlement <- function(table = c("energy", "residues", "fcas_recovery",
                                      "ancillary"),
                            start, end, revised = FALSE) {
  if (identical(table, "cashflow")) {
    cli::cli_abort(c(
      "AEMO does not publish {.val SETCFM}, the table behind {.val cashflow}.",
      "i" = "Totals by region are in {.code table = \"energy\"}."
    ), class = "aemo_removed", call = NULL)
  }
  table <- match.arg(table)
  period <- aemo_validate_period(start, end)
  aemo_validate_flag(revised, "revised")
  spec <- AEMO_SETTLEMENT[[table]]

  day1 <- as.Date(period$start, tz = AEMO_TIMEZONE)
  day2 <- as.Date(period$end - 1, tz = AEMO_TIMEZONE)
  if (day2 < spec$first) {
    cli::cli_abort("AEMO's archive has this table from {format(spec$first)}.",
                   class = "aemo_no_data", call = NULL)
  }
  days <- seq(max(day1, spec$first), day2, by = "day")
  days <- days[days <= aemo_today()]

  later <- if (table == "energy") NULL else aemo_revision_months(days)
  months <- aemo_run_months(table, days)
  if (revised) months <- c(months, later)
  df <- aemo_read_settlement(spec, months, days)
  if (!revised && length(later) > 0L) {
    lost <- days[!days %in% df$day]
    more <- setdiff(format(aemo_revision_months(lost)), format(months))
    # Asked for by day, so a gap costs only the files that can fill it.
    if (length(lost) > 0L && length(more) > 0L) {
      extra <- aemo_read_settlement(spec, as.Date(more), lost)
      if (nrow(extra) > 0L) {
        files <- c(attr(df, "aemo_files"), attr(extra, "aemo_files"))
        df <- if (nrow(df) > 0L) aemo_stack_typed(list(df, extra)) else extra
        attr(df, "aemo_files") <- files
      }
    }
  }
  files <- attr(df, "aemo_files")
  lost <- days[!days %in% df$day]
  if (nrow(df) == 0L) {
    cli::cli_abort(c(
      "AEMO's archive has no settlement data from {aemo_say_time(period$start)} to {aemo_say_time(period$end)}.",
      "i" = "Monthly files appear about a week after the month ends."
    ), class = "aemo_no_data", call = NULL)
  }
  if (length(lost) > 0L) {
    cli::cli_warn(c(
      "AEMO's archive has nothing for {length(lost)} of {length(days)} days.",
      "i" = "The first is {format(lost[1L])}."
    ), class = "aemo_partial_period", call = NULL)
  }

  df <- df[order(df$lastchanged, df$run), , drop = FALSE]
  df <- df[!duplicated(df[c("interval_datetime", spec$by)], fromLast = TRUE), ,
           drop = FALSE]
  df <- df[df$interval_datetime > period$start &
             df$interval_datetime <= period$end, , drop = FALSE]
  attr(df, "aemo_files") <- files
  df <- aemo_columns(df, c("interval_datetime", spec$by, spec$cols, "run",
                           "lastchanged"))
  new_aemo_tbl(aemo_arrange(df, c("interval_datetime", spec$by)),
               title = spec$title)
}

#' The public settlement tables.
#' @noRd
AEMO_SETTLEMENT <- list(
  energy = list(
    file = "SET_ENERGY_REGION_SUMMARY", table = "ENERGY_REGION_SUMMARY",
    first = as.Date("2024-06-02"), by = "regionid",
    cols = c("ce_mwh", "ufea_mwh", "ace_mwh", "ace_amount", "asoe_mwh",
             "asoe_amount", "total_mwh", "total_amount"),
    title = "NEM settlement: energy by region"),
  residues = list(
    file = "SETIRSURPLUS", table = "IRSURPLUS",
    first = as.Date("2015-01-01"), by = c("interconnectorid", "regionid"),
    cols = c("flow_mwh", "losses_mwh", "surplusvalue"),
    title = "NEM settlement: interconnector residues"),
  fcas_recovery = list(
    file = "SETFCASREGIONRECOVERY", table = "FCASREGIONRECOVERY",
    first = as.Date("2015-01-01"), by = c("regionid", "bidtype"),
    cols = c("regionrecovery", "regionrecoveryamount",
             "regionrecoveryamount_ace", "regionrecoveryamount_asoe",
             "generatorregionenergy", "customerregionenergy",
             "region_ace_mwh", "region_asoe_mwh"),
    title = "NEM settlement: FCAS recovery by region"),
  ancillary = list(
    file = "SET_ANCILLARY_SUMMARY", table = "ANCILLARY_SUMMARY",
    first = as.Date("2015-01-01"), by = c("regionid", "service", "paymenttype"),
    cols = "paymentamount",
    title = "NEM settlement: other ancillary services")
)

#' Monthly files that hold the runs made up to five weeks after some days.
#' @noRd
aemo_run_months <- function(table, days) {
  if (length(days) == 0L) return(days)
  if (table == "energy") {
    # Until July 2026 each file repeats everything since June 2024. After
    # that a file has the days from the 2nd of the month to the 1st of the next.
    whole <- as.Date("2026-07-01")
    old <- days[days < as.Date("2026-08-02")]
    new <- days[days >= as.Date("2026-08-02")]
    out <- aemo_month_start(new - 1)
    if (length(old) > 0L) {
      out <- c(min(aemo_month_start(max(old) + 35), whole), out)
    }
    return(unique(out))
  }
  aemo_settlement_file(c(days + 1, days + 35))
}

#' Files that hold the revisions about 20 and 30 weeks later.
#' @noRd
aemo_revision_months <- function(days) {
  if (length(days) == 0L) return(days)
  aemo_settlement_file(c(days + 125, days + 150, days + 192, days + 220))
}

#' The file with the runs made on some days: one a month, but one a year from
#' May 2021 to December 2023.
#' @noRd
aemo_settlement_file <- function(run_days) {
  m <- unique(aemo_month_start(run_days))
  yearly <- m >= as.Date("2021-05-01") & m <= as.Date("2023-12-01")
  if (any(yearly)) {
    m[yearly] <- as.Date(paste0(format(m[yearly], "%Y"), "-12-01"))
  }
  sort(unique(m))
}

#' Read the settlement of some days from some monthly files.
#' @noRd
aemo_read_settlement <- function(spec, months, days) {
  now <- aemo_today()
  months <- sort(unique(months[months <= now & months >= AEMO_MMSDM_FIRST]))
  files <- do.call(rbind, lapply(months, function(m) aemo_mmsdm_files(spec$file, m)))
  if (is.null(files) || nrow(files) == 0L || length(days) == 0L) {
    return(data.frame(day = as.Date(character(0))))
  }
  # Rows of other days are dropped as the file is read.
  want <- if (length(days) <= 62L) format(days, "%Y/%m/%d 00:00:00")
  df <- aemo_mmsdm_table(spec$file, c("SETTLEMENTS", spec$table), files, want)
  got <- attr(df, "aemo_files")
  df$day <- as.Date(df$settlementdate, tz = AEMO_TIMEZONE)
  df <- df[df$day %in% days, , drop = FALSE]
  minutes <- ifelse(df$day >= as.Date("2021-10-01"), 5, 30)
  df$interval_datetime <- df$settlementdate + df$periodid * minutes * 60
  names(df)[names(df) %in% c("settlementrunno", "versionno")] <- "run"
  names(df)[names(df) == "mwflow"] <- "flow_mwh"
  names(df)[names(df) == "lossfactor"] <- "losses_mwh"
  attr(df, "aemo_files") <- got
  df
}
