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
#> # Retrieved: 2026-12-13 12:27 UTC 
#> # Rows: 6  Cols: 66
#> 
#>        settlementdate runno regionid dispatchinterval intervention      rrp eep
#> 1 2026-12-13 21:30:00     1     NSW1      20261213210            0 161.8700   0
#> 2 2026-12-13 21:35:00     1     NSW1      20261213211            0 155.4190   0
#> 3 2026-12-13 21:40:00     1     NSW1      20261213212            0 143.0000   0
#> 4 2026-12-13 21:45:00     1     NSW1      20261213213            0 161.8700   0
#> 5 2026-12-13 21:50:00     1     NSW1      20261213214            0 140.6214   0
#> 6 2026-12-13 21:55:00     1     NSW1      20261213215            0 149.7660   0
#>         rop apcflag marketsuspendedflag         lastchanged raise6secrrp
#> 1    161.87       0                   0 2026/12/13 21:25:01         0.02
#> 2 155.41901       0                   0 2026/12/13 21:30:03         0.02
#> 3       143       0                   0 2026/12/13 21:35:03         0.04
#> 4    161.87       0                   0 2026/12/13 21:40:02         0.02
#> 5 140.62143       0                   0 2026/12/13 21:45:03         0.02
#> 6   149.766       0                   0 2026/12/13 21:50:02         0.02
#>   raise6secrop raise6secapcflag raise60secrrp raise60secrop raise60secapcflag
#> 1         0.02                0          0.02          0.02                 0
#> 2         0.02                0          0.02          0.02                 0
#> 3         0.04                0          0.02          0.02                 0
#> 4         0.02                0          0.02          0.02                 0
#> 5         0.02                0          0.02          0.02                 0
#> 6         0.02                0          0.02          0.02                 0
#>   raise5minrrp raise5minrop raise5minapcflag raiseregrrp raiseregrop
#> 1         0.01         0.01                0        5.00           5
#> 2         0.01         0.01                0        3.45        3.45
#> 3         0.01         0.01                0        3.45        3.45
#> 4         0.01         0.01                0        2.40         2.4
#> 5         0.01         0.01                0        4.63        4.63
#> 6         0.01         0.01                0        2.40         2.4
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
#> 1        1.20         1.2               0         FIRM            161.8700
#> 2        1.00           1               0         FIRM            155.4190
#> 3        1.00           1               0         FIRM            143.0000
#> 4        1.03        1.03               0         FIRM            161.8700
#> 5        1.00           1               0         FIRM            140.6214
#> 6        1.00           1               0         FIRM            149.7660
#>   pre_ap_raise6_price pre_ap_raise60_price pre_ap_raise5min_price
#> 1                0.02                 0.02                   0.01
#> 2                0.02                 0.02                   0.01
#> 3                0.04                 0.02                   0.01
#> 4                0.02                 0.02                   0.01
#> 5                0.02                 0.02                   0.01
#> 6                0.02                 0.02                   0.01
#>   pre_ap_raisereg_price pre_ap_lower6_price pre_ap_lower60_price
#> 1                  5.00                0.01                 0.01
#> 2                  3.45                0.01                 0.01
#> 3                  3.45                0.01                 0.01
#> 4                  2.40                0.01                 0.01
#> 5                  4.63                0.01                 0.01
#> 6                  2.40                0.01                 0.01
#>   pre_ap_lower5min_price pre_ap_lowerreg_price raise1secrrp raise1secrop
#> 1                   0.01                  1.20         0.01         0.01
#> 2                   0.01                  1.00         0.01         0.01
#> 3                   0.01                  1.00         0.01         0.01
#> 4                   0.01                  1.03         0.01         0.01
#> 5                   0.01                  1.00         0.01         0.01
#> 6                   0.01                  1.00         0.01         0.01
#>   raise1secapcflag lower1secrrp lower1secrop lower1secapcflag
#> 1                0            0            0                0
#> 2                0            0            0                0
#> 3                0            0            0                0
#> 4                0            0            0                0
#> 5                0            0            0                0
#> 6                0            0            0                0
#>   pre_ap_raise1_price pre_ap_lower1_price cumul_pre_ap_energy_price
#> 1                0.01                   0                  217439.0
#> 2                0.01                   0                  217464.8
#> 3                0.01                   0                  217462.6
#> 4                0.01                   0                  217495.3
#> 5                0.01                   0                  217511.1
#> 6                0.01                   0                  217532.2
#>   cumul_pre_ap_raise6_price cumul_pre_ap_raise60_price
#> 1                   65.5064                      59.63
#> 2                   65.4864                      59.61
#> 3                   65.4864                      59.60
#> 4                   65.4664                      59.58
#> 5                   65.4464                      59.56
#> 6                   65.4164                      59.49
#>   cumul_pre_ap_raise5min_price cumul_pre_ap_raisereg_price
#> 1                        24.80                    7344.302
#> 2                        24.80                    7347.742
#> 3                        24.80                    7347.742
#> 4                        24.79                    7350.122
#> 5                        24.78                    7354.732
#> 6                        24.77                    7352.442
#>   cumul_pre_ap_lower6_price cumul_pre_ap_lower60_price
#> 1                     38.26                   103.9485
#> 2                     38.26                   103.9485
#> 3                     38.26                   103.9485
#> 4                     38.26                   103.9485
#> 5                     38.26                   103.9485
#> 6                     38.26                   103.9485
#>   cumul_pre_ap_lower5min_price cumul_pre_ap_lowerreg_price
#> 1                     81.71208                    3463.445
#> 2                     81.71208                    3464.075
#> 3                     81.71208                    3464.045
#> 4                     81.71208                    3464.705
#> 5                     81.71208                    3465.335
#> 6                     81.71208                    3465.335
#>   cumul_pre_ap_raise1_price cumul_pre_ap_lower1_price ocd_status mii_status
#> 1                     32.11                      3.46    NOT_OCD    NOT_MII
#> 2                     32.10                      3.46    NOT_OCD    NOT_MII
#> 3                     32.09                      3.46    NOT_OCD    NOT_MII
#> 4                     32.08                      3.46    NOT_OCD    NOT_MII
#> 5                     32.07                      3.46    NOT_OCD    NOT_MII
#> 6                     32.06                      3.46    NOT_OCD    NOT_MII
options(op)
# }
```
