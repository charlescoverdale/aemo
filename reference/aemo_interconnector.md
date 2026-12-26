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
#> # Retrieved: 2026-12-26 18:23 UTC 
#> # Rows: 6  Cols: 22
#> 
#>        settlementdate runno interconnectorid dispatchinterval intervention
#> 1 2026-12-27 03:25:00     1             V-SA      20261226281            0
#> 2 2026-12-27 03:30:00     1             V-SA      20261226282            0
#> 3 2026-12-27 03:35:00     1             V-SA      20261226283            0
#> 4 2026-12-27 03:40:00     1             V-SA      20261226284            0
#> 5 2026-12-27 03:45:00     1             V-SA      20261226285            0
#> 6 2026-12-27 03:50:00     1             V-SA      20261226286            0
#>   meteredmwflow   mwflow mwlosses marginalvalue violationdegree
#> 1      380.6367 394.7770 27.38926             0               0
#> 2      394.0312 387.8570 26.52307             0               0
#> 3      390.6797 386.4594 26.16637             0               0
#> 4      395.1484 414.0022 29.69101             0               0
#> 5      406.3125 380.2334 25.31364             0               0
#> 6      378.4062 377.3674 25.08091             0               0
#>           lastchanged exportlimit importlimit marginalloss  exportgenconid
#> 1 2026/12/27 03:20:02         600        -600      1.12905 V:S_600_HY_TEST
#> 2 2026/12/27 03:25:02         600        -600      1.12455 V:S_600_HY_TEST
#> 3 2026/12/27 03:30:01         600        -600      1.12398 V:S_600_HY_TEST
#> 4 2026/12/27 03:35:02         600        -600      1.13331 V:S_600_HY_TEST
#> 5 2026/12/27 03:40:02         600        -600       1.1236 V:S_600_HY_TEST
#> 6 2026/12/27 03:45:02         600        -600       1.1239 V:S_600_HY_TEST
#>    importgenconid fcasexportlimit fcasimportlimit local_price_adjustment_export
#> 1 S:V_600_HY_TEST             950            -850                             0
#> 2 S:V_600_HY_TEST             950            -850                             0
#> 3 S:V_600_HY_TEST             950            -850                             0
#> 4 S:V_600_HY_TEST             950            -850                             0
#> 5 S:V_600_HY_TEST             950            -850                             0
#> 6 S:V_600_HY_TEST             950            -850                             0
#>   locally_constrained_export local_price_adjustment_import
#> 1                          0                          2.65
#> 2                          0                          2.34
#> 3                          0                          2.49
#> 4                          0                          2.15
#> 5                          0                          2.57
#> 6                          0                          2.95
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
