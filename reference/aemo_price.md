# Wholesale electricity prices

Returns 5-minute dispatch prices or 30-minute trading prices for a NEM
region over a specified window. Filters intervention runs by default so
the returned prices are the market clearing prices used in settlement.

## Usage

``` r
aemo_price(
  region,
  start,
  end,
  interval = c("5min", "30min"),
  market = c("energy", "fcas"),
  intervention = FALSE
)
```

## Source

AEMO NEMweb
<https://www.aemo.com.au/energy-systems/electricity/national-electricity-market-nem/data-nem/market-data-nemweb>,
AEMO Copyright Permissions Notice.

## Arguments

- region:

  One of `"NSW1"`, `"QLD1"`, `"SA1"`, `"TAS1"`, `"VIC1"`. Accepts a
  vector.

- start, end:

  Start and end times (inclusive). Character (parsed as AEST) or
  `POSIXct`.

- interval:

  One of `"5min"` (default) or `"30min"`.

- market:

  One of `"energy"` (default, returns RRP) or `"fcas"` (returns the FCAS
  service RRPs).

- intervention:

  Logical. `FALSE` (default) returns only the market pricing run; `TRUE`
  returns both market and physical runs, with the `intervention` column
  preserved.

## Value

An `aemo_tbl`. Key columns include `settlementdate` (POSIXct AEST),
`regionid`, `rrp` (AUD/MWh, energy) or the FCAS service RRPs (AUD/MW),
and `intervention`.

## Details

**Timestamps** are AEST (UTC+10, no daylight savings) to match AEMO's
market clock. See the package-level documentation for the period-ending
timestamp convention (a row stamped 00:05 is the 5-minute period ending
at 00:05).

**Intervention.** `DISPATCHPRICE` contains both market pricing runs
(`INTERVENTION = 0`) and physical / intervention runs
(`INTERVENTION = 1`). The default filters to market runs. Pass
`intervention = TRUE` to get both.

**30-minute settlement and the 5MS transition.** Before 1 October 2021
the NEM settled on 30-minute trading prices from `TRADINGPRICE`
(TRADINGIS). On 1 October 2021 five-minute settlement (5MS) commenced
and settlement moved to native 5-minute prices. When
`interval = "30min"`:

- For the pre-5MS period (`start < 2021-10-01`): prices are read from
  TRADINGIS (`TRADINGPRICE`).

- For the post-5MS period: prices are derived by taking the arithmetic
  mean of the six 5-minute dispatch prices within each 30-minute trading
  interval, consistent with how AEMO calculates the `TRADINGPRICE`
  column in TradingIS post-5MS.

**Data availability.** NEMweb holds the 5-minute dispatch files in its
Current directory for only about two days, and daily (dispatch) or
weekly (trading) rollups in its Archive for about 13 months. Each day of
a query is read from an Archive rollup when one exists and from Current
files otherwise. For queries older than the Archive window, use
[`aemo_nemweb_download()`](https://charlescoverdale.github.io/aemo/reference/aemo_nemweb_download.md)
with an MMSDM URL directly.

## See also

Other price:
[`aemo_fcas()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  now <- Sys.time()
  p <- aemo_price("NSW1", now - 3600, now)
  head(p)
})
#> ℹ Downloading <https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_…
#> ✔ Downloading <https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_…
#> 
#> # aemo_tbl: AEMO 5min energy price NSW1
#> # Source:   https://nemweb.com.au
#> # Licence:  AEMO Copyright Permissions Notice
#> # Retrieved: 2026-12-15 20:03 UTC 
#> # Rows: 6  Cols: 66
#> 
#>        settlementdate runno regionid dispatchinterval intervention      rrp eep
#> 1 2026-12-16 05:05:00     1     NSW1      20261216013            0 160.8844   0
#> 2 2026-12-16 05:10:00     1     NSW1      20261216014            0 164.0422   0
#> 3 2026-12-16 05:15:00     1     NSW1      20261216015            0 163.0000   0
#> 4 2026-12-16 05:20:00     1     NSW1      20261216016            0 159.8500   0
#> 5 2026-12-16 05:25:00     1     NSW1      20261216017            0 157.0000   0
#> 6 2026-12-16 05:30:00     1     NSW1      20261216018            0 140.0000   0
#>         rop apcflag marketsuspendedflag         lastchanged raise6secrrp
#> 1 160.88445       0                   0 2026/12/16 05:00:02         0.03
#> 2 164.04218       0                   0 2026/12/16 05:05:03         0.03
#> 3       163       0                   0 2026/12/16 05:10:02         0.02
#> 4    159.85       0                   0 2026/12/16 05:15:02         0.02
#> 5       157       0                   0 2026/12/16 05:20:01         0.04
#> 6       140       0                   0 2026/12/16 05:25:01         0.04
#>   raise6secrop raise6secapcflag raise60secrrp raise60secrop raise60secapcflag
#> 1         0.03                0          0.02          0.02                 0
#> 2         0.03                0          0.02          0.02                 0
#> 3         0.02                0          0.02          0.02                 0
#> 4         0.02                0          0.02          0.02                 0
#> 5         0.04                0          0.02          0.02                 0
#> 6         0.04                0          0.02          0.02                 0
#>   raise5minrrp raise5minrop raise5minapcflag raiseregrrp raiseregrop
#> 1         0.01         0.01                0        7.80         7.8
#> 2         0.01         0.01                0        2.40         2.4
#> 3         0.01         0.01                0        0.50         0.5
#> 4         0.01         0.01                0        2.34        2.34
#> 5         0.01         0.01                0        3.45        3.45
#> 6         0.01         0.01                0        2.40         2.4
#>   raiseregapcflag lower6secrrp lower6secrop lower6secapcflag lower60secrrp
#> 1               0         0.00            0                0          0.01
#> 2               0         0.01         0.01                0          0.01
#> 3               0         0.00            0                0          0.01
#> 4               0         0.01         0.01                0          0.01
#> 5               0         0.01         0.01                0          0.01
#> 6               0         0.01         0.01                0          0.01
#>   lower60secrop lower60secapcflag lower5minrrp lower5minrop lower5minapcflag
#> 1          0.01                 0         0.01         0.01                0
#> 2          0.01                 0         0.01         0.01                0
#> 3          0.01                 0         0.00            0                0
#> 4          0.01                 0         0.01         0.01                0
#> 5          0.01                 0         0.01         0.01                0
#> 6          0.01                 0         0.01         0.01                0
#>   lowerregrrp lowerregrop lowerregapcflag price_status pre_ap_energy_price
#> 1        3.99        3.99               0         FIRM            160.8844
#> 2        1.48        1.48               0         FIRM            164.0422
#> 3        0.50         0.5               0         FIRM            163.0000
#> 4        5.99        5.99               0         FIRM            159.8500
#> 5        3.99        3.99               0         FIRM            157.0000
#> 6        1.30         1.3               0         FIRM            140.0000
#>   pre_ap_raise6_price pre_ap_raise60_price pre_ap_raise5min_price
#> 1                0.03                 0.02                   0.01
#> 2                0.03                 0.02                   0.01
#> 3                0.02                 0.02                   0.01
#> 4                0.02                 0.02                   0.01
#> 5                0.04                 0.02                   0.01
#> 6                0.04                 0.02                   0.01
#>   pre_ap_raisereg_price pre_ap_lower6_price pre_ap_lower60_price
#> 1                  7.80                0.00                 0.01
#> 2                  2.40                0.01                 0.01
#> 3                  0.50                0.00                 0.01
#> 4                  2.34                0.01                 0.01
#> 5                  3.45                0.01                 0.01
#> 6                  2.40                0.01                 0.01
#>   pre_ap_lower5min_price pre_ap_lowerreg_price raise1secrrp raise1secrop
#> 1                   0.01                  3.99         0.01         0.01
#> 2                   0.01                  1.48         0.01         0.01
#> 3                   0.00                  0.50         0.01         0.01
#> 4                   0.01                  5.99         0.01         0.01
#> 5                   0.01                  3.99         0.01         0.01
#> 6                   0.01                  1.30         0.01         0.01
#>   raise1secapcflag lower1secrrp lower1secrop lower1secapcflag
#> 1                0            0            0                0
#> 2                0            0            0                0
#> 3                0            0            0                0
#> 4                0            0            0                0
#> 5                0            0            0                0
#> 6                0            0            0                0
#>   pre_ap_raise1_price pre_ap_lower1_price cumul_pre_ap_energy_price
#> 1                0.01                   0                  247934.6
#> 2                0.01                   0                  248014.7
#> 3                0.01                   0                  248109.8
#> 4                0.01                   0                  248202.8
#> 5                0.01                   0                  248286.5
#> 6                0.01                   0                  248338.8
#>   cumul_pre_ap_raise6_price cumul_pre_ap_raise60_price
#> 1                     52.76                      46.69
#> 2                     52.70                      46.67
#> 3                     52.68                      46.65
#> 4                     52.68                      46.66
#> 5                     52.63                      46.64
#> 6                     52.66                      46.65
#>   cumul_pre_ap_raise5min_price cumul_pre_ap_raisereg_price
#> 1                        22.12                    8141.563
#> 2                        22.11                    8139.273
#> 3                        22.11                    8139.763
#> 4                        22.11                    8142.003
#> 5                        22.11                    8145.443
#> 6                        22.11                    8147.833
#>   cumul_pre_ap_lower6_price cumul_pre_ap_lower60_price
#> 1                     34.43                      67.01
#> 2                     34.43                      67.01
#> 3                     34.42                      67.01
#> 4                     34.42                      67.01
#> 5                     34.42                      67.01
#> 6                     34.42                      67.01
#>   cumul_pre_ap_lower5min_price cumul_pre_ap_lowerreg_price
#> 1                     52.02395                    3085.235
#> 2                     52.02395                    3082.926
#> 3                     52.02395                    3079.266
#> 4                     52.03395                    3084.256
#> 5                     52.04395                    3083.256
#> 6                     52.05395                    3082.556
#>   cumul_pre_ap_raise1_price cumul_pre_ap_lower1_price ocd_status mii_status
#> 1                     27.21                      1.12    NOT_OCD    NOT_MII
#> 2                     27.18                      1.12    NOT_OCD    NOT_MII
#> 3                     27.17                      1.12    NOT_OCD    NOT_MII
#> 4                     27.16                      1.12    NOT_OCD    NOT_MII
#> 5                     27.16                      1.12    NOT_OCD    NOT_MII
#> 6                     27.13                      1.12    NOT_OCD    NOT_MII
options(op)
# }
```
