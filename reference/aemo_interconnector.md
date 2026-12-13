# NEM interconnector flows

Returns MW flows, losses, and limits for one or more NEM interconnectors
from `DISPATCHINTERCONNECTORRES`.

## Usage

``` r
aemo_interconnector(flow = NULL, start, end, intervention = FALSE)
```

## Arguments

- flow:

  Optional character vector of interconnector IDs.

- start, end:

  Window.

- intervention:

  Logical. Default `FALSE`.

## Value

An `aemo_tbl`.

## Details

AEMO's `METEREDMWFLOW` is positive when power flows from `REGIONFROM` to
`REGIONTO`. For per-interconnector direction conventions see
[`aemo_interconnectors()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnectors.md).

## See also

Other dispatch:
[`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md),
[`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md),
[`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md),
[`aemo_fcas_enablement()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas_enablement.md),
[`aemo_gencon()`](https://charlescoverdale.github.io/aemo/reference/aemo_gencon.md),
[`aemo_market_notices()`](https://charlescoverdale.github.io/aemo/reference/aemo_market_notices.md),
[`aemo_outages()`](https://charlescoverdale.github.io/aemo/reference/aemo_outages.md),
[`aemo_rooftop_pv()`](https://charlescoverdale.github.io/aemo/reference/aemo_rooftop_pv.md),
[`aemo_spd_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_spd_constraints.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  now <- Sys.time()
  i <- aemo_interconnector(flow = "V-SA",
                            start = now - 3600, end = now)
  head(i)
})
#> # aemo_tbl: AEMO interconnector flows
#> # Source:   https://nemweb.com.au
#> # Licence:  AEMO Copyright Permissions Notice
#> # Retrieved: 2026-12-13 12:27 UTC 
#> # Rows: 6  Cols: 22
#> 
#>        settlementdate runno interconnectorid dispatchinterval intervention
#> 1 2026-12-13 21:30:00     1             V-SA      20261213210            0
#> 2 2026-12-13 21:35:00     1             V-SA      20261213211            0
#> 3 2026-12-13 21:40:00     1             V-SA      20261213212            0
#> 4 2026-12-13 21:45:00     1             V-SA      20261213213            0
#> 5 2026-12-13 21:50:00     1             V-SA      20261213214            0
#> 6 2026-12-13 21:55:00     1             V-SA      20261213215            0
#>   meteredmwflow    mwflow mwlosses marginalvalue violationdegree
#> 1     -149.6445 -141.4153  0.28061             0               0
#> 2     -156.3438 -208.0359  2.15653             0               0
#> 3     -247.8750 -174.0000  1.20248             0               0
#> 4     -190.9453 -241.4798  3.51737             0               0
#> 5     -283.5938 -237.2745  3.54552             0               0
#> 6     -232.2461 -245.5948  3.69495             0               0
#>           lastchanged exportlimit importlimit marginalloss exportgenconid
#> 1 2026/12/13 21:25:01   331.14782        -460      0.98132    V::N_NIL_O2
#> 2 2026/12/13 21:30:03   430.91104        -460      0.96279    V::N_NIL_V2
#> 3 2026/12/13 21:35:03   494.60432        -460      0.97305    V::N_NIL_V2
#> 4 2026/12/13 21:40:02         500        -460       0.9555        V:S_500
#> 5 2026/12/13 21:45:03         500        -460      0.95462        V:S_500
#> 6 2026/12/13 21:50:02   181.57309        -460      0.95554    V::N_NIL_V2
#>   importgenconid fcasexportlimit fcasimportlimit local_price_adjustment_export
#> 1        S:V_460             950            -850                             0
#> 2        S:V_460             950            -850                             0
#> 3        S:V_460             950            -850                             0
#> 4        S:V_460             950            -850                             0
#> 5        S:V_460             950            -850                             0
#> 6        S:V_460             950            -850                             0
#>   locally_constrained_export local_price_adjustment_import
#> 1                          0                        -30.94
#> 2                          0                        -19.05
#> 3                          0                        -28.24
#> 4                          0                        -18.36
#> 5                          0                        -16.89
#> 6                          0                        -17.89
#>   locally_constrained_import
#> 1                          1
#> 2                          1
#> 3                          1
#> 4                          1
#> 5                          1
#> 6                          1
options(op)
# }
```
