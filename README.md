
<!-- README.md is made from README.Rmd by vignettes/precompute.R. Edit README.Rmd. -->

# aemo

<!-- badges: start -->

[![CRAN
status](https://www.r-pkg.org/badges/version/aemo)](https://CRAN.R-project.org/package=aemo)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/aemo)](https://CRAN.R-project.org/package=aemo)
[![Total
Downloads](https://cranlogs.r-pkg.org/badges/grand-total/aemo)](https://CRAN.R-project.org/package=aemo)
[![R-CMD-check](https://github.com/charlescoverdale/aemo/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/charlescoverdale/aemo/actions/workflows/R-CMD-check.yaml)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
<!-- badges: end -->

Electricity prices, demand, generation and flows for eastern Australia,
from the Australian Energy Market Operator’s files into R.

## On a sunny Saturday, South Australia needs less than nothing from the grid

On Saturday 7 November 2026, in the half-hour to 14:30 market time,
demand on South Australia’s grid was minus 206 megawatts. Rooftop solar
and other small generators were making more than the whole state was
using, leaving aside its large batteries. By 21:00 the sun was down and
demand was 1,416 megawatts.

The Australian Energy Market Operator (AEMO) publishes figures like
these every five minutes for the National Electricity Market, which
joins Queensland, New South Wales, the ACT, Victoria, South Australia
and Tasmania. They are free and need no password. The catch is how they
come:

- **The same table is in three places.** Files for each five minutes
  stay for two days, daily bundles for about a year, and monthly files
  go back to January 2015. Each has its own way of naming files, and the
  monthly names changed in August 2024
- **One file holds several tables,** one after another, each with its
  own headings
- **The clock is not the one on the wall.** Market time has no daylight
  saving, and an interval has the time it ends
- **Some intervals are there twice,** because AEMO solves them again
  when it steps in to keep the system secure

`aemo` puts this behind a few functions. You ask for a table and a
period. It finds the files, reads the right table, and warns you if part
of the period is missing.

## How is this different from what already exists?

You can download the files yourself. For one day of prices in one state
that looks like this:

``` r
# Without aemo
folder <- "https://nemweb.com.au/Reports/Archive/DispatchIS_Reports/"
download.file(paste0(folder, "PUBLIC_DISPATCHIS_20261107.zip"), "day.zip", mode = "wb")
unzip("day.zip", exdir = "day")                                     # 288 more zip files
for (f in list.files("day", "zip$", full.names = TRUE)) unzip(f, exdir = "day")
lines <- unlist(lapply(list.files("day", "CSV$", full.names = TRUE), readLines))
rows <- grep("^D,DISPATCH,PRICE,", lines, value = TRUE)
price <- read.csv(text = rows, header = FALSE)                      # no names yet
# ... name the columns, set the time zone, keep one state, drop the second
#     run of an intervention, and find other files for older dates ...

# With aemo
price <- aemo_price("SA1", "2026-11-07", "2026-11-08")
```

[NEMOSIS](https://github.com/UNSW-CEEM/NEMOSIS), from the University of
New South Wales, reads the same files and more of their tables,
including bids and network constraints. It is in Python, so if you work
in Python, use it. In R, [nemwebR](https://github.com/aleemon/nemwebR)
by Alex Leemon reads some of the monthly files, including bids. It is on
GitHub only, was last changed in February 2022, and uses the file names
from before August 2024.

## Installation

``` r
install.packages("aemo")

# Or install the development version from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/aemo")
```

This page describes the development version. The [change
log](https://charlescoverdale.github.io/aemo/news/) lists what differs
from the version on CRAN.

## Examples

What happens to a power grid when the sun does most of the work? Each
example adds a piece to the answer.

### 1. When is power cheapest?

``` r
library(aemo)

price <- aemo_price(c("SA1", "NSW1"), "2026-11-01", "2026-12-01")

# An interval has the time it ends, so step back to its start to get the hour
price$hour <- as.numeric(format(price$settlementdate - 300, "%H"))
by_hour <- tapply(price$rrp, price[c("hour", "regionid")], mean)

par(mar = c(4, 4, 2.5, 7.5), las = 1, bty = "l")
matplot(0:23 + 0.5, by_hour, type = "l", lty = 1, lwd = 2, col = c("#1f4e79", "#c0504d"),
        xlim = c(0, 24), xaxs = "i", xaxt = "n", ylim = c(-20, 150), yaxs = "i",
        xlab = "Hour of the day, market time", ylab = "AUD per MWh")
axis(1, seq(0, 24, 4))
abline(h = 0, col = "grey60")
mtext(c("New South Wales", "South Australia"), side = 4, at = by_hour["23", ] + c(-4, 4),
      line = 0.3, cex = 0.85, col = c("#1f4e79", "#c0504d"))
title("Average price of electricity, November 2026", adj = 0, font.main = 1)
```

<img src="man/figures/README-price-1.png" alt="Line chart of the average price of electricity in each hour of the day in New South Wales and South Australia in November 2026"  />

In South Australia the average price (a plain average, not weighted by
output) was below zero from 13:00 to 15:00. Taking the whole month, 27
per cent of its five-minute prices were negative: a generator had to pay
to keep running.

### 2. How little does the grid have to supply?

AEMO’s operational demand is what large generators and imports must
supply, averaged over each half-hour. Rooftop solar and other small
generators lower it.

``` r
demand <- aemo_demand("SA1", "2026-11-07", "2026-11-08", measure = "operational")

par(mar = c(4, 4.5, 2.5, 1), las = 1, bty = "l")
hour <- as.numeric(difftime(demand$settlementdate, as.POSIXct("2026-11-07", tz = "Australia/Brisbane"),
                            units = "hours"))
plot(hour, demand$demand_mw, type = "l", lwd = 2, col = "#c0504d", xlim = c(0, 24), xaxs = "i",
     xaxt = "n", ylim = c(-400, 1600), yaxs = "i", xlab = "Half-hour ending, market time", ylab = "MW")
axis(1, seq(0, 24, 4))
abline(h = 0, col = "grey60")
title("Demand on South Australia's grid, Saturday 7 November 2026", adj = 0, font.main = 1)
```

<img src="man/figures/README-demand-1.png" alt="Line chart of operational demand in South Australia through 7 November 2026, which falls below zero in the early afternoon"  />

It was below zero for 3.5 hours in a row.

### 3. What was still running?

`aemo_dispatch_units()` has the output of each unit, and `aemo_units()`
says what each unit is. Compare the same half-hour with one in the
evening:

``` r
units <- aemo_units("2026-11-07")
units <- units[units$regionid == "SA1" & units$count_capacity, ]

running <- function(start, end) {
  output <- aemo_dispatch_units(NULL, start, end)
  output <- merge(output, units[c("duid", "energy_source")])
  # The average of the six readings, added up by source
  round(tapply(output$scadavalue, output$energy_source, sum) / 6)
}
cbind(afternoon = running("2026-11-07 14:00", "2026-11-07 14:30"),
      evening = running("2026-11-07 19:30", "2026-11-07 20:00"))
#>                        afternoon evening
#> Battery Storage             -322      34
#> Diesel oil                     0       0
#> Natural Gas (Pipeline)       135     221
#> Solar                         29       0
#> Wind                         375    1436
```

These are megawatts. In the afternoon batteries were charging, taking
322 megawatts, and large solar farms made only 29: with prices below
zero, most had stopped. By evening wind was making 1,436 megawatts.

### 4. Where did the rest go?

``` r
flow <- aemo_interconnector(c("V-SA", "V-S-MNSP1", "NSW1-SA1"), "2026-11-07 14:00", "2026-11-07 14:30")
round(tapply(flow$meteredmwflow, flow$interconnectorid, mean))
#>  NSW1-SA1 V-S-MNSP1      V-SA 
#>       166         0      -592
```

All three links run towards South Australia, so a negative number is
power leaving. It sent 592 megawatts to Victoria and took 166 from New
South Wales: 426 going out on balance. The pieces add up. The units in
the table made 217 megawatts after charging the batteries, and homes,
businesses and small generators sent back 206, which is 423.

## Functions

### Prices and demand

| Function | Description | Every |
|----|----|----|
| `aemo_price()` | Prices of energy, or of the services that keep the system at 50 hertz, by region | 5 or 30 minutes |
| `aemo_demand()` | Demand by region, on three definitions | 5 or 30 minutes |

### Generation and flows

| Function | Description | Every |
|----|----|----|
| `aemo_dispatch_units()` | Output and targets of each generating unit, battery and large load | 5 minutes |
| `aemo_interconnector()` | Flows, limits and losses between regions | 5 minutes |
| `aemo_units()` | AEMO’s register of units: station, company, fuel and size, on any date since 25 October 1998 | \- |

### Saved files

| Function             | Description                            |
|----------------------|----------------------------------------|
| `aemo_clear_cache()` | Delete the files the package has saved |

### Good to know

- **How far back.** Prices, total demand, output, targets and flows
  start in January 2015. Operational demand starts in August 2024
- **Times** are market time: UTC+10 all year. `start` and `end` give the
  intervals that end after `start`, up to and including `end`. The guide
  [Times, half-hours and
  interventions](https://charlescoverdale.github.io/aemo/articles/timestamps.html)
  shows why this matters
- **Prices can be revised.** The monthly files, which come out by the
  middle of the next month as a rule, replace the first figures
- **Large downloads.** Output of units is about 35 MB for a month, and
  targets about 130 MB. A request that needs more than 500 MB stops
  first. `options(aemo.max_download_mb = 2000)` raises the limit
- **The last day or two** come in five-minute files, one second apart,
  so a whole day takes five minutes or more
- **Saved files** are in `tools::R_user_dir("aemo", "cache")`. When
  NEMweb is down they are used, with a warning.
  `options(aemo.cache_dir = "path")` saves elsewhere
- **The register of units** is from AEMO’s newest monthly file, so it is
  a few weeks old. `count_capacity` is `FALSE` for the rows to leave out
  when you add up capacity
- **The name.** Versions 0.1.0 (2014) to 0.3.0 (2020) on CRAN are an
  earlier package by Imanuel Costigan. This one shares only the name,
  and starts at 0.4.0

## Academic references

- Csereklyei, Z., Qu, S. and Ancev, T. (2019). The effect of wind and
  solar power generation on wholesale electricity prices in Australia.
  *Energy Policy*, 131, 358-369.
  [doi:10.1016/j.enpol.2019.04.007](https://doi.org/10.1016/j.enpol.2019.04.007).
  Measures how much an extra gigawatt of wind or solar lowers the price
  in this market, from half-hourly and daily data for 2010 to 2018.
- Rangarajan, A., Svec, J., Foley, S. and Trück, S. (2025). Revisiting
  the crisis: An empirical analysis of the NEM suspension. *Energy
  Economics*, 141, 107983.
  [doi:10.1016/j.eneco.2024.107983](https://doi.org/10.1016/j.eneco.2024.107983).
  Uses bids, dispatch and prices to study why AEMO suspended the market
  in June 2022.

## Related packages

| Package | What it adds |
|----|----|
| [cer](https://github.com/charlescoverdale/cer) | Australian carbon credit projects, emissions of companies and power stations, and small-scale solar and batteries |
| [carbondata](https://github.com/charlescoverdale/carbondata) | Carbon markets of the EU, the UK, north-eastern US states and California: emissions, allowances or auction prices |
| [readnoaa](https://github.com/charlescoverdale/readnoaa) | Weather station records, including temperature, which drives demand |
| [readofgem](https://github.com/charlescoverdale/readofgem) | Energy price caps and market data for Great Britain |

## Licence

The package is under the MIT licence. It is not made or endorsed by
AEMO. AEMO’s [copyright
permissions](https://www.aemo.com.au/privacy-and-legal-notices/copyright-permissions)
let anyone use its material for any purpose, if it is accurately
attributed to AEMO as its author. The figures on this page: Australian
Energy Market Operator,
[NEMweb](https://nemweb.com.au/Reports/Current/).

Please report problems at [GitHub
Issues](https://github.com/charlescoverdale/aemo/issues).

## Keywords

electricity prices, National Electricity Market, NEM, AEMO, NEMweb,
MMSDM, spot price, demand, generation, dispatch, interconnectors, FCAS,
renewable energy, Australia
