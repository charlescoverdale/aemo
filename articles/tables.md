# Which tables, how far back and how big

AEMO keeps the same figures in up to three places:

| Place | What is there | How long |
|----|----|----|
| Current | One small file for each run of the market | Days to months |
| Archive | The same files, bundled by day, week or month | About 13 months |
| Monthly archive | One file (or a few) per table per month | From January 2015 |

You do not choose. For each part of a period the package takes the
cheapest place that holds it. Prices are the exception: they come from
the monthly archive whenever it has the month, because AEMO sometimes
corrects prices, and that is where the final ones are.

A month’s archive comes out about a week after the month ends.

## What each function reads

| Function | Table | From | To | Missing months | Size of a month |
|:---|:---|:---|:---|:---|:---|
| [`aemo_price()`](https://charlescoverdale.github.io/aemo/reference/aemo_price.md), [`aemo_fcas()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas.md) | DISPATCHPRICE | Jan 2015 | Nov 2026 | None | 2 MB |
| `aemo_price(interval = "30min")` before October 2021 | TRADINGPRICE | Jan 2015 | Nov 2026 | None | 714 KB |
| [`aemo_demand()`](https://charlescoverdale.github.io/aemo/reference/aemo_demand.md) | DISPATCHREGIONSUM | Jan 2015 | Nov 2026 | None | 6.4 MB |
| `aemo_demand(measure = "operational")` | DEMANDOPERATIONALACTUAL | Aug 2024 | Nov 2026 | None | 48 KB |
| [`aemo_rooftop_pv()`](https://charlescoverdale.github.io/aemo/reference/aemo_rooftop_pv.md) | ROOFTOP_PV_ACTUAL | Aug 2016 | Nov 2026 | None | 105 KB |
| `aemo_rooftop_pv(type = "forecast")` | ROOFTOP_PV_FORECAST | Aug 2016 | Nov 2026 | None | 35 MB |
| [`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md) | DISPATCH_UNIT_SCADA | Jan 2015 | Nov 2026 | None | 33 MB |
| [`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md) targets, [`aemo_fcas_enablement()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas_enablement.md) | DISPATCHLOAD | Jan 2015 | Nov 2026 | None | 130 MB |
| [`aemo_interconnector()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnector.md) | DISPATCHINTERCONNECTORRES | Jan 2015 | Nov 2026 | None | 1.9 MB |
| [`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md) | DISPATCHCONSTRAINT | Jan 2015 | Nov 2026 | None | 180 MB |
| [`aemo_gencon()`](https://charlescoverdale.github.io/aemo/reference/aemo_gencon.md) | GENCONDATA | Jan 2015 | Nov 2026 | None | 132 KB |
| [`aemo_spd_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_spd_constraints.md) | SPDREGIONCONSTRAINT | Jan 2015 | Nov 2026 | 38 months | 2 KB |
|  | SPDINTERCONNECTORCONSTRAINT | Jan 2015 | Nov 2026 | None | 40 KB |
|  | SPDCONNECTIONPOINTCONSTRAINT | Jan 2015 | Nov 2026 | None | 663 KB |
| [`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md) | BIDDAYOFFER_D | Jan 2015 | Nov 2026 | Mar 2021 to Jul 2024 | 2.2 MB |
| `aemo_bids(resolution = "period")` | BIDPEROFFER_D | Jan 2015 | Nov 2026 | Mar 2021 to Jul 2024 | 180 MB |
| [`aemo_predispatch()`](https://charlescoverdale.github.io/aemo/reference/aemo_predispatch.md) | PREDISPATCHPRICE | Jan 2015 | Nov 2026 | Oct 2022 | 5.6 MB |
| `aemo_predispatch(measure = "demand")` | PREDISPATCHREGIONSUM | Jan 2015 | Nov 2026 | Oct 2022 | 53 MB |
| `aemo_predispatch(horizon = "p5min")` | P5MIN_REGIONSOLUTION | Jan 2015 | Nov 2026 | None | 54 MB |
| `aemo_pasa("short")` | STPASA_REGIONSOLUTION | Jan 2015 | Nov 2026 | None | 72 MB |
| `aemo_pasa("medium")` | MTPASA_REGIONRESULT | May 2018 | Nov 2026 | None | 954 KB |
| [`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md) before 2020-21 | TRANSMISSIONLOSSFACTOR | Jan 2015 | Nov 2026 | 5 months | 1 KB |
| [`aemo_market_notices()`](https://charlescoverdale.github.io/aemo/reference/aemo_market_notices.md) | MARKETNOTICEDATA | Jan 2015 | Jul 2024 | None | 60 KB |
| `aemo_settlement("energy")` | SET_ENERGY_REGION_SUMMARY | Aug 2024 | Nov 2026 | None | 270 MB |
| `aemo_settlement("residues")` | SETIRSURPLUS | Jan 2015 | Nov 2026 | May 2021 | 7.7 MB |
| `aemo_settlement("fcas_recovery")` | SETFCASREGIONRECOVERY | Jan 2015 | Nov 2026 | May 2021 | 38 MB |
| `aemo_settlement("ancillary")` | SET_ANCILLARY_SUMMARY | Jan 2015 | Nov 2026 | May 2021 | 2 MB |

This is the monthly archive as it stood after Nov 2026 was added. Recent
files carry each table on to the present day, except where a table’s
help page says otherwise. The size is the middle one of the last twelve
months, zipped.

Two more files hold their whole history, so only the newest is read.
AEMO’s register (366 KB for its main table) goes back to 1998 and is
behind
[`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md),
[`aemo_participants()`](https://charlescoverdale.github.io/aemo/reference/aemo_participants.md),
[`aemo_dlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_dlf.md)
and `aemo_mlf(duid = )`. Its list of outages (23 MB) goes back to 2003
and is behind
[`aemo_outages()`](https://charlescoverdale.github.io/aemo/reference/aemo_outages.md).

A few notes on the table:

- **Offers**
  ([`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md))
  were not archived from March 2021 to July 2024.
- **Notices** stop in July 2024. After that only NEMweb’s recent notices
  are public.
- **Tables of changes**, such as constraint definitions and loss
  factors, hold only what changed in the month. A month with no file had
  no changes.
- **Settlement** files are filed by the month AEMO did the sums, not the
  month they are for. From May 2021 to November 2023 they are nearly
  empty apart from the ones for December, which hold the whole year. The
  energy table begins on 2 June 2024, a little before its first file.

Two functions read other files.
[`aemo_gas()`](https://charlescoverdale.github.io/aemo/reference/aemo_gas.md)
reads the gas reports, which reach back about five weeks for the hubs
and 13 months for Victoria.
[`aemo_price_caps()`](https://charlescoverdale.github.io/aemo/reference/aemo_price_caps.md)
needs no download.

## Large requests

Before it downloads anything, a request adds up the size of the files it
needs. Over 500 MB it stops and tells you the total. A year of
five-minute offers for one unit is about 2 GB, because the files hold
every unit. To go ahead:

``` r

options(aemo.max_download_mb = 5000)
```

Files are kept in a cache folder, so you pay once. Set
`options(aemo.cache_dir = )` to keep them somewhere of your own.

## Any other table

NEMweb has many more reports than this package has functions. You can
list a folder, fetch a file and read any table in it:

``` r

library(aemo)
files <- aemo_nemweb_ls("/Reports/ARCHIVE/DispatchIS_Reports/")
tail(files[, c("name", "size", "modified")], 3)
#>                               name    size            modified
#> 373 PUBLIC_DISPATCHIS_20261223.zip 5730580 2026-12-25 01:02:00
#> 374 PUBLIC_DISPATCHIS_20261224.zip 5734076 2026-12-26 01:01:00
#> 375 PUBLIC_DISPATCHIS_20261225.zip 5671927 2026-12-27 01:02:00

path <- aemo_nemweb_download(files$url[files$name == "PUBLIC_DISPATCHIS_20261115.zip"])
inside <- utils::unzip(path, list = TRUE)$Name
length(inside)
#> [1] 288

half_past_two <- grep("_202611151430_", inside, value = TRUE)
one <- utils::unzip(path, files = half_past_two, exdir = tempdir())
names(aemo_read_nemweb(one))
#> [1] "DISPATCH CASE_SOLUTION"     "DISPATCH LOCAL_PRICE"       "DISPATCH PRICE"            
#> [4] "DISPATCH REGIONSUM"         "DISPATCH INTERCONNECTORRES" "DISPATCH CONSTRAINT"       
#> [7] "DISPATCH INTERCONNECTION"
loads <- aemo_read_nemweb(one, "DISPATCH LOCAL_PRICE")
head(loads[, c("settlementdate", "duid", "local_price_adjustment")], 3)
#>        settlementdate     duid local_price_adjustment
#> 1 2026-11-15 14:30:00   AVLSF1               -1129.72
#> 2 2026-11-15 14:30:00 BANGOWF1                -116.24
#> 3 2026-11-15 14:30:00 BANGOWF2                -116.10
```

If the table is not in the file you get an error that lists what is. The
package never gives you another table in its place.
