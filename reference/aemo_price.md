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
#> # Retrieved: 2026-12-26 18:25 UTC 
#> # Rows: 6  Cols: 66
#> 
#>        settlementdate runno regionid dispatchinterval intervention       rrp
#> 1 2026-12-27 03:30:00     1     NSW1      20261226282            0 101.98584
#> 2 2026-12-27 03:35:00     1     NSW1      20261226283            0  97.55308
#> 3 2026-12-27 03:40:00     1     NSW1      20261226284            0 105.99000
#> 4 2026-12-27 03:45:00     1     NSW1      20261226285            0  97.38374
#> 5 2026-12-27 03:50:00     1     NSW1      20261226286            0 100.00000
#> 6 2026-12-27 03:55:00     1     NSW1      20261226287            0 120.52336
#>   eep       rop apcflag marketsuspendedflag         lastchanged raise6secrrp
#> 1   0 101.98584       0                   0 2026/12/27 03:25:02         0.02
#> 2   0  97.55308       0                   0 2026/12/27 03:30:01         0.02
#> 3   0    105.99       0                   0 2026/12/27 03:35:02         0.02
#> 4   0  97.38374       0                   0 2026/12/27 03:40:02         0.02
#> 5   0       100       0                   0 2026/12/27 03:45:02         0.01
#> 6   0 120.52336       0                   0 2026/12/27 03:50:03         0.02
#>   raise6secrop raise6secapcflag raise60secrrp raise60secrop raise60secapcflag
#> 1         0.02                0          0.01          0.01                 0
#> 2         0.02                0          0.01          0.01                 0
#> 3         0.02                0          0.01          0.01                 0
#> 4         0.02                0          0.02          0.02                 0
#> 5         0.01                0          0.01          0.01                 0
#> 6         0.02                0          0.01          0.01                 0
#>   raise5minrrp raise5minrop raise5minapcflag raiseregrrp raiseregrop
#> 1         0.01         0.01                0        4.69        4.69
#> 2         0.01         0.01                0        4.69        4.69
#> 3         0.01         0.01                0        4.69        4.69
#> 4         0.01         0.01                0        0.01        0.01
#> 5         0.00            0                0        1.35        1.35
#> 6         0.00            0                0        4.69        4.69
#>   raiseregapcflag lower6secrrp lower6secrop lower6secapcflag lower60secrrp
#> 1               0         0.01         0.01                0          0.01
#> 2               0         0.01         0.01                0          0.01
#> 3               0         0.00            0                0          0.01
#> 4               0         0.01         0.01                0          0.01
#> 5               0         0.00            0                0          0.01
#> 6               0         0.01         0.01                0          0.01
#>   lower60secrop lower60secapcflag lower5minrrp lower5minrop lower5minapcflag
#> 1          0.01                 0         0.01         0.01                0
#> 2          0.01                 0         0.00            0                0
#> 3          0.01                 0         0.01         0.01                0
#> 4          0.01                 0         0.01         0.01                0
#> 5          0.01                 0         0.01         0.01                0
#> 6          0.01                 0         0.01         0.01                0
#>   lowerregrrp lowerregrop lowerregapcflag price_status pre_ap_energy_price
#> 1        2.18        2.18               0         FIRM           101.98584
#> 2        0.37        0.37               0         FIRM            97.55308
#> 3        2.18        2.18               0         FIRM           105.99000
#> 4        2.18        2.18               0         FIRM            97.38374
#> 5        0.50         0.5               0         FIRM           100.00000
#> 6        9.73        9.73               0         FIRM           120.52336
#>   pre_ap_raise6_price pre_ap_raise60_price pre_ap_raise5min_price
#> 1                0.02                 0.01                   0.01
#> 2                0.02                 0.01                   0.01
#> 3                0.02                 0.01                   0.01
#> 4                0.02                 0.02                   0.01
#> 5                0.01                 0.01                   0.00
#> 6                0.02                 0.01                   0.00
#>   pre_ap_raisereg_price pre_ap_lower6_price pre_ap_lower60_price
#> 1                  4.69                0.01                 0.01
#> 2                  4.69                0.01                 0.01
#> 3                  4.69                0.00                 0.01
#> 4                  0.01                0.01                 0.01
#> 5                  1.35                0.00                 0.01
#> 6                  4.69                0.01                 0.01
#>   pre_ap_lower5min_price pre_ap_lowerreg_price raise1secrrp raise1secrop
#> 1                   0.01                  2.18         0.01         0.01
#> 2                   0.00                  0.37         0.01         0.01
#> 3                   0.01                  2.18         0.01         0.01
#> 4                   0.01                  2.18         0.02         0.02
#> 5                   0.01                  0.50         0.01         0.01
#> 6                   0.01                  9.73         0.01         0.01
#>   raise1secapcflag lower1secrrp lower1secrop lower1secapcflag
#> 1                0            0            0                0
#> 2                0            0            0                0
#> 3                0            0            0                0
#> 4                0            0            0                0
#> 5                0            0            0                0
#> 6                0            0            0                0
#>   pre_ap_raise1_price pre_ap_lower1_price cumul_pre_ap_energy_price
#> 1                0.01                   0                  137005.0
#> 2                0.01                   0                  137021.4
#> 3                0.01                   0                  137044.5
#> 4                0.02                   0                  137060.2
#> 5                0.01                   0                  137074.0
#> 6                0.01                   0                  137105.0
#>   cumul_pre_ap_raise6_price cumul_pre_ap_raise60_price
#> 1                   23.3206                   23.36256
#> 2                   23.3206                   23.35256
#> 3                   23.3306                   23.35256
#> 4                   23.3306                   23.36256
#> 5                   23.3206                   23.36256
#> 6                   23.3206                   23.35256
#>   cumul_pre_ap_raise5min_price cumul_pre_ap_raisereg_price
#> 1                     11.62107                    6111.919
#> 2                     11.62107                    6115.259
#> 3                     11.62107                    6119.449
#> 4                     11.62107                    6118.959
#> 5                     11.61107                    6119.809
#> 6                     11.60107                    6123.999
#>   cumul_pre_ap_lower6_price cumul_pre_ap_lower60_price
#> 1                  16.75622                   22.05321
#> 2                  16.75622                   22.05321
#> 3                  16.74622                   22.05321
#> 4                  16.74622                   22.05321
#> 5                  16.73622                   22.05321
#> 6                  16.73622                   22.05321
#>   cumul_pre_ap_lower5min_price cumul_pre_ap_lowerreg_price
#> 1                      16.9691                    2298.478
#> 2                      16.9591                    2297.798
#> 3                      16.9591                    2296.228
#> 4                      16.9591                    2297.208
#> 5                      16.9591                    2290.218
#> 6                      16.9591                    2296.198
#>   cumul_pre_ap_raise1_price cumul_pre_ap_lower1_price ocd_status mii_status
#> 1                     12.32                      0.01    NOT_OCD    NOT_MII
#> 2                     12.32                      0.01    NOT_OCD    NOT_MII
#> 3                     12.32                      0.01    NOT_OCD    NOT_MII
#> 4                     12.33                      0.01    NOT_OCD    NOT_MII
#> 5                     12.33                      0.01    NOT_OCD    NOT_MII
#> 6                     12.33                      0.01    NOT_OCD    NOT_MII
options(op)
# }
```
