# Electricity demand by region

Demand in the regions of the National Electricity Market (NEM), on the
definition you choose.

## Usage

``` r
aemo_demand(
  region = NULL,
  start,
  end,
  measure = c("total", "operational", "operational_less_snsg"),
  intervention = FALSE
)
```

## Source

AEMO, tables `DISPATCHREGIONSUM` and `DEMANDOPERATIONALACTUAL` and the
operational demand reports, from
<https://nemweb.com.au/Reports/Current/>. Definitions: AEMO (2024),
*Demand Terms in EMMS Data Model*.

## Arguments

- region:

  One or more of `"NSW1"`, `"QLD1"`, `"SA1"`, `"TAS1"` and `"VIC1"`.
  `NULL` (default) gives all five.

- start, end:

  The period, as dates, date-times or text such as `"2026-11-15 14:30"`.
  See **Times**.

- measure:

  `"total"` (default), `"operational"` or `"operational_less_snsg"`. See
  **Which measure**.

- intervention:

  For `measure = "total"` only. `TRUE` returns both the pricing run and
  the physical run when AEMO intervenes: see
  [`aemo_price()`](https://charlescoverdale.github.io/aemo/reference/aemo_price.md).

## Value

A data frame sorted by time and region.

- settlementdate:

  End of the interval, in market time: every five minutes for `"total"`,
  every half-hour for the others.

- regionid:

  Region.

- demand_mw:

  The measure asked for, MW.

With `"total"`, columns of AEMO's table `DISPATCHREGIONSUM` follow, all
in MW:

- demand_and_nonschedgen:

  Scheduled generation and imports, plus an allowance for non-scheduled
  generation.

- initialsupply, clearedsupply:

  Generation plus imports, at the start of the interval and as
  dispatched for its end.

- availablegeneration:

  All the generation that was on offer.

- dispatchablegeneration, dispatchableload:

  Generation and load dispatched.

- netinterchange:

  Net flow to other regions: exports are positive.

- totalintermittentgeneration:

  The allowance made for non-scheduled generation.

- semischedule_clearedmw, uigf:

  Semi-scheduled wind and solar farms: their dispatch, and the forecast
  of what they could produce.

- ss_solar_uigf, ss_wind_uigf, ss_solar_clearedmw, ss_wind_clearedmw:

  The same, for solar and for wind. AEMO added these in September 2020,
  and they are `NA` before that.

- intervention:

  0 for the pricing run, 1 for the physical run.

With the other two, `demand_adjustment` is AEMO's estimate of load
shedding and of reserves called on, and `wdr_estimate` its estimate of
wholesale demand response, both in MW. Neither is included in
`demand_mw`.

## Which measure

AEMO defines several kinds of demand. All of them leave out rooftop
solar and most other small generators, which lower the demand that the
grid sees.

- `"total"` (default):

  `TOTALDEMAND` from each five-minute dispatch run: the demand to be met
  at the end of the interval by the region's scheduled and
  semi-scheduled generation and by imports, less scheduled loads. It is
  the demand that sets the price. It is a forecast for the next five
  minutes, not a meter reading.

- `"operational"`:

  AEMO's operational demand: an average over each half-hour, as
  measured. It also counts large wind and solar farms that are not
  scheduled, and leaves out scheduled loads and the charging of large
  batteries. AEMO's demand forecasts and records use it. Available from
  August 2024.

- `"operational_less_snsg"`:

  Operational demand less significant non-scheduled generation.
  Available from 31 January 2025. It is not in AEMO's monthly archive,
  so older days may go.

## Missing periods

If NEMweb lacks part of the period, a warning says which part. If it has
none of it, there is an error. One month of total demand is a download
of about 6 MB. A request that needs more than 500 MB stops and says so:
see `options(aemo.max_download_mb = )` in
[aemo-package](https://charlescoverdale.github.io/aemo/reference/aemo-package.md).

## Times

Every time is market time: Australian Eastern Standard Time (UTC+10) all
year, with no daylight saving. A row has the time its interval **ends**,
so `00:05` is the five minutes from 00:00 to 00:05.

`start` and `end` pick the intervals that end after `start` and up to
`end`. One whole day is `start = "2026-11-15", end = "2026-11-16"`,
which gives 288 five-minute intervals for each region. A date-time
object such as [`Sys.time()`](https://rdrr.io/r/base/Sys.time.html) is
converted to market time.

## Examples

``` r
if (FALSE) { # interactive()
d <- aemo_demand("VIC1", "2026-11-15", "2026-11-16")
d[1:6, c("settlementdate", "regionid", "demand_mw")]
}
```
