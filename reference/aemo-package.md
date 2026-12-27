# aemo: Australian Energy Market Operator Data

Reads the public files of the Australian Energy Market Operator (AEMO)
on the National Electricity Market (NEM) and the east coast gas markets
into data frames.

## Functions

- Prices and demand:
  [`aemo_price()`](https://charlescoverdale.github.io/aemo/reference/aemo_price.md),
  [`aemo_fcas()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas.md),
  [`aemo_demand()`](https://charlescoverdale.github.io/aemo/reference/aemo_demand.md),
  [`aemo_rooftop_pv()`](https://charlescoverdale.github.io/aemo/reference/aemo_rooftop_pv.md).

- Dispatch:
  [`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md),
  [`aemo_interconnector()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnector.md),
  [`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md).

- Bids and forecasts:
  [`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md),
  [`aemo_predispatch()`](https://charlescoverdale.github.io/aemo/reference/aemo_predispatch.md),
  [`aemo_pasa()`](https://charlescoverdale.github.io/aemo/reference/aemo_pasa.md).

- Reference:
  [`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md),
  [`aemo_participants()`](https://charlescoverdale.github.io/aemo/reference/aemo_participants.md),
  [`aemo_regions()`](https://charlescoverdale.github.io/aemo/reference/aemo_regions.md),
  [`aemo_interconnectors()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnectors.md),
  [`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md),
  [`aemo_dlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_dlf.md),
  [`aemo_price_caps()`](https://charlescoverdale.github.io/aemo/reference/aemo_price_caps.md).

- Settlement, outages and notices:
  [`aemo_settlement()`](https://charlescoverdale.github.io/aemo/reference/aemo_settlement.md),
  [`aemo_outages()`](https://charlescoverdale.github.io/aemo/reference/aemo_outages.md),
  [`aemo_market_notices()`](https://charlescoverdale.github.io/aemo/reference/aemo_market_notices.md).

- Gas:
  [`aemo_gas()`](https://charlescoverdale.github.io/aemo/reference/aemo_gas.md).

- Any other file:
  [`aemo_nemweb_ls()`](https://charlescoverdale.github.io/aemo/reference/aemo_nemweb_ls.md),
  [`aemo_nemweb_download()`](https://charlescoverdale.github.io/aemo/reference/aemo_nemweb_download.md),
  [`aemo_read_nemweb()`](https://charlescoverdale.github.io/aemo/reference/aemo_read_nemweb.md).

- Settings:
  [`aemo_cache_info()`](https://charlescoverdale.github.io/aemo/reference/aemo_cache_info.md),
  [`aemo_clear_cache()`](https://charlescoverdale.github.io/aemo/reference/aemo_clear_cache.md),
  [`aemo_throttle()`](https://charlescoverdale.github.io/aemo/reference/aemo_throttle.md).

## Times

All times are market time: UTC+10 all year, with no daylight saving. An
interval is named by the time it ends. See
[`vignette("timestamps")`](https://charlescoverdale.github.io/aemo/articles/timestamps.md).

## Options

- `aemo.cache_dir`: folder for downloaded files.

- `aemo.max_download_mb`: the largest download a request may make
  without stopping to ask you to shorten it. The default is 500.

- `aemo.throttle_delay`: seconds between requests, set by
  [`aemo_throttle()`](https://charlescoverdale.github.io/aemo/reference/aemo_throttle.md).

## Data source

AEMO publishes the files on NEMweb,
<https://nemweb.com.au/Reports/Current/>, under its [copyright
permissions](https://www.aemo.com.au/privacy-and-legal-notices/copyright-permissions).
This package is not made or endorsed by AEMO.

## See also

Useful links:

- <https://charlescoverdale.github.io/aemo/>

- <https://github.com/charlescoverdale/aemo>

- Report bugs at <https://github.com/charlescoverdale/aemo/issues>

## Author

**Maintainer**: Charles Coverdale <charlesfcoverdale@gmail.com>
([ORCID](https://orcid.org/0009-0005-0405-6153))

Authors:

- Charles Coverdale <charlesfcoverdale@gmail.com>
  ([ORCID](https://orcid.org/0009-0005-0405-6153))
