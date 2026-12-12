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
#> # Retrieved: 2026-12-12 16:48 UTC 
#> # Rows: 6  Cols: 22
#> 
#>        settlementdate runno interconnectorid dispatchinterval intervention
#> 1 2026-12-13 01:50:00     1             V-SA      20261212262            0
#> 2 2026-12-13 01:55:00     1             V-SA      20261212263            0
#> 3 2026-12-13 02:00:00     1             V-SA      20261212264            0
#> 4 2026-12-13 02:05:00     1             V-SA      20261212265            0
#> 5 2026-12-13 02:10:00     1             V-SA      20261212266            0
#> 6 2026-12-13 02:15:00     1             V-SA      20261212267            0
#>   meteredmwflow   mwflow mwlosses marginalvalue violationdegree
#> 1      366.1250 310.6285 18.15099             0               0
#> 2      335.9844 349.1275 22.53874             0               0
#> 3      353.8438 305.2523 17.76442             0               0
#> 4      301.3828 314.2445 18.67238             0               0
#> 5      312.5469 350.2279 22.91664             0               0
#> 6      341.5703 289.6030 16.49558             0               0
#>           lastchanged exportlimit importlimit marginalloss exportgenconid
#> 1 2026/12/13 01:45:02         500        -460      1.10284        V:S_500
#> 2 2026/12/13 01:50:02         500        -460      1.11712        V:S_500
#> 3 2026/12/13 01:55:01         500        -460      1.10334        V:S_500
#> 4 2026/12/13 02:00:03         500        -460      1.10344        V:S_500
#> 5 2026/12/13 02:05:03         500        -460      1.11794        V:S_500
#> 6 2026/12/13 02:10:02         500        -460      1.09992        V:S_500
#>   importgenconid fcasexportlimit fcasimportlimit local_price_adjustment_export
#> 1        S:V_460             950            -850                             0
#> 2        S:V_460             950            -850                             0
#> 3        S:V_460             950            -850                             0
#> 4        S:V_460             950            -850                             0
#> 5        S:V_460             950            -850                             0
#> 6        S:V_460             950            -850                             0
#>   locally_constrained_export local_price_adjustment_import
#> 1                          0                          5.55
#> 2                          0                         11.41
#> 3                          0                          12.3
#> 4                          0                          14.1
#> 5                          0                          5.63
#> 6                          0                         26.62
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
