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
#> # Source:  https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612280015_0000000556430636.zip
#> #          and 12 more files
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 15:14 UTC
#> # 12 rows, 4 columns
#> 
#>         settlementdate meteredmwflow exportlimit importlimit
#> 1  2026-12-28 00:15:00     -628.1953    694.5510   -1170.314
#> 2  2026-12-28 00:20:00     -829.5938    867.0636   -1172.565
#> 3  2026-12-28 00:25:00     -725.1875    752.1452   -1171.961
#> 4  2026-12-28 00:30:00     -602.2891    743.3271   -1167.000
#> 5  2026-12-28 00:35:00     -649.6875    784.4628   -1155.833
#> 6  2026-12-28 00:40:00     -843.6953    836.1655   -1143.432
#> 7  2026-12-28 00:45:00     -570.1953    810.3827   -1126.371
#> 8  2026-12-28 00:50:00     -764.6953    872.6250   -1115.692
#> 9  2026-12-28 00:55:00     -711.2969    900.3976   -1105.915
#> 10 2026-12-28 01:00:00     -662.2969    885.1787   -1087.889
#> # ... 2 more rows
options(op)
# }
```
