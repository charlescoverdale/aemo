# Outlook for supply and reserves (PASA)

AEMO's Projected Assessment of System Adequacy: whether each region will
have enough supply over the next week or the next two years.

## Usage

``` r
aemo_pasa(
  horizon = c("short", "medium"),
  region = NULL,
  start = NULL,
  end = NULL
)
```

## Source

AEMO, `STPASA_REGIONSOLUTION` and `MTPASA_REGIONRESULT` tables, from
<https://nemweb.com.au>.

## Arguments

- horizon:

  `"short"` (default) or `"medium"`. See **Horizons**.

- region:

  One or more NEM region codes. `NULL` (default) for all five.

- start, end:

  Which runs: those with `start < run_datetime <= end`, in market time.
  Leave both out for the newest run.

## Value

An `aemo_tbl` data frame sorted by run, interval and region. All figures
are in MW unless it says otherwise.

For `"short"`: `run_datetime`; `interval_datetime`, the end of the
half-hour; `regionid`; `demand10`, `demand50` and `demand90`, the demand
with a 10, 50 and 90 per cent chance of being exceeded;
`aggregatecapacityavailable`; `aggregatepasaavailability`;
`surplusreserve`, the region's surplus reserve; `maxsparecapacity`, the
spare capacity that AEMO compares with the levels for lack of reserve;
`lorcondition`, the forecast lack of reserve condition (0 for none, then
1 to 3); `calculatedlor1level` and `calculatedlor2level`, the reserve
levels used for conditions 1 and 2; `uigf`, `ss_solar_uigf` and
`ss_wind_uigf`, the forecast of what semi-scheduled wind and solar could
produce.

For `"medium"`: `run_datetime`; `day`; `regionid`; `periodid`, the
half-hour of the day reported; `demand`; `aggregateinstalledcapacity`;
`numberofiterations`, the number of simulations;
`use_numberofiterations`, how many of them have demand that is not met,
and `use_average` and `use_max`, the average and largest amount;
`totalavailablegen10`, `totalavailablegen50` and `totalavailablegen90`,
the 10th, 50th and 90th percentiles of the capacity available.

## Horizons

- `"short"`:

  Half-hour intervals for the days after predispatch ends, about a week.
  A new run every hour. Up to 30 July 2025 each run has three sets of
  results; this function returns the one for lack of reserve (`LOR`),
  the only one AEMO still publishes.

- `"medium"`:

  One row a day for about two years: the half-hour of highest demand.
  AEMO runs it about once a week. The figures sum up many simulations,
  with demand at the level that is exceeded one year in ten.

## See also

Other forecasts:
[`aemo_predispatch()`](https://charlescoverdale.github.io/aemo/reference/aemo_predispatch.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  # The newest run
  p <- aemo_pasa("short", "NSW1")
  head(p[, c("interval_datetime", "demand50", "surplusreserve")])
})
#> # Short-term outlook (PASA)
#> # Source:  https://nemweb.com.au/Reports/CURRENT/Short_Term_PASA_Reports/PUBLIC_STPASA_202612271100_0000000556330376.zip
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:46 UTC
#> # 6 rows, 3 columns
#> 
#>     interval_datetime demand50 surplusreserve
#> 1 2026-12-28 04:30:00     6081        5760.23
#> 2 2026-12-28 05:00:00     6050        5773.11
#> 3 2026-12-28 05:30:00     6024        5771.92
#> 4 2026-12-28 06:00:00     5886        6155.32
#> 5 2026-12-28 06:30:00     5785        6431.80
#> 6 2026-12-28 07:00:00     5662        6531.69
options(op)
# }
```
