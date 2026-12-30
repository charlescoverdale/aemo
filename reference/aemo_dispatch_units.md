# Output of each generating unit

What each scheduled and semi-scheduled unit in the National Electricity
Market (NEM) was producing, and what it was told to produce, every five
minutes.

## Usage

``` r
aemo_dispatch_units(
  duid = NULL,
  start,
  end,
  measure = c("scada_mw", "target_mw", "both"),
  intervention = FALSE
)
```

## Source

AEMO, tables `DISPATCH_UNIT_SCADA` and `DISPATCHLOAD`, from
<https://nemweb.com.au/Reports/Current/>.

## Arguments

- duid:

  One or more dispatchable unit identifiers, such as `"BW01"`. `NULL`
  (default) gives every unit.
  [`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md)
  lists them.

- start, end:

  The period, as dates, date-times or text such as `"2026-11-15 14:30"`.
  See **Times**.

- measure:

  `"scada_mw"` (default), `"target_mw"` or `"both"`.

- intervention:

  For targets. When AEMO intervenes in the market it runs dispatch
  twice. `FALSE` (default) returns the physical run, which is what units
  were told to do. `TRUE` returns both, told apart by the column
  `intervention` (0 for the pricing run, 1 for the physical run).

## Value

A data frame sorted by time and unit.

- settlementdate:

  End of the interval, in market time.

- duid:

  Unit.

- scadavalue:

  Output at the start of the interval, MW.

- initialmw:

  The same, as the dispatch run used it, MW.

- totalcleared:

  Target for the end of the interval, MW.

- availability:

  The most that the unit offered, MW. For wind and solar farms it is
  capped by the forecast.

- rampuprate, rampdownrate:

  MW per hour.

- semidispatchcap:

  1 if a wind or solar farm was told to stay at or below its target.

- intervention:

  Which run the row is from.

`"scada_mw"` has the first three columns, `"target_mw"` all but
`scadavalue`, and `"both"` all of them.

## Which number

- `"scada_mw"` (default):

  `scadavalue`: output from AEMO's control system at the **start** of
  the interval. The row for 14:05 is the output at 14:00. Some
  non-scheduled units are included.

- `"target_mw"`:

  `totalcleared`: the output that the unit was told to reach by the
  **end** of the interval, with `initialmw` (output at its start) and
  `availability`.

- `"both"`:

  The two joined, one row for each unit and interval. A unit that is in
  only one of them has `NA` in the columns of the other.

AEMO publishes targets the morning after, for days that end at 04:00. So
`"target_mw"` and `"both"` stop at 04:00 today or earlier, with a
warning.

## Units that take power

A battery that is one unit (`dispatchtype` `"BIDIRECTIONAL"` in
[`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md))
is negative while it charges. A unit that only takes power
(`dispatchtype` `"LOAD"`) is **positive** while it does: the pumps of a
hydro station, and the charging half of a battery registered as two
units, as batteries were until 2024. Take those away when you add up
output.

## Download size

AEMO's files are not split by unit, so asking for one unit downloads the
file for all of them: about 1 MB for a day of output or 35 MB for a
month, and 8 MB for a day of targets or 130 MB for a month. A request
that needs more than 500 MB stops and says so: see
`options(aemo.max_download_mb = )` in
[aemo-package](https://charlescoverdale.github.io/aemo/reference/aemo-package.md).

If NEMweb lacks part of the period, a warning says which part. If it has
none of it, there is an error.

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
aemo_dispatch_units("BW01", "2026-12-20", "2026-12-21")
}
```
