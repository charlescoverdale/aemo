# Regions, interconnectors, units and participants

#' Regions of the National Electricity Market
#'
#' The five regions, with their time zones.
#'
#' Every time in AEMO's files, and in this package, is market time: Australian
#' Eastern Standard Time (UTC+10) all year, with no daylight saving. Use
#' `wall_timezone` to turn it into the time on local clocks.
#'
#' @return An `aemo_tbl` data frame with one row per region:
#'   \describe{
#'     \item{region}{Region code, the `regionid` of every other table.}
#'     \item{name, state}{State. The New South Wales region includes the
#'       Australian Capital Territory.}
#'     \item{wall_timezone}{Time zone people in the region live by.}
#'     \item{market_timezone}{Time zone of the market.}
#'     \item{commenced}{Date the region joined the market.}
#'   }
#'   A sixth region, Snowy (`SNOWY1`), was abolished on 1 July 2008.
#'
#' @source AEMO, `REGION` table, from <https://nemweb.com.au>. Dates:
#'   Australian Energy Regulator (2008), *State of the energy market 2008*,
#'   chapter 2; AEMO (2024), *Interconnector Capabilities*.
#'
#' @family reference
#' @export
#' @examples
#' aemo_regions()
#'
#' # The summer evening peak in Melbourne, in local time
#' peak <- as.POSIXct("2026-01-27 17:30", tz = "Australia/Brisbane")
#' format(peak, tz = "Australia/Melbourne")
aemo_regions <- function() {
  start <- as.Date("1998-12-13")
  df <- data.frame(
    region = AEMO_REGIONS,
    name = c("New South Wales", "Queensland", "South Australia", "Tasmania",
             "Victoria"),
    state = c("NSW", "QLD", "SA", "TAS", "VIC"),
    wall_timezone = c("Australia/Sydney", "Australia/Brisbane",
                      "Australia/Adelaide", "Australia/Hobart",
                      "Australia/Melbourne"),
    market_timezone = AEMO_TIMEZONE,
    commenced = c(start, start, start, as.Date("2005-05-29"), start),
    stringsAsFactors = FALSE
  )
  new_aemo_tbl(df, title = "NEM regions", retrieved = NULL)
}

#' Interconnectors between regions
#'
#' The seven interconnectors in AEMO's dispatch, and which way a positive flow
#' runs.
#'
#' @return An `aemo_tbl` data frame with one row per interconnector:
#'   \describe{
#'     \item{interconnector_id}{AEMO's code, the `interconnectorid` of
#'       [aemo_interconnector()].}
#'     \item{from_region, to_region}{A positive flow runs from the first to the
#'       second.}
#'     \item{name}{The name in common use.}
#'     \item{commissioned}{Year it was commissioned. `NA` for Victoria to New
#'       South Wales, which grew with the Snowy scheme. For Project
#'       EnergyConnect it is the year AEMO began to dispatch it.}
#'   }
#'   Two more codes, `SNOWY1` and `V-SN`, are in data from before 1 July 2008,
#'   when the Snowy region was abolished. `NSW1-SA1` is in data from 1 October
#'   2026.
#'
#' @source AEMO, `INTERCONNECTOR` and `DISPATCHINTERCONNECTORRES` tables, from
#'   <https://nemweb.com.au>, and AEMO (2024), *Interconnector Capabilities*.
#'
#' @family reference
#' @export
#' @examples
#' aemo_interconnectors()
aemo_interconnectors <- function() {
  df <- data.frame(
    interconnector_id = c("N-Q-MNSP1", "NSW1-QLD1", "NSW1-SA1", "T-V-MNSP1",
                          "V-S-MNSP1", "V-SA", "VIC1-NSW1"),
    from_region = c("NSW1", "NSW1", "NSW1", "TAS1", "VIC1", "VIC1", "VIC1"),
    to_region = c("QLD1", "QLD1", "SA1", "VIC1", "SA1", "SA1", "NSW1"),
    name = c("Terranora (Directlink)",
             "Queensland to New South Wales Interconnector (QNI)",
             "Project EnergyConnect", "Basslink", "Murraylink", "Heywood",
             "Victoria to New South Wales Interconnector (VNI)"),
    commissioned = c(2000L, 2001L, 2026L, 2006L, 2002L, 1989L, NA),
    stringsAsFactors = FALSE
  )
  new_aemo_tbl(df, title = "NEM interconnectors", retrieved = NULL)
}

#' Generating units, batteries and loads
#'
#' The register of units: where each one is, who runs it, what it burns and how
#' big it is.
#'
#' @section Dates:
#' AEMO starts a new record for a unit whenever a detail changes, such as its
#' loss factor every 1 July. You get the record in force on `as_of`, so each
#' unit has one row. Units that had closed by then are left out: to study
#' Hazelwood, ask for a date before it closed.
#'
#' The register is in AEMO's monthly archive, which appears about a week after
#' the month ends. Units registered since then are missing.
#'
#' @section Adding up capacity:
#' Not every row is a power station of its own. AEMO has 29 entries of 3,000 MW
#' each for reserves it may contract (`RT_VIC1`, `DG_VIC1` and so on), and it
#' lists the Snowy scheme's Murray and Tumut stations both whole and machine by
#' machine. Before 2002 every Snowy station has the capacity of the whole
#' scheme, and Basslink, Murraylink and Directlink were once listed as
#' generators. `count_capacity` is `FALSE` for the entries to leave out, so add
#' up only the rows where it is `TRUE`.
#'
#' @param as_of A date. The default is today.
#'
#' @return An `aemo_tbl` data frame with one row per unit:
#'   \describe{
#'     \item{duid}{Dispatchable unit identifier.}
#'     \item{stationname, stationid}{Power station.}
#'     \item{regionid}{Region.}
#'     \item{participantid, participant}{Code and name of the company
#'       registered for the unit. It is often a subsidiary, so adding up by
#'       this name does not give totals by corporate group.}
#'     \item{dispatchtype}{`"GENERATOR"`, `"LOAD"` or `"BIDIRECTIONAL"`
#'       (batteries).}
#'     \item{dispatchsubtype}{`"WDR"` for wholesale demand response, which
#'       AEMO treats as a load. Otherwise missing.}
#'     \item{schedule_type}{`"SCHEDULED"`, `"SEMI-SCHEDULED"` (large wind and
#'       solar) or `"NON-SCHEDULED"`.}
#'     \item{energy_source}{Fuel or technology, as AEMO records it for its
#'       emissions factors. More than one is separated by a semicolon.
#'       Missing for most loads.}
#'     \item{registeredcapacity, maxcapacity}{MW.}
#'     \item{count_capacity}{Whether to count the row in a total. See below.}
#'     \item{connectionpointid}{Where the unit joins the network.}
#'     \item{transmissionlossfactor, distributionlossfactor}{See
#'       [aemo_mlf()].}
#'     \item{start_date, end_date}{Dates of this record, not of the unit's
#'       life. `end_date` is `NA` when the record is still open.}
#'   }
#'
#' @source AEMO, `DUDETAILSUMMARY`, `DUDETAIL`, `DUALLOC`, `GENUNITS`,
#'   `STATION` and `PARTICIPANT` tables, from <https://nemweb.com.au>.
#'
#' @family reference
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   u <- aemo_units()
#'   gen <- u[u$dispatchtype == "GENERATOR" & u$count_capacity, ]
#'   tapply(gen$registeredcapacity, gen[c("energy_source", "regionid")], sum)
#'
#'   # Before Liddell closed
#'   old <- aemo_units("2022-01-01")
#'   old[old$stationid == "LIDDELL", c("duid", "stationname", "maxcapacity")]
#' })
#' options(op)
#' }
aemo_units <- function(as_of = NULL) {
  day <- aemo_validate_day(as_of, "as_of")
  df <- aemo_register_on(aemo_register("DUDETAILSUMMARY"), day)
  files <- attr(df, "aemo_files")

  detail <- aemo_register("DUDETAIL")
  detail <- aemo_in_force(detail, "duid", day)
  row <- match(df$duid, detail$duid)
  df$registeredcapacity <- detail$registeredcapacity[row]
  df$maxcapacity <- detail$maxcapacity[row]

  station <- aemo_register("STATION")
  df$stationname <- station$stationname[match(df$stationid, station$stationid)]
  who <- aemo_register("PARTICIPANT")
  df$participant <- who$name[match(df$participantid, who$participantid)]
  df$energy_source <- aemo_energy_source(df$duid, day)
  df$count_capacity <- aemo_count_capacity(df)
  attr(df, "aemo_files") <- files

  df <- aemo_columns(df, c(
    "duid", "stationname", "stationid", "regionid", "participantid",
    "participant", "dispatchtype", "dispatchsubtype", "schedule_type",
    "energy_source", "registeredcapacity", "maxcapacity", "count_capacity",
    "connectionpointid",
    "transmissionlossfactor", "distributionlossfactor", "start_date",
    "end_date"))
  new_aemo_tbl(aemo_arrange(df, "duid"),
               title = paste0("NEM units on ", format(day)))
}

#' Companies and the units they are registered for
#'
#' @inheritParams aemo_units
#'
#' @return An `aemo_tbl` data frame with one row per unit, sorted by company:
#'   `participantid`, `name`, `participantclassid`, `duid`, `stationname`,
#'   `stationid`, `regionid`, `dispatchtype`, `schedule_type` and
#'   `registeredcapacity`. A company is often a subsidiary, so one corporate
#'   group can have several names.
#'
#' @source AEMO, `PARTICIPANT` table and those in [aemo_units()], from
#'   <https://nemweb.com.au>.
#'
#' @family reference
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   p <- aemo_participants()
#'   p[grepl("AGL", p$name), c("name", "duid", "stationname")]
#' })
#' options(op)
#' }
aemo_participants <- function(as_of = NULL) {
  units <- aemo_units(as_of)
  who <- aemo_register("PARTICIPANT")
  units$name <- units$participant
  units$participantclassid <- who$participantclassid[
    match(units$participantid, who$participantid)]
  df <- as.data.frame(units)
  attr(df, "aemo_files") <- c(attr(who, "aemo_files"), attr(units, "aemo_source"))
  df <- aemo_columns(df, c(
    "participantid", "name", "participantclassid", "duid", "stationname",
    "stationid", "regionid", "dispatchtype", "schedule_type",
    "registeredcapacity"))
  day <- aemo_validate_day(as_of, "as_of")
  new_aemo_tbl(aemo_arrange(df, c("participantid", "duid")),
               title = paste0("NEM participants and their units on ", format(day)))
}

#' Check a day. `NULL` is today, on the market's clock.
#' @noRd
aemo_validate_day <- function(x, arg) {
  if (is.null(x)) return(aemo_today())
  as.Date(aemo_parse_time(x, arg), tz = AEMO_TIMEZONE)
}

#' The newest copy of a table that AEMO archives whole every month.
#' @noRd
aemo_register <- function(table) {
  latest <- aemo_mmsdm_latest(table)
  report <- switch(table,
    DUDETAILSUMMARY = , DUDETAIL = , DUALLOC = , GENUNITS = , STATION = ,
    PARTICIPANT = "PARTICIPANT_REGISTRATION",
    NETWORK_OUTAGEDETAIL = , NETWORK_SUBSTATIONDETAIL = ,
    NETWORK_EQUIPMENTDETAIL = ,
    NETWORK_OUTAGESTATUSCODE = "NETWORK",
    MARKET_PRICE_THRESHOLDS = "MARKET_CONFIG",
    cli::cli_abort("Internal error: unknown table {.val {table}}."))
  aemo_mmsdm_table(table, c(report, sub("^NETWORK_", "", table)), latest$files)
}

#' Records of `DUDETAILSUMMARY` in force on a day, one per unit.
#'
#' A record holds from its start date up to, but not including, its end date.
#' AEMO writes a year of 2199 or 2999 for "no end".
#' @noRd
aemo_register_on <- function(df, day) {
  files <- attr(df, "aemo_files")
  df$start_date <- as.Date(df$start_date, tz = AEMO_TIMEZONE)
  df$end_date <- as.Date(df$end_date, tz = AEMO_TIMEZONE)
  df$end_date[!is.na(df$end_date) & df$end_date >= as.Date("2100-01-01")] <- NA
  keep <- df$start_date <= day & (is.na(df$end_date) | df$end_date > day)
  df <- df[!is.na(keep) & keep, , drop = FALSE]
  if (nrow(df) == 0L) {
    cli::cli_abort(c(
      "AEMO's register has no units on {format(day)}.",
      "i" = "It starts in October 1998."
    ), class = "aemo_no_data", call = NULL)
  }
  df <- df[order(df$start_date), , drop = FALSE]
  df <- df[!duplicated(df$duid, fromLast = TRUE), , drop = FALSE]
  attr(df, "aemo_files") <- files
  df
}

#' The latest version of each record in force on a day.
#'
#' For tables with an effective date and a version. Later dates win, then
#' higher versions.
#' @noRd
aemo_in_force <- function(df, by, day) {
  when <- as.Date(df$effectivedate, tz = AEMO_TIMEZONE)
  df <- df[!is.na(when) & when <= day, , drop = FALSE]
  df <- df[order(df$effectivedate, df$versionno), , drop = FALSE]
  df[!duplicated(df[by], fromLast = TRUE), , drop = FALSE]
}

#' Which rows of the register to add up.
#'
#' `FALSE` for the reserve trader, whose entries stand for reserves that may
#' never exist; for links between regions; for machines of the Snowy scheme
#' that are also in the rows for `MURRAY`, `UPPTUMUT` and `TUMUT3`; and for all
#' but one of the entries that each carry the scheme's whole 3,756 MW.
#' @noRd
aemo_count_capacity <- function(df) {
  out <- !(df$participantid %in% "NEMRESTR") &
    !(df$duid %in% c("BLNKTAS", "BLNKVIC", "DLNKNSW", "DLNKQLD", "MLINKSA",
                     "MLINKVIC")) &
    !grepl("^(MURR[12]|TUMUT[123])-[0-9]+$", df$duid)
  whole <- which(df$participantid %in% "SNOWY" & df$registeredcapacity %in% 3756)
  out[whole[-1L]] <- FALSE
  out
}

#' Fuel or technology of each unit.
#'
#' A unit is made of one or more physical generators, and AEMO records the
#' energy source of each of those.
#' @noRd
aemo_energy_source <- function(duid, day) {
  link <- aemo_register("DUALLOC")
  last <- aemo_in_force(link, "duid", day)
  key <- function(x) paste(x$duid, as.numeric(x$effectivedate), x$versionno)
  link <- link[key(link) %in% key(last), , drop = FALSE]
  gen <- aemo_register("GENUNITS")
  # "Coal seam methane" is also written "Coal Seam Methane".
  usual <- names(sort(table(gen$co2e_energy_source), decreasing = TRUE))
  gen$co2e_energy_source <- usual[match(tolower(gen$co2e_energy_source),
                                        tolower(usual))]
  link$source <- gen$co2e_energy_source[match(link$gensetid, gen$gensetid)]
  link <- link[!is.na(link$source), , drop = FALSE]
  by_unit <- vapply(split(link$source, link$duid), function(x) {
    paste(sort(unique(x)), collapse = "; ")
  }, character(1))
  unname(by_unit[match(duid, names(by_unit))])
}
