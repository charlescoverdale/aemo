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
#> # Retrieved: 2026-12-12 15:50 UTC 
#> # Rows: 6  Cols: 66
#> 
#>        settlementdate runno regionid dispatchinterval intervention      rrp eep
#> 1 2026-12-13 00:55:00     1     NSW1      20261212251            0 161.8900   0
#> 2 2026-12-13 01:00:00     1     NSW1      20261212252            0 154.8482   0
#> 3 2026-12-13 01:05:00     1     NSW1      20261212253            0 151.7463   0
#> 4 2026-12-13 01:10:00     1     NSW1      20261212254            0 150.7220   0
#> 5 2026-12-13 01:15:00     1     NSW1      20261212255            0 152.6170   0
#> 6 2026-12-13 01:20:00     1     NSW1      20261212256            0 156.0957   0
#>         rop apcflag marketsuspendedflag         lastchanged raise6secrrp
#> 1    161.89       0                   0 2026/12/13 00:50:02         0.04
#> 2 154.84822       0                   0 2026/12/13 00:55:02         0.04
#> 3 151.74629       0                   0 2026/12/13 01:00:03         0.04
#> 4   150.722       0                   0 2026/12/13 01:05:02         0.04
#> 5 152.61702       0                   0 2026/12/13 01:10:02         0.04
#> 6 156.09572       0                   0 2026/12/13 01:15:02         0.03
#>   raise6secrop raise6secapcflag raise60secrrp raise60secrop raise60secapcflag
#> 1         0.04                0          0.02          0.02                 0
#> 2         0.04                0          0.04          0.04                 0
#> 3         0.04                0          0.02          0.02                 0
#> 4         0.04                0          0.02          0.02                 0
#> 5         0.04                0          0.02          0.02                 0
#> 6         0.03                0          0.02          0.02                 0
#>   raise5minrrp raise5minrop raise5minapcflag raiseregrrp raiseregrop
#> 1         0.01         0.01                0        5.00           5
#> 2         0.01         0.01                0        7.80         7.8
#> 3         0.01         0.01                0        4.98        4.98
#> 4         0.01         0.01                0        4.98        4.98
#> 5         0.01         0.01                0        4.98        4.98
#> 6         0.01         0.01                0        4.98        4.98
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
#> 1        1.05        1.05               0         FIRM            161.8900
#> 2        1.00           1               0         FIRM            154.8482
#> 3        1.03        1.03               0         FIRM            151.7463
#> 4        1.00           1               0         FIRM            150.7220
#> 5        1.05        1.05               0         FIRM            152.6170
#> 6        1.00           1               0         FIRM            156.0957
#>   pre_ap_raise6_price pre_ap_raise60_price pre_ap_raise5min_price
#> 1                0.04                 0.02                   0.01
#> 2                0.04                 0.04                   0.01
#> 3                0.04                 0.02                   0.01
#> 4                0.04                 0.02                   0.01
#> 5                0.04                 0.02                   0.01
#> 6                0.03                 0.02                   0.01
#>   pre_ap_raisereg_price pre_ap_lower6_price pre_ap_lower60_price
#> 1                  5.00                0.01                 0.01
#> 2                  7.80                0.01                 0.01
#> 3                  4.98                0.01                 0.01
#> 4                  4.98                0.01                 0.01
#> 5                  4.98                0.01                 0.01
#> 6                  4.98                0.01                 0.01
#>   pre_ap_lower5min_price pre_ap_lowerreg_price raise1secrrp raise1secrop
#> 1                   0.01                  1.05         0.01         0.01
#> 2                   0.01                  1.00         0.01         0.01
#> 3                   0.01                  1.03         0.01         0.01
#> 4                   0.01                  1.00         0.01         0.01
#> 5                   0.01                  1.05         0.01         0.01
#> 6                   0.01                  1.00         0.01         0.01
#>   raise1secapcflag lower1secrrp lower1secrop lower1secapcflag
#> 1                0            0            0                0
#> 2                0            0            0                0
#> 3                0            0            0                0
#> 4                0            0            0                0
#> 5                0            0            0                0
#> 6                0            0            0                0
#>   pre_ap_raise1_price pre_ap_lower1_price cumul_pre_ap_energy_price
#> 1                0.01                   0                  213109.7
#> 2                0.01                   0                  213080.6
#> 3                0.01                   0                  213037.1
#> 4                0.01                   0                  213026.0
#> 5                0.01                   0                  212978.6
#> 6                0.01                   0                  212972.9
#>   cumul_pre_ap_raise6_price cumul_pre_ap_raise60_price
#> 1                   67.7064                      61.66
#> 2                   67.7064                      61.66
#> 3                   67.7064                      61.65
#> 4                   67.7064                      61.63
#> 5                   67.7064                      61.63
#> 6                   67.6864                      61.56
#>   cumul_pre_ap_raise5min_price cumul_pre_ap_raisereg_price
#> 1                        25.70                    6892.253
#> 2                        25.70                    6900.043
#> 3                        25.70                    6900.023
#> 4                        25.70                    6904.993
#> 5                        25.70                    6904.993
#> 6                        25.69                    6902.573
#>   cumul_pre_ap_lower6_price cumul_pre_ap_lower60_price
#> 1                     37.78                   105.1385
#> 2                     37.78                   105.1385
#> 3                     37.78                   105.1286
#> 4                     37.78                   105.1286
#> 5                     37.78                   105.1286
#> 6                     37.78                   105.1286
#>   cumul_pre_ap_lower5min_price cumul_pre_ap_lowerreg_price
#> 1                     81.20208                    3353.849
#> 2                     81.20208                    3353.859
#> 3                     81.20208                    3353.689
#> 4                     81.20208                    3350.699
#> 5                     81.20208                    3350.549
#> 6                     81.20208                    3350.519
#>   cumul_pre_ap_raise1_price cumul_pre_ap_lower1_price ocd_status mii_status
#> 1                     32.62                      3.52    NOT_OCD    NOT_MII
#> 2                     32.61                      3.52    NOT_OCD    NOT_MII
#> 3                     32.60                      3.52    NOT_OCD    NOT_MII
#> 4                     32.59                      3.52    NOT_OCD    NOT_MII
#> 5                     32.58                      3.52    NOT_OCD    NOT_MII
#> 6                     32.57                      3.52    NOT_OCD    NOT_MII
options(op)
# }
```
