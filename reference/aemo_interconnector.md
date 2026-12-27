# Interconnector flows

Flow, limits, losses and shadow prices on the links between NEM regions,
every five minutes.

## Usage

``` r
aemo_interconnector(flow = NULL, start, end, intervention = FALSE)
```

## Source

AEMO, `DISPATCHINTERCONNECTORRES` table, from `nemweb.com.au`.

## Arguments

- flow:

  Optional. One or more interconnector codes, such as `"VIC1-NSW1"`. The
  default is all of them.

- start, end:

  The period, as dates, date-times or text such as `"2026-11-15 14:30"`.
  See **Times**.

- intervention:

  Logical. When AEMO intervenes it runs dispatch twice. `FALSE`
  (default) returns the physical run, the one that was carried out.
  `TRUE` returns both, told apart by the `intervention` column (0 for
  the pricing run, 1 for the physical run).

## Value

An `aemo_tbl` data frame sorted by time and interconnector.

- settlementdate:

  End of the interval, in market time.

- interconnectorid:

  Interconnector code.

- meteredmwflow:

  Measured flow at the start of the interval, MW.

- mwflow:

  Target flow for the end of the interval, MW.

- mwlosses:

  Calculated losses, MW.

- exportlimit, importlimit:

  The most that could flow in the positive direction, and the limit in
  the other direction, MW.

- marginalvalue:

  Shadow price of the link's own limit, AUD per MWh; zero unless it
  binds.

- marginalloss:

  Marginal loss factor between the regions.

- exportgenconid, importgenconid:

  The constraint that set each limit. Look it up with
  [`aemo_gencon()`](https://charlescoverdale.github.io/aemo/reference/aemo_gencon.md).

- violationdegree, intervention:

  As published.

## Direction and timing

A positive flow runs from the interconnector's `from_region` to its
`to_region`, as listed by
[`aemo_interconnectors()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnectors.md).
For `NSW1-QLD1`, a positive number is power going north into Queensland.

`meteredmwflow` is what was measured at the **start** of the interval.
`mwflow` is the target for the **end** of it.

## See also

Other dispatch:
[`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md),
[`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md),
[`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md),
[`aemo_fcas_enablement()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas_enablement.md),
[`aemo_gencon()`](https://charlescoverdale.github.io/aemo/reference/aemo_gencon.md),
[`aemo_market_notices()`](https://charlescoverdale.github.io/aemo/reference/aemo_market_notices.md),
[`aemo_outages()`](https://charlescoverdale.github.io/aemo/reference/aemo_outages.md),
[`aemo_spd_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_spd_constraints.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  now <- Sys.time()
  f <- aemo_interconnector("NSW1-QLD1", now - 3600, now)
  f[, c("settlementdate", "meteredmwflow", "exportlimit", "importlimit")]
})
#> # Interconnector flows, NSW1-QLD1
#> # Source:  https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612271130_0000000556331979.zip
#> #          and 12 more files
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 02:26 UTC
#> # 12 rows, 4 columns
#> 
#>         settlementdate meteredmwflow exportlimit importlimit
#> 1  2026-12-27 11:30:00     -888.2969    950.0000   -853.4306
#> 2  2026-12-27 11:35:00     -939.0938    950.0000   -775.2596
#> 3  2026-12-27 11:40:00     -644.1953    912.3320   -985.2486
#> 4  2026-12-27 11:45:00     -843.0000    940.5055   -981.3853
#> 5  2026-12-27 11:50:00    -1144.5938    950.0000   -980.0765
#> 6  2026-12-27 11:55:00    -1034.9844    876.7636   -994.4652
#> 7  2026-12-27 12:00:00     -916.4922    854.6856  -1033.8387
#> 8  2026-12-27 12:05:00     -923.4922    941.8352   -906.6554
#> 9  2026-12-27 12:10:00     -907.6953    731.7466  -1090.3613
#> 10 2026-12-27 12:15:00     -884.5938    854.6984   -949.3287
#> # ... 2 more rows
options(op)
# }
```
