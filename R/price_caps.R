# Price caps, floors and the cumulative price threshold

#' Market price cap, floor and cumulative price threshold
#'
#' The limits on NEM prices for each financial year from 2008-09, taken from
#' AEMO's own register. The table comes with the package, so this needs no
#' download.
#'
#' Prices normally stay between the market price floor and the market price
#' cap. If the prices of the last seven days in a region add up to more than
#' the cumulative price threshold, AEMO applies the administered cap and floor
#' there instead. Since 1 October 2021 the sum is over 2,016 five-minute
#' prices. Before, it was over 336 half-hour prices, which is why the threshold
#' rose sixfold on that day while the market price cap stayed the same.
#'
#' The administered cap has been the same in every region since 25 May 2008. It
#' rose from AUD 300 to AUD 600 on 1 December 2022.
#'
#' @return An `aemo_tbl` data frame with one row for each period in which
#'   nothing changed. 2021-22 and 2022-23 have two rows. The columns are
#'   `year` (financial year, `"2025-26"`), `effective_from`, `effective_to`
#'   (the last day), `market_price_cap_aud_per_mwh`,
#'   `market_price_floor_aud_per_mwh`, `cumulative_price_threshold_aud`,
#'   `administered_price_cap_aud_per_mwh` and
#'   `administered_price_floor_aud_per_mwh`.
#'
#' @source AEMO, `MARKET_PRICE_THRESHOLDS` and `REGIONAPCINTERVALS` tables,
#'   from <https://nemweb.com.au>. The start of the AUD 300 administered cap is
#'   from the [AEMC's 2008 determination](https://www.aemc.gov.au/markets-reviews-advice/determination-of-schedule-for-the-administered-pri).
#'   AEMO's [guide to administered pricing](https://www.aemo.com.au/-/media/files/electricity/nem/security_and_reliability/dispatch/policy_and_process/guide-to-administered-pricing.pdf)
#'   explains how the threshold works.
#'
#' @family reference
#' @export
#' @examples
#' caps <- aemo_price_caps()
#' tail(caps[, c("year", "market_price_cap_aud_per_mwh",
#'               "cumulative_price_threshold_aud")], 5)
#'
#' # The cap on a given day
#' day <- as.Date("2022-06-14")
#' caps[caps$effective_from <= day & caps$effective_to >= day, ]
aemo_price_caps <- function() {
  file <- system.file("extdata", "price_caps.csv", package = "aemo", mustWork = TRUE)
  df <- utils::read.csv(file, stringsAsFactors = FALSE)
  df$effective_from <- as.Date(df$effective_from)
  df$effective_to <- as.Date(df$effective_to)
  new_aemo_tbl(df, title = "NEM market price caps, floors and cumulative price threshold",
               retrieved = NULL)
}
