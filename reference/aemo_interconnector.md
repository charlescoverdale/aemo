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
#> # Retrieved: 2026-12-15 20:01 UTC 
#> # Rows: 6  Cols: 22
#> 
#>        settlementdate runno interconnectorid dispatchinterval intervention
#> 1 2026-12-16 05:05:00     1             V-SA      20261216013            0
#> 2 2026-12-16 05:10:00     1             V-SA      20261216014            0
#> 3 2026-12-16 05:15:00     1             V-SA      20261216015            0
#> 4 2026-12-16 05:20:00     1             V-SA      20261216016            0
#> 5 2026-12-16 05:25:00     1             V-SA      20261216017            0
#> 6 2026-12-16 05:30:00     1             V-SA      20261216018            0
#>   meteredmwflow    mwflow mwlosses marginalvalue violationdegree
#> 1     -369.5078 -350.1315  9.49050             0               0
#> 2     -353.8828 -315.0960  7.32561             0               0
#> 3     -332.6719 -325.2903  8.40365             0               0
#> 4     -349.4141 -355.7505 10.72289             0               0
#> 5     -352.7656 -375.8902 12.30624             0               0
#> 6     -371.7422 -311.2089  7.66232             0               0
#>           lastchanged exportlimit importlimit marginalloss exportgenconid
#> 1 2026/12/16 05:00:02   475.20857  -571.36348      0.93144 V^^S_HYSE_MAXG
#> 2 2026/12/16 05:05:03   470.89956        -600      0.93803 V^^S_HYSE_MAXG
#> 3 2026/12/16 05:10:02   464.00576        -600      0.93323 V^^S_HYSE_MAXG
#> 4 2026/12/16 05:15:02    460.1619  -595.28166      0.92572 V^^S_HYSE_MAXG
#> 5 2026/12/16 05:20:01   461.93911   -594.0935      0.92217 V^^S_HYSE_MAXG
#> 6 2026/12/16 05:25:01    465.0614        -600      0.93627 V^^S_HYSE_MAXG
#>    importgenconid fcasexportlimit fcasimportlimit local_price_adjustment_export
#> 1    S_VN_700_LKB             950            -850                             0
#> 2 S:V_600_HY_TEST             950            -850                             0
#> 3 S:V_600_HY_TEST             950            -850                             0
#> 4    S_VN_700_LKB             950            -850                             0
#> 5    S_VN_700_LKB             950            -850                             0
#> 6 S:V_600_HY_TEST             950            -850                             0
#>   locally_constrained_export local_price_adjustment_import
#> 1                          0                         -7.29
#> 2                          0                         -7.56
#> 3                          0                          -7.3
#> 4                          0                         -7.05
#> 5                          0                         -7.42
#> 6                          0                         -6.44
#>   locally_constrained_import
#> 1                          2
#> 2                          2
#> 3                          2
#> 4                          2
#> 5                          2
#> 6                          2
options(op)
# }
```
