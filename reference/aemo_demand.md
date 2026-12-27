# Regional electricity demand

Demand in each NEM region, on the definition you choose.

## Usage

``` r
aemo_demand(
  region,
  start,
  end,
  measure = c("total", "operational", "operational_less_snsg"),
  intervention = FALSE
)
```

## Source

AEMO, `DISPATCHREGIONSUM` and `DEMANDOPERATIONALACTUAL` tables and
operational demand reports, from <https://nemweb.com.au>. Definitions:
AEMO (2024), *Demand Terms in EMMS Data Model*.

## Arguments

- region:

  One or more of `"NSW1"`, `"QLD1"`, `"SA1"`, `"TAS1"` and `"VIC1"`.
  `NULL` gives all five.

- start, end:

  The period, as dates, date-times or text such as `"2026-11-15 14:30"`.
  See **Times**.

- measure:

  `"total"` (default), `"operational"` or `"operational_less_snsg"`. See
  **Which measure**.

- intervention:

  Logical, for `measure = "total"` only. `TRUE` returns both the pricing
  run and the physical run when AEMO intervenes. See
  [`aemo_price()`](https://charlescoverdale.github.io/aemo/reference/aemo_price.md).

## Value

An `aemo_tbl` data frame sorted by time and region.

- settlementdate:

  End of the interval, in market time: every five minutes for `"total"`,
  every half-hour for the others.

- regionid:

  Region.

- demand_mw:

  The measure asked for, in MW.

For `"total"`, the main columns of AEMO's `DISPATCHREGIONSUM` table
follow: `demand_and_nonschedgen`, `initialsupply`, `clearedsupply`,
`availablegeneration`, `dispatchablegeneration`, `dispatchableload`,
`netinterchange` (exports are positive), `totalintermittentgeneration`,
`semischedule_clearedmw`, `uigf` (the forecast of what semi-scheduled
wind and solar could produce), `ss_solar_uigf`, `ss_wind_uigf`,
`ss_solar_clearedmw`, `ss_wind_clearedmw` and `intervention`. For the
other two, `demand_adjustment` is AEMO's estimate of load shedding and
reserves called on, and `wdr_estimate` its estimate of wholesale demand
response. Neither is included in `demand_mw`.

## Which measure

AEMO defines several kinds of demand. All leave out rooftop solar, which
lowers the demand the grid sees; add
[`aemo_rooftop_pv()`](https://charlescoverdale.github.io/aemo/reference/aemo_rooftop_pv.md)
to get closer to what people used.

- `"total"` (default):

  `TOTALDEMAND` from each five-minute dispatch run: the demand to be met
  at the end of the interval by the region's scheduled and
  semi-scheduled generation and by imports, less scheduled loads. It is
  the demand that sets the price. It is a forecast for the next five
  minutes, not a meter reading.

- `"operational"`:

  AEMO's operational demand: an average over each half-hour, as
  measured. It also counts large wind and solar farms that are not
  scheduled, and it leaves out scheduled loads and the charging of large
  batteries. AEMO's demand forecasts and records use it.

- `"operational_less_snsg"`:

  Operational demand less significant non-scheduled generation. NEMweb
  keeps it for about 13 months.

AEMO does not publish native demand on NEMweb, so it is not offered
here.

`"operational"` is available from August 2024, or for about 13 months if
that is longer.

## See also

Other demand:
[`aemo_rooftop_pv()`](https://charlescoverdale.github.io/aemo/reference/aemo_rooftop_pv.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  now <- Sys.time()
  d <- aemo_demand("VIC1", now - 3600, now)
  d[, c("settlementdate", "regionid", "demand_mw")]
})
#> Downloading 6 files from NEMweb (120.5 KB).
#> Reading NEMweb files ■■■■■■                            15% | ETA:  7s
#> Reading NEMweb files ■■■■■■■■■■■■■                     38% | ETA:  6s
#> Reading NEMweb files ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  100% | ETA:  0s
#> # Total demand, VIC1
#> # Source:  https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612271045_0000000556326454.zip
#> #          and 12 more files
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:44 UTC
#> # 12 rows, 3 columns
#> 
#>         settlementdate regionid demand_mw
#> 1  2026-12-27 10:45:00     VIC1   3197.32
#> 2  2026-12-27 10:50:00     VIC1   3173.60
#> 3  2026-12-27 10:55:00     VIC1   3140.04
#> 4  2026-12-27 11:00:00     VIC1   3105.68
#> 5  2026-12-27 11:05:00     VIC1   3066.89
#> 6  2026-12-27 11:10:00     VIC1   3080.54
#> 7  2026-12-27 11:15:00     VIC1   3102.01
#> 8  2026-12-27 11:20:00     VIC1   3109.73
#> 9  2026-12-27 11:25:00     VIC1   3043.47
#> 10 2026-12-27 11:30:00     VIC1   3092.32
#> # ... 2 more rows
options(op)
# }
```
