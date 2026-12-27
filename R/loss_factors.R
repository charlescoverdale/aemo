# Marginal and distribution loss factors

#' Marginal loss factors
#'
#' The marginal loss factor (MLF) of each point where a generator, load or
#' distribution network joins the transmission network. AEMO multiplies the
#' regional price by it, so a unit with an MLF of 0.97 is paid 97 per cent of
#' the price.
#'
#' AEMO sets a factor for each point every year, from 1 July. New points and
#' corrections come during the year, so a point can have more than one row for
#' a year: use the last `effectivedate` on or before the day you need. The
#' first row for a point can have a date before the year began, if its factor
#' did not change on 1 July.
#'
#' With `duid`, factors come from AEMO's register of units, which goes back to
#' 1998-99. Without it you get every connection point, including those of
#' distribution networks, from 2015-16. For 2015-16 to 2019-20 the list is made
#' from the changes AEMO published each month from June 2015, so a point whose
#' factor has not changed since then is missing.
#'
#' @param year Financial years, such as `"2025-26"`. The default is the
#'   current one.
#' @param duid Units, such as `"ARWF1"`. The default is every connection
#'   point.
#'
#' @return An `aemo_tbl` data frame:
#'   \describe{
#'     \item{financial_year}{Year asked for, 1 July to 30 June.}
#'     \item{connectionpointid}{Connection point.}
#'     \item{duid}{Unit at that point, if it has one.}
#'     \item{regionid}{Region.}
#'     \item{mlf}{Marginal loss factor. For a unit that both uses and generates
#'       power and has two factors, the one for when it uses power.}
#'     \item{secondary_mlf}{The factor for when such a unit generates. Missing
#'       if `mlf` applies to both. Mostly batteries.}
#'     \item{effectivedate}{Date it took effect.}
#'   }
#'
#' @source AEMO, daily marginal loss factor reports (from 2020-21), and the
#'   `TRANSMISSIONLOSSFACTOR` and `DUDETAILSUMMARY` tables, from
#'   <https://nemweb.com.au>.
#'
#' @references
#' AEMO (2012). *Treatment of Loss Factors in the National Electricity
#' Market*. Sections 6.1 and 9.
#'
#' @family reference
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   # Ararat Wind Farm over the years
#'   aemo_mlf(c("2017-18", "2019-20", "2025-26"), duid = "ARWF1")
#' })
#' options(op)
#' }
aemo_mlf <- function(year = NULL, duid = NULL) {
  year <- aemo_validate_fy(year)
  duid <- aemo_validate_ids(duid, "duid")
  if (!is.null(duid)) {
    df <- aemo_unit_factors(year, c("transmissionlossfactor", "secondary_tlf"))
    aemo_check_known(duid, df$duid, "unit")
    df <- df[df$duid %in% duid, , drop = FALSE]
  } else {
    parts <- lapply(year, aemo_mlf_year)
    df <- do.call(rbind, parts)
    attr(df, "aemo_files") <- unlist(lapply(parts, attr, "aemo_files"))
  }
  names(df)[names(df) == "transmissionlossfactor"] <- "mlf"
  names(df)[names(df) == "secondary_tlf"] <- "secondary_mlf"
  df <- aemo_columns(df, c(
    "financial_year", "connectionpointid", "duid", "regionid", "mlf",
    "secondary_mlf", "effectivedate"))
  df <- df[order(df$financial_year, df$connectionpointid, df$effectivedate), ,
           drop = FALSE]
  new_aemo_tbl(aemo_arrange(df, "financial_year"),
               title = "NEM marginal loss factors")
}

#' Distribution loss factors of units
#'
#' The distribution loss factor (DLF) of each generating unit and scheduled
#' load. It is 1 for a unit on the transmission network. For one inside a
#' distribution network, AEMO multiplies its metered energy by the factor
#' before working out payment, so a generator with a DLF of 1.02 is credited
#' with 2 per cent more energy than it metered, and one with 0.95 with 5 per
#' cent less.
#'
#' Factors for ordinary customers are not on NEMweb. AEMO publishes them each
#' year as a document on its website.
#'
#' @inheritParams aemo_mlf
#' @param connection_point_id Connection points, such as `"SMTL3H"`. The
#'   default is all.
#' @param duid Units. The default is all.
#'
#' @return An `aemo_tbl` data frame with one row per unit, or more if its
#'   factor changed during the year: `financial_year`, `connectionpointid`,
#'   `duid`, `regionid`, `dlf` and `effectivedate`.
#'
#' @source AEMO, `DUDETAILSUMMARY` table, from <https://nemweb.com.au>.
#'
#' @references
#' AEMO (2012). *Treatment of Loss Factors in the National Electricity
#' Market*. Sections 6.1 and 9.
#'
#' @family reference
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   d <- aemo_dlf("2025-26")
#'   # Units that are credited with much less than they generate
#'   d[d$dlf < 0.95, ]
#' })
#' options(op)
#' }
aemo_dlf <- function(year = NULL, connection_point_id = NULL, duid = NULL) {
  year <- aemo_validate_fy(year)
  connection_point_id <- aemo_validate_ids(connection_point_id,
                                           "connection_point_id")
  duid <- aemo_validate_ids(duid, "duid")
  df <- aemo_unit_factors(year, "distributionlossfactor")
  aemo_check_known(connection_point_id, df$connectionpointid, "connection point")
  aemo_check_known(duid, df$duid, "unit")
  if (!is.null(connection_point_id)) {
    df <- df[df$connectionpointid %in% connection_point_id, , drop = FALSE]
  }
  if (!is.null(duid)) df <- df[df$duid %in% duid, , drop = FALSE]
  names(df)[names(df) == "distributionlossfactor"] <- "dlf"
  df <- aemo_columns(df, c("financial_year", "connectionpointid", "duid",
                           "regionid", "dlf", "effectivedate"))
  df <- df[order(df$financial_year, df$connectionpointid, df$effectivedate), ,
           drop = FALSE]
  new_aemo_tbl(aemo_arrange(df, "financial_year"),
               title = "NEM distribution loss factors")
}

#' Loss factors of units, from the register.
#'
#' A unit gets a new record when anything about it changes, so records that
#' follow on with the same factor are put together.
#' @noRd
aemo_unit_factors <- function(year, what) {
  all <- aemo_register("DUDETAILSUMMARY")
  files <- attr(all, "aemo_files")
  all$start_date <- as.Date(all$start_date, tz = AEMO_TIMEZONE)
  all$end_date <- as.Date(all$end_date, tz = AEMO_TIMEZONE)
  all <- all[order(all$duid, all$start_date), , drop = FALSE]
  parts <- lapply(year, function(fy) {
    span <- aemo_fy_span(fy)
    # Some records end on the day they start, replaced before they counted.
    x <- all[all$start_date < span[2L] & all$end_date > span[1L] &
               all$end_date > all$start_date, , drop = FALSE]
    if (nrow(x) == 0L) aemo_abort_year(fy, "1998-99")
    value <- do.call(paste, x[c("duid", "connectionpointid", what)])
    x <- x[value != c("", value[-length(value)]), , drop = FALSE]
    x$financial_year <- fy
    x$effectivedate <- x$start_date
    x
  })
  df <- do.call(rbind, parts)
  attr(df, "aemo_files") <- files
  df
}

#' Marginal loss factors of every connection point in one financial year.
#'
#' From October 2020 AEMO has put out a file every day with this year's and
#' last year's factors. Before that there are only monthly files of what
#' changed, and the factors for a year are in the file for the June before.
#' @noRd
aemo_mlf_year <- function(fy) {
  span <- aemo_fy_span(fy)
  if (span[1L] >= as.Date("2020-07-01")) {
    files <- aemo_list_dir("/Reports/Current/Marginal_Loss_Factors/")
    files$day <- as.Date(aemo_file_timestamp(files$name), tz = AEMO_TIMEZONE)
    files <- files[!is.na(files$day) & files$day < span[2L], , drop = FALSE]
    if (nrow(files) == 0L || max(files$day) < span[1L]) {
      aemo_abort_year(fy, "2015-16")
    }
    url <- files$url[which.max(files$day)]
    df <- aemo_types(aemo_read_zip(aemo_download_cached(url), c("DAILY", "MLF")))
  } else if (span[1L] >= as.Date("2015-07-01")) {
    months <- seq(aemo_month_start(span[1L] - 1), aemo_month_start(span[2L] - 1),
                  by = "month")
    files <- lapply(months, function(m) {
      aemo_mmsdm_files("TRANSMISSIONLOSSFACTOR", m)
    })
    # The first file has the factors for the year. Later ones have changes, and
    # months with none (December 2015, July 2016, April 2017) have no file.
    if (nrow(files[[1L]]) == 0L) {
      cli::cli_abort(c(
        "AEMO's archive has no loss factor file for {format(months[1L], '%B %Y')}.",
        "i" = "Use {.arg duid}, which reads another table."
      ), class = "aemo_no_data", call = NULL)
    }
    df <- aemo_mmsdm_table("TRANSMISSIONLOSSFACTOR",
                           c("MARKET_CONFIG", "TRANSMISSIONLOSSFACTOR"),
                           do.call(rbind, files))
    url <- attr(df, "aemo_files")
    # The monthly files do not say which unit is at a connection point.
    units <- aemo_unit_factors(fy, "transmissionlossfactor")
    df$duid <- units$duid[match(df$connectionpointid, units$connectionpointid)]
  } else {
    aemo_abort_year(fy, "2015-16")
  }
  df$effectivedate <- as.Date(df$effectivedate, tz = AEMO_TIMEZONE)
  df <- df[!is.na(df$effectivedate) & df$effectivedate < span[2L], , drop = FALSE]
  df <- df[order(df$connectionpointid, df$effectivedate, df$versionno), , drop = FALSE]
  df <- df[!duplicated(df[c("connectionpointid", "effectivedate")],
                       fromLast = TRUE), , drop = FALSE]
  # What took effect in the year, and what was in force as it began.
  opening <- df$effectivedate <= span[1L]
  opening[opening] <- !duplicated(df$connectionpointid[opening], fromLast = TRUE)
  df <- df[opening | df$effectivedate > span[1L], , drop = FALSE]
  df$financial_year <- fy
  df <- df[c("financial_year", "connectionpointid", "duid", "regionid",
             "transmissionlossfactor", "secondary_tlf", "effectivedate")]
  attr(df, "aemo_files") <- url
  df
}

#' @noRd
aemo_abort_year <- function(fy, first) {
  hint <- if (aemo_fy_span(fy)[1L] > aemo_today()) {
    "AEMO publishes a year's factors in the months before it begins."
  } else if (first == "2015-16") {
    "They start in 2015-16, or in 1998-99 if you give {.arg duid}."
  } else {
    "They start in {first}."
  }
  cli::cli_abort(c("AEMO has no loss factors for {.val {fy}}.", "i" = hint),
                 class = "aemo_no_data", call = NULL)
}

#' Check financial years. `NULL` is the current one, on the market's clock.
#' @noRd
aemo_validate_fy <- function(year) {
  if (is.null(year)) return(aemo_fy_label(aemo_today()))
  ok <- is.character(year) && length(year) > 0L && !anyNA(year) &&
    all(grepl("^[0-9]{4}-[0-9]{2}$", year)) &&
    all((as.integer(substr(year, 1L, 4L)) + 1L) %% 100L ==
          as.integer(substr(year, 6L, 7L)))
  if (!ok) {
    cli::cli_abort("{.arg year} must be financial years such as {.val 2025-26}.",
                   class = "aemo_bad_argument", call = NULL)
  }
  unique(year)
}

#' First day of a financial year and of the one after.
#' @noRd
aemo_fy_span <- function(fy) {
  y <- as.integer(substr(fy, 1L, 4L))
  as.Date(sprintf("%d-07-01", c(y, y + 1L)))
}

#' Financial year of a date: 2025-26 runs from 1 July 2025 to 30 June 2026.
#' @noRd
aemo_fy_label <- function(d) {
  y <- as.integer(format(d, "%Y")) - (as.integer(format(d, "%m")) < 7L)
  sprintf("%d-%02d", y, (y + 1L) %% 100L)
}
