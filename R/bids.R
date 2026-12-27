#' Offers from generators, batteries and loads
#'
#' What each unit offered to sell or buy, at which prices, for energy and for
#' each FCAS market.
#'
#' @section How an offer works:
#' A unit offers its capacity in ten price bands. The ten prices are fixed at
#' 12:30 on the day before and hold for the whole market day, which runs from
#' 04:00 to 04:00. The amount offered in each band is set for every
#' five-minute interval and can be changed by a rebid until shortly before
#' dispatch.
#'
#' AEMO publishes the two parts in separate tables, the morning after:
#' \describe{
#'   \item{`resolution = "day"`}{`BIDDAYOFFER_D`: one row per unit, market and
#'     day, with the prices. The row is the offer in force when the market day
#'     began, so `offerdate`, `entrytype` and `rebidexplanation` do not cover
#'     rebids made later in the day.}
#'   \item{`resolution = "period"`}{`BIDPEROFFER_D`: one row per interval,
#'     with the amounts in the offer that was used. `offerdate` shows when it
#'     was made.}
#'   \item{`resolution = "joined"`}{The amounts with the prices beside them.}
#' }
#' Every version of every offer, with the reasons for rebids, is in the folder
#' `/Reports/Current/Next_Day_Offer_Energy_SPARSE/`. Read it with
#' [aemo_read_nemweb()].
#'
#' @section What AEMO keeps:
#' About 60 days of daily files of 9 MB, and a monthly file of the prices
#' (about 2 MB) and of the amounts (about 190 MB). **The monthly archive has
#' neither table from March 2021 to July 2024.**
#'
#' @inheritParams aemo_price
#' @param duid One or more dispatchable unit identifiers, such as `"BW01"`.
#'   See [aemo_units()].
#' @param start,end Start and end of the period, in market time. With
#'   `resolution = "day"` you get every market day that the period touches,
#'   so `start = "2026-11-15 04:00", end = "2026-11-16 04:00"` is one day and
#'   `start = "2026-11-15"` also brings in the market day of the 14th.
#' @param resolution `"day"` (default), `"period"` or `"joined"`. See **How an
#'   offer works**.
#' @param allow_large Logical. `TRUE` lifts the limit on the size of a
#'   download (option `aemo.max_download_mb`, 500 by default) for this call.
#'
#' @return An `aemo_tbl` data frame with:
#'   \describe{
#'     \item{settlementdate}{The market day, as a date.}
#'     \item{interval_datetime}{End of the interval, except for `"day"`.}
#'     \item{duid, bidtype, direction}{The unit; the market, `"ENERGY"` or an
#'       FCAS service such as `"RAISE6SEC"`; and whether the offer is to
#'       generate (`"GEN"`), to consume (`"LOAD"`) or both
#'       (`"BIDIRECTIONAL"`). Blank in files from before 2024.}
#'     \item{offerdate}{When the offer was made.}
#'     \item{priceband1 to priceband10}{Prices, AUD per MWh for energy and
#'       AUD per MW per hour for FCAS. `"day"` and `"joined"`.}
#'     \item{bandavail1 to bandavail10}{MW offered in each band. `"period"`
#'       and `"joined"`.}
#'     \item{maxavail}{The most the unit offers in the interval, in MW. The
#'       amounts in the bands can add up to more. `"period"` and `"joined"`.}
#'   }
#'   `"day"` also has `participantid`, `entrytype` (`"DAILY"` if made before
#'   12:30 on the day before, otherwise `"REBID"`), `rebidexplanation`,
#'   `dailyenergyconstraint`, `minimumload` and the fast-start times `t1` to
#'   `t4`. `"period"` and `"joined"` also have `fixedload`, `rocup` and
#'   `rocdown` (ramp rates in MW per minute), `pasaavailability`, and for FCAS
#'   `enablementmin`, `enablementmax`, `lowbreakpoint` and `highbreakpoint`.
#'
#' @source AEMO, `BIDDAYOFFER_D` and `BIDPEROFFER_D` tables, from
#'   <https://nemweb.com.au>.
#'
#' @family dispatch
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   # The latest full market day (a 9 MB download)
#'   day <- Sys.Date() - 2
#'   b <- aemo_bids("BW01", paste(day, "04:00"), paste(day + 1, "04:00"))
#'   b[b$bidtype == "ENERGY", c("settlementdate", "priceband1", "priceband10")]
#' })
#' options(op)
#' }
aemo_bids <- function(duid, start, end,
                      resolution = c("day", "period", "joined"),
                      allow_large = FALSE) {
  if (missing(duid)) duid <- NULL
  duid <- aemo_validate_ids(duid, "duid", required = TRUE)
  resolution <- match.arg(resolution)
  aemo_validate_flag(allow_large, "allow_large")
  when <- aemo_validate_period(start, end)
  if (allow_large) {
    old <- options(aemo.max_download_mb = Inf)
    on.exit(options(old), add = TRUE)
  }

  ids <- c("duid", "bidtype", "direction")
  prices <- paste0("priceband", 1:10)
  amounts <- paste0("bandavail", 1:10)
  if (resolution != "period") {
    day <- aemo_bid_table("bid_day", when, duid)
    day <- aemo_dedupe(day, c("settlementdate", ids))
  }
  if (resolution == "day") {
    df <- aemo_columns(day, c("settlementdate", ids, "participantid",
                              "offerdate", "entrytype", prices,
                              "dailyenergyconstraint", "minimumload",
                              "t1", "t2", "t3", "t4", "rebidexplanation"))
    df <- aemo_arrange(df, c("settlementdate", ids))
  } else {
    df <- aemo_bid_table("bid_period", when, duid)
    df <- aemo_dedupe(df, c("interval_datetime", ids))
    if (resolution == "joined") {
      key <- function(x) do.call(paste, c(x[c("settlementdate", ids)], sep = "\r"))
      row <- match(key(df), key(day))
      files <- c(attr(df, "aemo_files"), attr(day, "aemo_files"))
      for (nm in prices) df[[nm]] <- day[[nm]][row]
      attr(df, "aemo_files") <- unique(files)
    }
    df <- aemo_columns(df, c("settlementdate", "interval_datetime", ids,
                             "offerdate", "maxavail",
                             if (resolution == "joined") prices, amounts,
                             "fixedload", "rocup", "rocdown",
                             "pasaavailability", "enablementmin",
                             "enablementmax", "lowbreakpoint",
                             "highbreakpoint"))
    df <- aemo_arrange(df, c("interval_datetime", ids))
    front <- c("settlementdate", "interval_datetime")
    files <- attr(df, "aemo_files")
    df <- df[, c(front, setdiff(names(df), front)), drop = FALSE]
    attr(df, "aemo_files") <- files
  }
  aemo_check_known(duid, df$duid, "unit")
  new_aemo_tbl(df, title = paste0("Offers (", resolution, "), ",
                                  aemo_list_some(duid)))
}

#' @noRd
aemo_bid_table <- function(name, when, duid) {
  df <- aemo_fetch(name, when$start, when$end, contains = duid)
  df <- aemo_keep(df, "duid", duid)
  df$settlementdate <- as.Date(df$settlementdate, tz = AEMO_TIMEZONE)
  if (is.null(df$direction)) df$direction <- rep(NA_character_, nrow(df))
  df
}
