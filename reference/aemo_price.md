# Wholesale electricity prices

Five-minute dispatch prices or 30-minute trading prices for the regions
of the National Electricity Market (NEM).

## Usage

``` r
aemo_price(
  region,
  start,
  end,
  interval = c("5min", "30min"),
  market = c("energy", "fcas"),
  intervention = FALSE
)
```

## Source

AEMO, `DISPATCHPRICE` and `TRADINGPRICE` tables, from
<https://nemweb.com.au>.

## Arguments

- region:

  One or more of `"NSW1"`, `"QLD1"`, `"SA1"`, `"TAS1"` and `"VIC1"`.
  `NULL` gives all five.

- start, end:

  The period, as dates, date-times or text such as `"2026-11-15 14:30"`.
  See **Times**.

- interval:

  `"5min"` (default) or `"30min"`.

- market:

  `"energy"` (default), or `"fcas"` for frequency control ancillary
  services.

- intervention:

  Logical. When AEMO intervenes in the market it runs dispatch twice: a
  pricing run, which sets the price, and a physical run, which sets what
  units are told to do. `FALSE` (default) returns the pricing run.
  `TRUE` returns both, told apart by the `intervention` column (0 for
  pricing, 1 for physical). It applies to five-minute prices only.

## Value

An `aemo_tbl` data frame sorted by time and region.

- settlementdate:

  End of the interval, in market time.

- regionid:

  Region.

- rrp:

  Energy price, AUD per MWh.

- rop:

  Price before any cap or override, AUD per MWh.

- raise6secrrp, ...:

  With `market = "fcas"`, the price of each service in AUD per MW per
  hour. The one-second services started on 9 October 2023 and are `NA`
  before then.

Five-minute results also have `intervention`, `apcflag`,
`marketsuspendedflag` and `price_status`, as published.

## Times

Every time is market time: Australian Eastern Standard Time (UTC+10) all
year, with no daylight saving. A row is stamped with the **end** of its
interval, so `00:05` is the five minutes from 00:00 to 00:05.

`start` and `end` pick the intervals that end after `start` and up to
`end`. One whole day is `start = "2026-11-15", end = "2026-11-16"`,
which gives 288 five-minute intervals for each region.

## Which price

`rrp` is the regional reference price, the one the market settles on,
after any cap or administered price. `rop` is the price before those
were applied, and `apcflag` is above zero where one was.

Prices come from AEMO's monthly archive when it has the month (from
January 2015 to about a month ago), because prices there include later
revisions. More recent ones come from NEMweb's daily files.

## 30-minute prices

Until 30 September 2021 the market settled on 30-minute prices, each the
average of six five-minute ones. For that period `interval = "30min"`
returns AEMO's own `TRADINGPRICE` table. From 1 October 2021 the market
settles every five minutes, so 30-minute prices are worked out here as
the plain average of the six five-minute prices. Half-hours with a
missing five-minute price are left out, with a warning.

## See also

Other price:
[`aemo_fcas()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  now <- Sys.time()
  p <- aemo_price("NSW1", now - 3600, now)
  p[, c("settlementdate", "regionid", "rrp")]
})
#> # 5min energy prices, NSW1
#> # Source:  https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612271050_0000000556326980.zip
#> #          and 11 more files
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:46 UTC
#> # 12 rows, 3 columns
#> 
#>         settlementdate regionid      rrp
#> 1  2026-12-27 10:50:00     NSW1  0.03300
#> 2  2026-12-27 10:55:00     NSW1 -0.04506
#> 3  2026-12-27 11:00:00     NSW1 -6.01000
#> 4  2026-12-27 11:05:00     NSW1 -6.01000
#> 5  2026-12-27 11:10:00     NSW1 -6.01000
#> 6  2026-12-27 11:15:00     NSW1 -6.01000
#> 7  2026-12-27 11:20:00     NSW1 -6.01000
#> 8  2026-12-27 11:25:00     NSW1 -6.01000
#> 9  2026-12-27 11:30:00     NSW1  1.03000
#> 10 2026-12-27 11:35:00     NSW1 -6.01000
#> # ... 2 more rows
options(op)
# }
```
