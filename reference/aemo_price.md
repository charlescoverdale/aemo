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
#> # aemo_tbl: AEMO 5min energy price NSW1
#> # Source:   https://nemweb.com.au
#> # Licence:  AEMO Copyright Permissions Notice
#> # Retrieved: 2026-12-12 16:49 UTC 
#> # Rows: 6  Cols: 66
#> 
#>        settlementdate runno regionid dispatchinterval intervention      rrp eep
#> 1 2026-12-13 01:50:00     1     NSW1      20261212262            0 156.8467   0
#> 2 2026-12-13 01:55:00     1     NSW1      20261212263            0 200.0000   0
#> 3 2026-12-13 02:00:00     1     NSW1      20261212264            0 145.6734   0
#> 4 2026-12-13 02:05:00     1     NSW1      20261212265            0 161.1824   0
#> 5 2026-12-13 02:10:00     1     NSW1      20261212266            0 157.5506   0
#> 6 2026-12-13 02:15:00     1     NSW1      20261212267            0 166.8636   0
#>         rop apcflag marketsuspendedflag         lastchanged raise6secrrp
#> 1 156.84671       0                   0 2026/12/13 01:45:02         0.02
#> 2       200       0                   0 2026/12/13 01:50:02         0.02
#> 3 145.67337       0                   0 2026/12/13 01:55:01         0.03
#> 4 161.18235       0                   0 2026/12/13 02:00:03         0.02
#> 5 157.55062       0                   0 2026/12/13 02:05:03         0.02
#> 6 166.86355       0                   0 2026/12/13 02:10:02         0.02
#>   raise6secrop raise6secapcflag raise60secrrp raise60secrop raise60secapcflag
#> 1         0.02                0          0.02          0.02                 0
#> 2         0.02                0          0.02          0.02                 0
#> 3         0.03                0          0.02          0.02                 0
#> 4         0.02                0          0.02          0.02                 0
#> 5         0.02                0          0.02          0.02                 0
#> 6         0.02                0          0.02          0.02                 0
#>   raise5minrrp raise5minrop raise5minapcflag raiseregrrp raiseregrop
#> 1         0.01         0.01                0        4.98        4.98
#> 2         0.01         0.01                0        4.98        4.98
#> 3         0.01         0.01                0        4.98        4.98
#> 4         0.01         0.01                0        4.98        4.98
#> 5         0.01         0.01                0        4.98        4.98
#> 6         0.01         0.01                0        7.80         7.8
#>   raiseregapcflag lower6secrrp lower6secrop lower6secapcflag lower60secrrp
#> 1               0         0.01         0.01                0          0.01
#> 2               0         0.01         0.01                0          0.01
#> 3               0         0.01         0.01                0          0.01
#> 4               0         0.01         0.01                0          0.01
#> 5               0         0.01         0.01                0          0.01
#> 6               0         0.01         0.01                0          0.01
#>   lower60secrop lower60secapcflag lower5minrrp lower5minrop lower5minapcflag
#> 1          0.01                 0         0.01         0.01                0
#> 2          0.01                 0         0.01         0.01                0
#> 3          0.01                 0         0.01         0.01                0
#> 4          0.01                 0         0.01         0.01                0
#> 5          0.01                 0         0.01         0.01                0
#> 6          0.01                 0         0.01         0.01                0
#>   lowerregrrp lowerregrop lowerregapcflag price_status pre_ap_energy_price
#> 1        1.20         1.2               0         FIRM            156.8467
#> 2        1.00           1               0         FIRM            200.0000
#> 3        0.37        0.37               0         FIRM            145.6734
#> 4        1.00           1               0         FIRM            161.1824
#> 5        1.00           1               0         FIRM            157.5506
#> 6        0.37        0.37               0         FIRM            166.8636
#>   pre_ap_raise6_price pre_ap_raise60_price pre_ap_raise5min_price
#> 1                0.02                 0.02                   0.01
#> 2                0.02                 0.02                   0.01
#> 3                0.03                 0.02                   0.01
#> 4                0.02                 0.02                   0.01
#> 5                0.02                 0.02                   0.01
#> 6                0.02                 0.02                   0.01
#>   pre_ap_raisereg_price pre_ap_lower6_price pre_ap_lower60_price
#> 1                  4.98                0.01                 0.01
#> 2                  4.98                0.01                 0.01
#> 3                  4.98                0.01                 0.01
#> 4                  4.98                0.01                 0.01
#> 5                  4.98                0.01                 0.01
#> 6                  7.80                0.01                 0.01
#>   pre_ap_lower5min_price pre_ap_lowerreg_price raise1secrrp raise1secrop
#> 1                   0.01                  1.20         0.01         0.01
#> 2                   0.01                  1.00         0.01         0.01
#> 3                   0.01                  0.37         0.01         0.01
#> 4                   0.01                  1.00         0.01         0.01
#> 5                   0.01                  1.00         0.01         0.01
#> 6                   0.01                  0.37         0.01         0.01
#>   raise1secapcflag lower1secrrp lower1secrop lower1secapcflag
#> 1                0            0            0                0
#> 2                0            0            0                0
#> 3                0            0            0                0
#> 4                0            0            0                0
#> 5                0            0            0                0
#> 6                0            0            0                0
#>   pre_ap_raise1_price pre_ap_lower1_price cumul_pre_ap_energy_price
#> 1                0.01                   0                  212876.3
#> 2                0.01                   0                  212885.9
#> 3                0.01                   0                  212869.7
#> 4                0.01                   0                  212866.8
#> 5                0.01                   0                  212824.4
#> 6                0.01                   0                  212829.3
#>   cumul_pre_ap_raise6_price cumul_pre_ap_raise60_price
#> 1                   67.4664                      61.29
#> 2                   67.3964                      61.27
#> 3                   67.3364                      61.21
#> 4                   67.2664                      61.18
#> 5                   67.1964                      61.11
#> 6                   67.1264                      61.04
#>   cumul_pre_ap_raise5min_price cumul_pre_ap_raisereg_price
#> 1                        25.66                    6932.363
#> 2                        25.65                    6933.883
#> 3                        25.64                    6935.403
#> 4                        25.63                    6935.403
#> 5                        25.60                    6936.923
#> 6                        25.59                    6939.743
#>   cumul_pre_ap_lower6_price cumul_pre_ap_lower60_price
#> 1                     37.78                   105.1185
#> 2                     37.78                   105.1185
#> 3                     37.78                   105.1185
#> 4                     37.78                   105.1185
#> 5                     37.78                   105.1085
#> 6                     37.78                   105.0986
#>   cumul_pre_ap_lower5min_price cumul_pre_ap_lowerreg_price
#> 1                     81.20208                    3342.209
#> 2                     81.20208                    3341.029
#> 3                     81.20208                    3340.199
#> 4                     81.20208                    3337.449
#> 5                     81.20208                    3337.449
#> 6                     81.20208                    3335.639
#>   cumul_pre_ap_raise1_price cumul_pre_ap_lower1_price ocd_status mii_status
#> 1                     32.51                      3.52    NOT_OCD    NOT_MII
#> 2                     32.50                      3.52    NOT_OCD    NOT_MII
#> 3                     32.49                      3.52    NOT_OCD    NOT_MII
#> 4                     32.48                      3.52    NOT_OCD    NOT_MII
#> 5                     32.46                      3.52    NOT_OCD    NOT_MII
#> 6                     32.45                      3.52    NOT_OCD    NOT_MII
options(op)
# }
```
