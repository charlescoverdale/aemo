# Rooftop solar output

AEMO's half-hourly estimates of rooftop solar generation in each NEM
region, or its forecasts.

## Usage

``` r
aemo_rooftop_pv(
  region,
  start,
  end,
  type = c("actual", "forecast"),
  estimates = c("best", "all")
)
```

## Source

AEMO, `ROOFTOP_PV_ACTUAL` and `ROOFTOP_PV_FORECAST` tables, from
`nemweb.com.au`.

## Arguments

- region:

  One or more of `"NSW1"`, `"QLD1"`, `"SA1"`, `"TAS1"` and `"VIC1"`.
  `NULL` gives all five.

- start, end:

  The period, as dates, date-times or text such as `"2026-11-15 14:30"`.
  See **Times**.

- type:

  `"actual"` (default) or `"forecast"`.

- estimates:

  For actuals: `"best"` (default) or `"all"`.

## Value

An `aemo_tbl` data frame.

- settlementdate:

  End of the half-hour, in market time.

- regionid:

  Region.

- power:

  Actuals: estimated output in MW.

- type, qi:

  Actuals: how it was estimated, and AEMO's quality score from 0 to 1.

- version_datetime:

  Forecasts: when it was made.

- powermean, powerpoe50:

  Forecasts: mean and median, in MW.

- powerpoelow, powerpoehigh:

  Forecasts: the levels with a 90% and a 10% chance of being exceeded,
  in MW.

## Actuals

Rooftop solar is not metered centrally, so AEMO estimates it, up to
three ways for the same half-hour. One row is returned for each
half-hour and region, from the best estimate there is: `DAILY` (made the
next day), then `MEASUREMENT` (from sample systems), then `SATELLITE`.
The `type` column says which. Set `estimates = "all"` for every row.

## Forecasts

With `type = "forecast"`, `start` and `end` pick when a forecast was
**made**. AEMO makes one every half-hour, reaching about eight days
ahead, so an hour of forecasts already holds many rows.

## See also

Other demand:
[`aemo_demand()`](https://charlescoverdale.github.io/aemo/reference/aemo_demand.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  now <- Sys.time()
  aemo_rooftop_pv("NSW1", now - 6 * 3600, now)
})
#> Downloading 22 files from NEMweb (10.0 KB).
#> Reading NEMweb files ■■■■                               9% | ETA: 12s
#> Reading NEMweb files ■■■■■                             14% | ETA: 16s
#> Reading NEMweb files ■■■■■■■■■                         27% | ETA: 14s
#> Reading NEMweb files ■■■■■■■■■■■■■■■                   45% | ETA: 11s
#> Reading NEMweb files ■■■■■■■■■■■■■■■■■                 55% | ETA: 10s
#> Reading NEMweb files ■■■■■■■■■■■■■■■■■■■■■             68% | ETA:  7s
#> Reading NEMweb files ■■■■■■■■■■■■■■■■■■■■■■■■■■■       86% | ETA:  3s
#> Reading NEMweb files ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■    95% | ETA:  1s
#> Reading NEMweb files ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  100% | ETA:  0s
#> # Rooftop solar actuals, NSW1
#> # Source:  https://nemweb.com.au/Reports/CURRENT/ROOFTOP_PV/ACTUAL/PUBLIC_ROOFTOP_PV_ACTUAL_MEASUREMENT_20261227200000_0000000556400162.zip
#> #          and 21 more files
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 15:15 UTC
#> # 11 rows, 5 columns
#> 
#>         settlementdate regionid power        type qi
#> 1  2026-12-27 19:30:00     NSW1 6.918 MEASUREMENT  1
#> 2  2026-12-27 20:00:00     NSW1 0.000 MEASUREMENT  1
#> 3  2026-12-27 20:30:00     NSW1 0.000 MEASUREMENT  1
#> 4  2026-12-27 21:00:00     NSW1 0.000 MEASUREMENT  1
#> 5  2026-12-27 21:30:00     NSW1 0.000 MEASUREMENT  1
#> 6  2026-12-27 22:00:00     NSW1 0.000 MEASUREMENT  1
#> 7  2026-12-27 22:30:00     NSW1 0.000 MEASUREMENT  1
#> 8  2026-12-27 23:00:00     NSW1 0.000 MEASUREMENT  1
#> 9  2026-12-27 23:30:00     NSW1 0.000 MEASUREMENT  1
#> 10 2026-12-28 00:00:00     NSW1 0.000 MEASUREMENT  1
#> # ... 1 more row
options(op)
# }
```
