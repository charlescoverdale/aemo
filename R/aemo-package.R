#' aemo: Download Australian Energy Market Operator Data
#'
#' Reads files that the Australian Energy Market Operator (AEMO) publishes on
#' NEMweb, its website for data files, into data frames. They cover the National
#' Electricity Market (NEM): the eastern states, South Australia and Tasmania.
#'
#' @section Functions:
#' - [aemo_price()]: prices of energy and of frequency control services.
#' - [aemo_demand()]: demand in each region.
#' - [aemo_dispatch_units()]: output of each generating unit.
#' - [aemo_interconnector()]: flows between regions.
#' - [aemo_units()]: AEMO's register of units.
#' - [aemo_clear_cache()]: delete saved files.
#'
#' @section Times:
#' All times are market time: UTC+10 all year, with no daylight saving. An
#' interval has the time it ends. See `vignette("timestamps", package = "aemo")`.
#'
#' @section Options:
#' Set these with [options()].
#' - `aemo.max_download_mb`: a request that needs a larger download than this
#'   stops before it starts. The default is 500.
#' - `aemo.throttle_delay`: seconds between requests to NEMweb. The default is 1.
#' - `aemo.cache_dir`: the folder for downloaded files. The default is
#'   `tools::R_user_dir("aemo", "cache")`.
#' - `aemo.base_url`: the address of a copy of NEMweb, if you have one.
#'
#' @section Data source:
#' AEMO publishes the files on [NEMweb](https://nemweb.com.au/Reports/Current/),
#' under its
#' [copyright permissions](https://www.aemo.com.au/privacy-and-legal-notices/copyright-permissions).
#' Anyone may use them for any purpose if they attribute them accurately to AEMO as
#' their author. This package is not made or endorsed by AEMO.
#'
#' @importFrom rlang abort
#' @keywords internal
"_PACKAGE"
