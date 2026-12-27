#' aemo: Australian Energy Market Operator Data
#'
#' Reads the public files of the Australian Energy Market Operator (AEMO) on
#' the National Electricity Market (NEM) and the east coast gas markets into
#' data frames.
#'
#' @section Functions:
#' - Prices and demand: [aemo_price()], [aemo_fcas()], [aemo_demand()],
#'   [aemo_rooftop_pv()].
#' - Dispatch: [aemo_dispatch_units()], [aemo_interconnector()],
#'   [aemo_constraints()].
#' - Bids and forecasts: [aemo_bids()], [aemo_predispatch()], [aemo_pasa()].
#' - Reference: [aemo_units()], [aemo_participants()], [aemo_regions()],
#'   [aemo_interconnectors()], [aemo_mlf()], [aemo_dlf()],
#'   [aemo_price_caps()].
#' - Settlement, outages and notices: [aemo_settlement()], [aemo_outages()],
#'   [aemo_market_notices()].
#' - Gas: [aemo_gas()].
#' - Any other file: [aemo_nemweb_ls()], [aemo_nemweb_download()],
#'   [aemo_read_nemweb()].
#' - Settings: [aemo_cache_info()], [aemo_clear_cache()], [aemo_throttle()].
#'
#' @section Times:
#' All times are market time: UTC+10 all year, with no daylight saving. An
#' interval is named by the time it ends. See `vignette("timestamps")`.
#'
#' @section Options:
#' - `aemo.cache_dir`: folder for downloaded files.
#' - `aemo.max_download_mb`: the largest download a request may make without
#'   stopping to ask you to shorten it. The default is 500.
#' - `aemo.throttle_delay`: seconds between requests, set by [aemo_throttle()].
#'
#' @section Data source:
#' AEMO publishes the files on NEMweb, <https://nemweb.com.au/Reports/Current/>, under its
#' [copyright permissions](https://www.aemo.com.au/privacy-and-legal-notices/copyright-permissions).
#' This package is not made or endorsed by AEMO.
#'
#' @keywords internal
#' @concept AEMO
#' @concept NEM
#' @concept electricity market
#' @concept wholesale electricity
"_PACKAGE"
