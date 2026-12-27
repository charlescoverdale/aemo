# Price and demand forecasts

AEMO's forecasts of price or demand in each region, from the runs you
choose.

## Usage

``` r
aemo_predispatch(
  region,
  start = NULL,
  end = NULL,
  horizon = c("predispatch", "p5min"),
  run_datetime = NULL,
  measure = c("price", "demand")
)
```

## Source

AEMO, `PREDISPATCHPRICE`, `PREDISPATCHREGIONSUM` and
`P5MIN_REGIONSOLUTION` tables, from <https://nemweb.com.au>.

## Arguments

- region:

  One or more of `"NSW1"`, `"QLD1"`, `"SA1"`, `"TAS1"` and `"VIC1"`.
  `NULL` gives all five.

- start, end:

  Which runs: those with `start < run_datetime <= end`, in market time.
  Leave both out for the newest run.

- horizon:

  `"predispatch"` (default) or `"p5min"`. See **Horizons**.

- run_datetime:

  One run, by its label, such as `"2026-11-15 15:00"`. `start` and `end`
  are then not needed.

- measure:

  `"price"` (default) or `"demand"`.

## Value

An `aemo_tbl` data frame sorted by run, interval and region, with
`run_datetime`, `interval_datetime`, `regionid`, and:

- `measure = "price"`:

  `rrp`, the forecast price in AUD per MWh, and the FCAS prices such as
  `raiseregrrp` in AUD per MW per hour, as in
  [`aemo_fcas()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas.md).

- `measure = "demand"`:

  `demand_mw`, forecast total demand, and the columns that follow it in
  [`aemo_demand()`](https://charlescoverdale.github.io/aemo/reference/aemo_demand.md)
  with `measure = "total"`.

When AEMO intervenes in the market, the figures are from the pricing
run.

## Runs and times

AEMO issues a new forecast every half-hour (`"predispatch"`) or every
five minutes (`"p5min"`). Each row has two times:

- `run_datetime`:

  The run the forecast comes from. Runs are labelled by the end of their
  first interval, so they come out before the time in the label: the
  half-hourly run labelled 09:00 is published at about 08:31.

- `interval_datetime`:

  The end of the interval that is forecast.

`start` and `end` select runs by `run_datetime`. The intervals forecast
reach well past `end`. To compare forecasts with what happened, join
`interval_datetime` to `settlementdate` from
[`aemo_price()`](https://charlescoverdale.github.io/aemo/reference/aemo_price.md)
or
[`aemo_demand()`](https://charlescoverdale.github.io/aemo/reference/aemo_demand.md).

## Horizons

- `"predispatch"`:

  Half-hour intervals to the end of the last market day for which offers
  have closed. That is 32 to 79 intervals (16 to 39.5 hours), depending
  on the time of day.

- `"p5min"`:

  Twelve five-minute intervals, the next hour.

For days and years ahead see
[`aemo_pasa()`](https://charlescoverdale.github.io/aemo/reference/aemo_pasa.md).

A month of half-hourly price forecasts is one file of about 5 MB; a
month of demand forecasts or of five-minute forecasts is about 50 MB.

## See also

Other forecasts:
[`aemo_pasa()`](https://charlescoverdale.github.io/aemo/reference/aemo_pasa.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  # The newest run
  p <- aemo_predispatch("NSW1")
  head(p[, c("run_datetime", "interval_datetime", "rrp")])
})
#> # Price forecasts, half-hourly, NSW1
#> # Source:  https://nemweb.com.au/Reports/CURRENT/PredispatchIS_Reports/PUBLIC_PREDISPATCHIS_202612271200_20261227113121.zip
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:46 UTC
#> # 6 rows, 3 columns
#> 
#>          run_datetime   interval_datetime      rrp
#> 1 2026-12-27 12:00:00 2026-12-27 12:00:00  0.94769
#> 2 2026-12-27 12:00:00 2026-12-27 12:30:00  0.41439
#> 3 2026-12-27 12:00:00 2026-12-27 13:00:00 -3.38536
#> 4 2026-12-27 12:00:00 2026-12-27 13:30:00 -6.51000
#> 5 2026-12-27 12:00:00 2026-12-27 14:00:00 -6.78043
#> 6 2026-12-27 12:00:00 2026-12-27 14:30:00 -6.23548
options(op)
# }
```
