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
#> # Retrieved: 2026-12-12 15:49 UTC 
#> # Rows: 6  Cols: 22
#> 
#>        settlementdate runno interconnectorid dispatchinterval intervention
#> 1 2026-12-13 00:50:00     1             V-SA      20261212250            0
#> 2 2026-12-13 00:55:00     1             V-SA      20261212251            0
#> 3 2026-12-13 01:00:00     1             V-SA      20261212252            0
#> 4 2026-12-13 01:05:00     1             V-SA      20261212253            0
#> 5 2026-12-13 01:10:00     1             V-SA      20261212254            0
#> 6 2026-12-13 01:15:00     1             V-SA      20261212255            0
#>   meteredmwflow   mwflow mwlosses marginalvalue violationdegree
#> 1      272.3594 258.2083 13.42037             0               0
#> 2      243.3398 272.4810 14.57573             0               0
#> 3      274.5938 300.4405 17.32251             0               0
#> 4      328.1719 353.9353 23.16913             0               0
#> 5      343.7969 346.6605 22.28618             0               0
#> 6      366.1250 405.0000 28.81967             0               0
#>           lastchanged exportlimit importlimit marginalloss exportgenconid
#> 1 2026/12/13 00:45:03         500        -460      1.09037        V:S_500
#> 2 2026/12/13 00:50:02         500        -460      1.09427        V:S_500
#> 3 2026/12/13 00:55:02         500        -460      1.10345        V:S_500
#> 4 2026/12/13 01:00:03         500        -460      1.11743        V:S_500
#> 5 2026/12/13 01:05:02         500        -460      1.11718        V:S_500
#> 6 2026/12/13 01:10:02         500        -460      1.13402        V:S_500
#>   importgenconid fcasexportlimit fcasimportlimit local_price_adjustment_export
#> 1        S:V_460             950            -850                             0
#> 2        S:V_460             950            -850                             0
#> 3        S:V_460             950            -850                             0
#> 4        S:V_460             950            -850                             0
#> 5        S:V_460             950            -850                             0
#> 6        S:V_460             950            -850                             0
#>   locally_constrained_export local_price_adjustment_import
#> 1                          0                          5.57
#> 2                          0                        -12.41
#> 3                          0                          -5.4
#> 4                          0                         -6.03
#> 5                          0                          -5.6
#> 6                          0                         -4.22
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
