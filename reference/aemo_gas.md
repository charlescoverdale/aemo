# Gas prices

Daily prices in the Short Term Trading Market (Adelaide, Brisbane and
Sydney) or prices for each schedule in Victoria's Declared Wholesale Gas
Market.

## Usage

``` r
aemo_gas(market = c("sttm", "dwgm"), hub = NULL, start, end)
```

## Source

AEMO, reports INT651 and INT657 (Short Term Trading Market) and INT310
(Victoria), from <https://nemweb.com.au>. Column meanings are from
AEMO's *STTM Reports Specifications*, version 18 (2019).

## Arguments

- market:

  `"sttm"` for the Short Term Trading Market or `"dwgm"` for Victoria.

- hub:

  For `"sttm"`: `"adelaide"`, `"brisbane"` or `"sydney"`, or AEMO's
  codes `"ADL"`, `"BRI"` and `"SYD"`. The default is all three.

- start, end:

  Gas days, from `start` up to but not including `end`, so one day is
  `start = "2026-12-20", end = "2026-12-21"`. A gas day begins at 6 am.

## Value

An `aemo_tbl` data frame. Prices are in AUD per GJ.

For `"sttm"`, one row per gas day and hub:

- gas_date, hub, hub_name:

  Gas day and hub.

- ex_ante_market_price:

  Price set the day before.

- ex_post_imbalance_price:

  Price set the day after, once flows are known. Missing for the last
  two days.

- imbalance_qty:

  How far flows were from the schedule, in GJ: above zero if the market
  was short of gas, below if it was long.

- administered_price_period:

  `"Y"` if the day was in an administered price period, when a price cap
  applies.

For `"dwgm"`, one row per gas day and schedule:

- gas_date, schedule_interval:

  Gas day and schedule: 1 starts at 6 am, 2 at 10 am, 3 at 2 pm, 4 at 6
  pm and 5 at 10 pm.

- price_value:

  Price for the schedule, without GST.

- administered_price:

  Administered price, if there was one.

- sched_inj_gj, sched_wdl_gj:

  Gas scheduled in and out, in GJ.

- actual_inj_gj, actual_wdl_gj:

  Actual flows for the whole day, repeated on each row, in GJ. Missing
  for the latest days.

## Details

NEMweb keeps only recent gas prices: about five weeks for the Short Term
Trading Market and 13 months for Victoria. Older prices are in
spreadsheets on AEMO's website. If only part of the period is there, you
get that part with a warning.

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  today <- Sys.Date()
  aemo_gas("sttm", hub = "sydney", start = today - 7, end = today)
})
#> # Gas prices: Short Term Trading Market
#> # Source:  https://nemweb.com.au/Reports/Current/STTM/int651_v1_ex_ante_market_price_rpt_1.csv
#> #          and 2 more files
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:45 UTC
#> # 7 rows, 7 columns
#> 
#>     gas_date hub hub_name ex_ante_market_price ex_post_imbalance_price
#> 1 2026-12-20 SYD   Sydney              13.9321                 13.8900
#> 2 2026-12-21 SYD   Sydney              13.2596                 12.9776
#> 3 2026-12-22 SYD   Sydney              12.9600                 12.9600
#> 4 2026-12-23 SYD   Sydney              12.0000                 12.0000
#> 5 2026-12-24 SYD   Sydney              11.5796                 11.3825
#> 6 2026-12-25 SYD   Sydney              10.7117                 10.7829
#> 7 2026-12-26 SYD   Sydney              10.0477                  9.9212
#>   imbalance_qty administered_price_period
#> 1         -4945                         N
#> 2         -8898                         N
#> 3         -6408                         N
#> 4         -2215                         N
#> 5        -13188                         N
#> 6          3990                         N
#> 7        -11311                         N
options(op)
# }
```
