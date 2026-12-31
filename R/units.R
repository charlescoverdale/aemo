# AEMO's register of units. AEMO archives each of these tables whole every month.
AEMO_REGISTER <- list(
  DUDETAILSUMMARY = list(
    times = c("start_date", "end_date"),
    text = c("duid", "stationid", "regionid", "participantid", "dispatchtype", "dispatchsubtype",
             "schedule_type", "connectionpointid"),
    numbers = c("transmissionlossfactor", "distributionlossfactor")),
  DUDETAIL = list(
    times = "effectivedate", text = "duid",
    numbers = c("versionno", "registeredcapacity", "maxcapacity")),
  DUALLOC = list(
    times = "effectivedate", text = c("duid", "gensetid"), numbers = "versionno"),
  GENUNITS = list(text = c("gensetid", "co2e_energy_source")),
  STATION = list(text = c("stationid", "stationname")),
  PARTICIPANT = list(text = c("participantid", "name"))
)

#' Generating units, batteries and loads
#'
#' AEMO's register of the units in the National Electricity Market (NEM): where
#' each one is, who runs it, what it burns and how big it is.
#'
#' @section Where the list comes from:
#' It is AEMO's own register, from the newest month in its monthly archive on
#' NEMweb. Nothing is stored in this package. A month usually appears there by the
#' middle of the next one, so the list is a few weeks old, and units registered
#' since are missing. Printing the table shows which month it is from. If that is
#' more than three months ago, there is a warning.
#'
#' @section Dates:
#' AEMO starts a new record for a unit whenever a detail changes, such as its loss
#' factor every 1 July. You get the record in force on `as_of`, so each unit has
#' one row. Units that had closed by then are left out: to study Hazelwood, ask
#' for a date before it closed. The register starts on
#' 25 October 1998.
#'
#' AEMO keeps only the newest names of stations and companies, and only the newest
#' energy source, so those are today's even for an old date.
#'
#' @section Adding up capacity:
#' Not every row is a power station of its own. The register has entries of 3,000
#' MW each for reserves that AEMO may contract (`RT_VIC1`, `DG_VIC1` and so on),
#' and it lists the Snowy scheme's Murray and Tumut stations both whole and
#' machine by machine. Until September 2001 each large Snowy station has the
#' capacity of the whole scheme, 3,756 MW. The links Basslink (until June 2026),
#' Murraylink and Directlink were listed as generators.
#'
#' Past dates have more stations that are there twice: Shoalhaven until 2003,
#' Blowering until 2010, Guthega until 2011, Valley Power from 2006 to 2015, and in
#' Tasmania Gordon, Trevallyn, Poatina, Tungatinah, Catagunya and Lemonthyme from
#' 2005 to 2009 or 2010.
#'
#' It also lists as generators the connections through which a power station draws
#' its own supply, nearly all of them with 25 MW: `LIDDNL1` is still there though
#' Liddell has closed. AEMO's reports on loss factors call them "PS Load". One
#' "generator" is a pump (`SNOWYGJP`, once `SNWYGJP2`), and `SNUG2`, `SNUG3` and
#' `SNUG4` are part of the capacity of `SNUG1`.
#'
#' `count_capacity` is `FALSE` for all of these. For the capacity of generators, add up
#' the rows where it is `TRUE` and `dispatchtype` is `"GENERATOR"`: no station is in that
#' total twice. Do not add the batteries to it for a day from July to December 2024. AEMO
#' was moving them from `"GENERATOR"` to `"BIDIRECTIONAL"`, and many are there as both.
#'
#' @param as_of A date. `NULL` (default) is today.
#'
#' @return A data frame with one row for each unit.
#'   \describe{
#'     \item{duid}{Dispatchable unit identifier.}
#'     \item{stationname, stationid}{Power station.}
#'     \item{regionid}{Region.}
#'     \item{participantid, participant}{Code and name of the company registered
#'       for the unit. It is often a subsidiary, so adding up by this name does
#'       not give totals by corporate group.}
#'     \item{dispatchtype}{`"GENERATOR"`, `"LOAD"` or `"BIDIRECTIONAL"`
#'       (batteries).}
#'     \item{dispatchsubtype}{`"WDR"` for wholesale demand response, which AEMO
#'       treats as a load. Otherwise `NA`.}
#'     \item{schedule_type}{`"SCHEDULED"`, `"SEMI-SCHEDULED"` (large wind and
#'       solar) or `"NON-SCHEDULED"`.}
#'     \item{energy_source}{Fuel or technology, as AEMO records it for its
#'       emissions factors. More than one is separated by a semicolon. `NA` where
#'       AEMO gives none, as for most loads.}
#'     \item{registeredcapacity, maxcapacity}{MW.}
#'     \item{count_capacity}{Whether to count the row in a total: see above.}
#'     \item{connectionpointid}{Where the unit joins the network.}
#'     \item{transmissionlossfactor, distributionlossfactor}{What the unit's
#'       output is multiplied by to allow for losses in the network.}
#'     \item{start_date, end_date}{Dates of this record, not of the unit's life.
#'       `end_date` is `NA` when the record is still open.}
#'   }
#'
#' @source AEMO, tables `DUDETAILSUMMARY`, `DUDETAIL`, `DUALLOC`, `GENUNITS`,
#'   `STATION` and `PARTICIPANT`, from
#'   <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/>.
#'
#' @export
#' @examplesIf interactive()
#' u <- aemo_units()
#' gen <- u[u$dispatchtype == "GENERATOR" & u$count_capacity, ]
#' tapply(gen$registeredcapacity, gen[c("energy_source", "regionid")], sum)
#'
#' # Before Liddell closed
#' old <- aemo_units("2022-01-01")
#' old[old$stationid == "LIDDELL", c("duid", "stationname", "maxcapacity")]
aemo_units <- function(as_of = NULL) {
  today <- aemo_day(aemo_now())
  day <- if (is.null(as_of)) today else aemo_day(aemo_check_time(as_of, "as_of"))
  if (day > today) aemo_bad("{.arg as_of} must not be in the future.")
  if (day < as.Date("1998-10-25")) {
    aemo_bad("{.arg as_of} is before 25 October 1998, when AEMO's register starts.")
  }
  register <- aemo_read_register(today)
  tables <- register$tables

  df <- aemo_records_on(tables$DUDETAILSUMMARY, day)
  detail <- aemo_latest_version(tables$DUDETAIL, day)
  row <- match(df$duid, detail$duid)
  df$registeredcapacity <- detail$registeredcapacity[row]
  df$maxcapacity <- detail$maxcapacity[row]
  df$stationname <- tables$STATION$stationname[match(df$stationid, tables$STATION$stationid)]
  df$participant <- tables$PARTICIPANT$name[match(df$participantid, tables$PARTICIPANT$participantid)]
  df$energy_source <- aemo_energy_source(df$duid, tables$DUALLOC, tables$GENUNITS, day)
  df$count_capacity <- aemo_count_capacity(df)

  df <- aemo_sort(df[c(
    "duid", "stationname", "stationid", "regionid", "participantid", "participant",
    "dispatchtype", "dispatchsubtype", "schedule_type", "energy_source", "registeredcapacity",
    "maxcapacity", "count_capacity", "connectionpointid", "transmissionlossfactor",
    "distributionlossfactor", "start_date", "end_date")], "duid")
  new_aemo_tbl(df, sprintf("NEM units on %s, from AEMO's register for %s", format(day),
                           format(register$month, "%Y-%m")), register$files)
}

# All six tables, from the newest month that has them all.
aemo_read_register <- function(today) {
  month <- aemo_month_start(today)
  for (back in 1:12) {
    month <- aemo_month_start(month - 1)
    files <- lapply(names(AEMO_REGISTER), aemo_month_files, month = month)
    if (!any(vapply(files, is.null, logical(1)))) break
    if (back == 12L) {
      aemo_changed("AEMO's register of units is not in the last 12 months of its archive.")
    }
  }
  if (back > 3L) {
    cli::cli_warn("The newest register of units on NEMweb is for {format(month, '%Y-%m')}.",
                  class = "aemo_old_register", call = NULL)
  }
  names(files) <- names(AEMO_REGISTER)
  aemo_check_size(do.call(rbind, files))
  tables <- lapply(names(files), function(table) {
    parts <- lapply(seq_len(nrow(files[[table]])), function(i) {
      path <- aemo_download(files[[table]]$url[i], files[[table]]$modified[i])
      aemo_read_zip(path, c("PARTICIPANT_REGISTRATION", table), AEMO_REGISTER[[table]])
    })
    df <- do.call(rbind, parts)
    if (is.null(df) || nrow(df) == 0L) {
      aemo_changed("AEMO's register for {format(month, '%Y-%m')} has an empty table, {.val {table}}.")
    }
    df
  })
  names(tables) <- names(files)
  list(tables = tables, month = month, files = unlist(lapply(files, `[[`, "url"), use.names = FALSE))
}

# Records in force on a day, one for each unit. A record holds from its start
# date up to, but not including, its end date. AEMO writes a year of 2199 or 2999
# for "no end".
aemo_records_on <- function(df, day) {
  df$start_date <- aemo_day(df$start_date)
  df$end_date <- aemo_day(df$end_date)
  df$end_date[!is.na(df$end_date) & df$end_date >= as.Date("2100-01-01")] <- NA
  keep <- df$start_date <= day & (is.na(df$end_date) | df$end_date > day)
  df <- df[keep %in% TRUE, , drop = FALSE]
  if (nrow(df) == 0L) {
    cli::cli_abort("AEMO's register has no units on {format(day)}.", class = "aemo_no_data", call = NULL)
  }
  df <- df[order(df$start_date), , drop = FALSE]
  df[!duplicated(df$duid, fromLast = TRUE), , drop = FALSE]
}

# The newest version of each unit's record on a day. Later dates win, then higher
# version numbers.
aemo_latest_version <- function(df, day) {
  df <- df[aemo_day(df$effectivedate) <= day, , drop = FALSE]
  df <- df[order(df$effectivedate, df$versionno), , drop = FALSE]
  df[!duplicated(df$duid, fromLast = TRUE), , drop = FALSE]
}

# FALSE for reserves that AEMO may contract, for links between regions, for a pump
# (under two codes), for the connections that supply a power station's own load, and
# for whatever is in the capacity of another row. The connections have a code that
# ends in NL and perhaps a digit, but for three in Tasmania. AEMO's report on loss
# factors for 2018-19 describes them, such as "Liddell 330 PS Load". They have no
# output readings.
aemo_count_capacity <- function(df) {
  out <- !(df$participantid %in% "NEMRESTR") &
    !(df$duid %in% c("BLNKTAS", "BLNKVIC", "DLNKNSW", "DLNKQLD", "MLINKSA", "MLINKVIC")) &
    !grepl("^(MURR[12]|TUMUT[123])-[0-9]+$", df$duid) &
    !(df$dispatchtype %in% "GENERATOR" & df$schedule_type %in% "NON-SCHEDULED" &
        grepl("NL[0-9]?$", df$duid)) &
    !(df$duid %in% c("GOVILLB1", "WYA252B1", "WYB252B1", "SNOWYGJP", "SNWYGJP2")) &
    !(df$duid %in% AEMO_PART_OF_ANOTHER)
  # Valley Power was there as VPGS1 to VPGS6 alone, then with a row for all six.
  out[df$duid %in% "VPGS" & "VPGS1" %in% df$duid] <- FALSE
  # Blowering had two codes for three months of 2001.
  out[df$duid %in% "SNOWY6" & "BLOWERNG" %in% df$duid] <- FALSE
  # Until September 2001 several rows each have the 3,756 MW of the whole Snowy
  # scheme, which includes the 80 MW of Blowering.
  whole <- which(df$participantid %in% "SNOWY" & df$registeredcapacity %in% 3756)
  out[whole[-1L]] <- FALSE
  if (length(whole)) out[df$duid %in% c("SNOWY6", "BLOWERNG")] <- FALSE
  out
}

# Machines, and second codes, of stations whose capacity is all in another row that is
# there on every day they are. Found by going through every record since 1998 of units
# that share a station, a name or a connection point. Two that look alike are not here:
# CATAGUN1 and MEADOWB2, diesels brought to two Tasmanian stations for the autumn of 2016.
AEMO_PART_OF_ANOTHER <- c(
  "SNUG2", "SNUG3", "SNUG4",                    # SNUG1, 63 MW
  "SHGEN2",                                     # SHGEN, 240
  "BLOWER",                                     # SNOWY6, then BLOWERNG, 80
  "GUTH-1", "GUTH-2",                           # GUTHEGA, 60, or the whole Snowy scheme
  "GORDON1", "GORDON2", "GORDON3",              # GORDON, 432
  "TREV_1", "TREV_2", "TREV_3", "TREV_4",       # TREVALLN, 80, then 93
  "POATINA1", "POATINA2",                       # POAT110, 100
  "TUNGA_3", "TUNGA_4",                         # TUNGATIN, 125
  "CATA_1", "CATA_2",                           # LI_WY_CA, 170
  "LEMONTME"                                    # LEM_WIL, 82
)

# A unit is made of one or more generators, and AEMO records the energy source of
# each of those.
aemo_energy_source <- function(duid, link, gen, day) {
  key <- function(x) paste(x$duid, as.numeric(x$effectivedate), x$versionno)
  link <- link[key(link) %in% key(aemo_latest_version(link, day)), , drop = FALSE]
  # "Coal seam methane" is also written "Coal Seam Methane".
  usual <- names(sort(table(gen$co2e_energy_source), decreasing = TRUE))
  gen$co2e_energy_source <- usual[match(tolower(gen$co2e_energy_source), tolower(usual))]
  link$source <- gen$co2e_energy_source[match(link$gensetid, gen$gensetid)]
  link <- link[!is.na(link$source), , drop = FALSE]
  by_unit <- vapply(split(link$source, link$duid), function(x) {
    paste(sort(unique(x), method = "radix"), collapse = "; ")
  }, character(1))
  unname(by_unit[match(duid, names(by_unit))])
}
