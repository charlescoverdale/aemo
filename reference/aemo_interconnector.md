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
#> # Retrieved: 2026-12-02 20:22 UTC 
#> # Rows: 6  Cols: 22
#> 
#>        settlementdate runno interconnectorid dispatchinterval intervention
#> 1 2026-12-03 05:25:00     1             V-SA      20261203017            0
#> 2 2026-12-03 05:30:00     1             V-SA      20261203018            0
#> 3 2026-12-03 05:35:00     1             V-SA      20261203019            0
#> 4 2026-12-03 05:40:00     1             V-SA      20261203020            0
#> 5 2026-12-03 05:45:00     1             V-SA      20261203021            0
#> 6 2026-12-03 05:50:00     1             V-SA      20261203022            0
#>   meteredmwflow   mwflow mwlosses marginalvalue violationdegree
#> 1      284.6406 355.0876 20.56300             0               0
#> 2      354.9609 346.4077 19.09712             0               0
#> 3      354.9609 416.8916 27.08351             0               0
#> 4      413.0078 430.6429 28.55254             0               0
#> 5      417.4688 479.6064 34.89184             0               0
#> 6      466.5859 481.9852 35.44702             0               0
#>           lastchanged exportlimit importlimit marginalloss  exportgenconid
#> 1 2026/12/03 05:20:02         600        -600      1.10879 V:S_600_HY_TEST
#> 2 2026/12/03 05:25:03         600        -600      1.10694 V:S_600_HY_TEST
#> 3 2026/12/03 05:30:02         600        -600      1.12519 V:S_600_HY_TEST
#> 4 2026/12/03 05:35:02         600        -600      1.12908 V:S_600_HY_TEST
#> 5 2026/12/03 05:40:01         600        -600      1.14257 V:S_600_HY_TEST
#> 6 2026/12/03 05:45:02         600        -600       1.1476 V:S_600_HY_TEST
#>    importgenconid fcasexportlimit fcasimportlimit local_price_adjustment_export
#> 1 S:V_600_HY_TEST             950            -850                             0
#> 2 S:V_600_HY_TEST             950            -850                             0
#> 3 S:V_600_HY_TEST             950            -850                             0
#> 4 S:V_600_HY_TEST             950            -850                             0
#> 5 S:V_600_HY_TEST             950            -850                             0
#> 6 S:V_600_HY_TEST             950            -850                             0
#>   locally_constrained_export local_price_adjustment_import
#> 1                          0                          -0.2
#> 2                          0                          8.98
#> 3                          0                          4.91
#> 4                          0                          8.54
#> 5                          0                          7.16
#> 6                          0                          5.79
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
