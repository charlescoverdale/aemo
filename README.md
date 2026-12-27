# aemo

[![CRAN status](https://www.r-pkg.org/badges/version/aemo)](https://CRAN.R-project.org/package=aemo) [![CRAN downloads](https://cranlogs.r-pkg.org/badges/aemo)](https://CRAN.R-project.org/package=aemo) [![Total Downloads](https://cranlogs.r-pkg.org/badges/grand-total/aemo)](https://CRAN.R-project.org/package=aemo) [![R-CMD-check](https://github.com/charlescoverdale/aemo/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/charlescoverdale/aemo/actions/workflows/R-CMD-check.yaml) [![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental) [![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

`aemo` reads the public files of the [Australian Energy Market Operator](https://www.aemo.com.au) into R. It covers the National Electricity Market, which joins Queensland, New South Wales, the ACT, Victoria, South Australia and Tasmania, and the gas markets of the east coast.

AEMO puts these files on [NEMweb](https://nemweb.com.au/Reports/Current/). The same figures sit in small files for the last few days, in daily or weekly bundles for about a year, and in monthly archives back to 2015. A file can hold several tables, one after another. You ask for a table and a period. The package finds the files that cover it, reads the right table, and warns you if anything in the period is missing.

## Installation

```r
install.packages("aemo")

# Development version
# install.packages("pak")
pak::pak("charlescoverdale/aemo")
```

This page describes the development version. It returns different figures from version 0.4.3 on CRAN in several functions: see the [changelog](https://charlescoverdale.github.io/aemo/news/).

## Example: a price spike

When was power dearest in South Australia in November 2026?


``` r
library(aemo)

price <- aemo_price("SA1", "2026-11-01", "2026-12-01")
spike <- price[which.max(price$rrp), ]
spike
#> # 5min energy prices, SA1
#> # Source:  https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23DISPATCHPRICE%23FILE01%23202611010000.zip
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:19 GMT
#> # 1 row, 8 columns
#> 
#>           settlementdate regionid  rrp  rop intervention apcflag marketsuspendedflag
#> 2450 2026-11-09 12:10:00      SA1 3290 3290            0       0                   0
#>      price_status
#> 2450         FIRM
```

That is a price for five minutes, in dollars a megawatt-hour. Which limits on the network were binding at that moment, and what do they mean?


``` r
limits <- aemo_constraints(spike$settlementdate - 300, spike$settlementdate)
nrow(limits)
#> [1] 23

meaning <- aemo_gencon(limits)
#> Warning: No definition was found for 1 constraint: "SVML_ZERO".
#> ℹ Those last changed before January 2015 are not in AEMO's monthly files.
sa <- meaning[grepl("SA|PEC|Heywood", meaning$description), ]
as.data.frame(sa[, c("genconid", "description")])
#>      genconid
#> 11  L_PEC_NIL
#> 19 NS_200_DYN
#>                                                                                                         description
#> 11                                                Out=PEC loop closed, NIL major outages around PEC loop. Feedback.
#> 19 NSW to SA on PEC upper transfer limit of 200 MW, dynamic headroom with Max calc on the PEC, DS formulation only.
```

PEC is Project EnergyConnect, the new line between South Australia and New South Wales.

Two intervals in a row were above AUD 1,000. Over the month as a whole, the middle of the day was the cheapest time. That is when solar output is highest, and in South Australia the average price was close to zero:


``` r
both <- aemo_price(c("SA1", "NSW1"), "2026-11-01", "2026-12-01")
# An interval is named by its end, so step back to find the hour it is in
both$hour <- as.integer(format(both$settlementdate - 300, "%H"))
avg <- tapply(both$rrp, list(both$hour, both$regionid), mean)

matplot(0:23, avg[, c("NSW1", "SA1")], type = "l", lty = 1, lwd = 2.5,
        col = c("#7F8C8D", "#C0392B"), xlab = "Hour beginning (market time)",
        ylab = "AUD per MWh", ylim = c(-10, 140), las = 1, bty = "n", xaxt = "n",
        main = "Average spot price, November 2026")
axis(1, at = seq(0, 21, 3))
abline(h = 0, col = "grey70")
text(11, c(92, 33), c("New South Wales", "South Australia"), col = c("#7F8C8D", "#C0392B"))
```

<img src="man/figures/README-sa-price-by-hour-1.png" alt="Average price by hour of the day in November 2026. South Australia falls to about zero in the early afternoon. New South Wales falls to about 70 dollars."  />

## Functions

| Prices and demand | |
|---|---|
| `aemo_price()` | Spot price by region, every 5 or 30 minutes |
| `aemo_fcas()` | Prices of the ten frequency control services |
| `aemo_demand()` | Demand by region, in three measures |
| `aemo_rooftop_pv()` | Estimated and forecast output of rooftop solar |
| `aemo_price_caps()` | Price cap, floor and administered price limits since 2008-09 |

| Dispatch | |
|---|---|
| `aemo_dispatch_units()` | Output and targets of each generating unit |
| `aemo_fcas_enablement()` | Frequency control services enabled at each unit |
| `aemo_interconnector()` | Flows, limits and losses between regions |
| `aemo_constraints()` | Network limits that were binding, and their shadow prices |
| `aemo_gencon()`, `aemo_spd_constraints()` | What a constraint means and the terms in it |

| Offers and forecasts | |
|---|---|
| `aemo_bids()` | Price bands and quantities offered by each unit |
| `aemo_predispatch()` | Price and demand forecasts, an hour or up to two days ahead |
| `aemo_pasa()` | Supply outlook for a week or two years ahead |

| Reference | |
|---|---|
| `aemo_units()`, `aemo_participants()` | Units and companies registered on any date |
| `aemo_mlf()`, `aemo_dlf()` | Transmission and distribution loss factors |
| `aemo_regions()`, `aemo_interconnectors()` | The five regions and the lines between them |

| Settlement, events and gas | |
|---|---|
| `aemo_settlement()` | Energy, residues and ancillary service amounts by region |
| `aemo_market_notices()` | Notices to the market, with their full text |
| `aemo_outages()` | Planned outages of the transmission network |
| `aemo_gas()` | Gas prices in Adelaide, Brisbane, Sydney and Victoria |

| Files | |
|---|---|
| `aemo_nemweb_ls()`, `aemo_nemweb_download()`, `aemo_read_nemweb()` | List, fetch and read any other NEMweb file |
| `aemo_cache_info()`, `aemo_clear_cache()`, `aemo_throttle()` | Saved files and the pause between requests |
| `aemo_snapshot()` | A record of where tables came from, with a fingerprint of each |

## Good to know

- **Times** are market time: UTC+10 all year, with no daylight saving. An interval is named by the time it **ends**, so 14:05 is the five minutes from 14:00. A request from 14:00 to 15:00 gives the twelve intervals ending 14:05 to 15:00. See `vignette("timestamps", package = "aemo")`.
- **How far back:** most tables start in January 2015. A few start later or have gaps. `vignette("tables", package = "aemo")` lists each one with the size of its files.
- **Downloads** are kept in a cache folder, so asking again is quick. A request that needs more than 500 MB stops and says so. Raise `options(aemo.max_download_mb = )` to go ahead.
- **Interventions:** when AEMO directs a unit to run, it solves the market twice. Prices and demand here come from the run that sets prices. Unit targets and flows come from the run that was carried out.

## Licence

The package is MIT licensed. The data belong to AEMO, which allows their use with attribution under its [copyright permissions](https://www.aemo.com.au/privacy-and-legal-notices/copyright-permissions). This package is not made or endorsed by AEMO.

## Related packages

- [`cer`](https://github.com/charlescoverdale/cer): Clean Energy Regulator data, including certificates and carbon credits.
- [`carbondata`](https://github.com/charlescoverdale/carbondata): carbon prices from around the world.
- In Python, [NEMOSIS](https://github.com/UNSW-CEEM/NEMOSIS) reads the same archive and [NEMSEER](https://github.com/UNSW-CEEM/NEMSEER) reads its forecasts.

An earlier package with this name, by Imanuel Costigan, was on CRAN from 2014. This one is a separate piece of work.

## Issues

Please report problems on [GitHub](https://github.com/charlescoverdale/aemo/issues).
