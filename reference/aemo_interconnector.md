# Interconnector flows

Flow, limits, losses and shadow prices on the links between NEM regions,
every five minutes.

## Usage

``` r
aemo_interconnector(flow = NULL, start, end, intervention = FALSE)
```

## Source

AEMO, `DISPATCHINTERCONNECTORRES` table, from <https://nemweb.com.au>.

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
#> # Source:  https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612271050_0000000556326980.zip
#> #          and 11 more files
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:45 UTC
#> # 12 rows, 4 columns
#> 
#>         settlementdate meteredmwflow exportlimit importlimit
#> 1  2026-12-27 10:50:00    -1093.6875    941.6176   -949.1588
#> 2  2026-12-27 10:55:00     -890.5938    950.0000   -910.8995
#> 3  2026-12-27 11:00:00     -890.3906    950.0000   -739.2297
#> 4  2026-12-27 11:05:00     -891.0000    950.0000   -749.6385
#> 5  2026-12-27 11:10:00     -810.2891    950.0000   -858.2336
#> 6  2026-12-27 11:15:00     -948.7969    950.0000   -768.0686
#> 7  2026-12-27 11:20:00     -737.1875    950.0000   -739.2136
#> 8  2026-12-27 11:25:00     -782.0938    950.0000   -849.8996
#> 9  2026-12-27 11:30:00     -888.2969    950.0000   -853.4306
#> 10 2026-12-27 11:35:00     -939.0938    950.0000   -775.2596
#> # ... 2 more rows
options(op)
# }
```
