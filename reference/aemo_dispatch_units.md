# Output of each generating unit

What every scheduled and semi-scheduled unit in the NEM was producing,
and what it was told to produce, every five minutes.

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

AEMO, `DISPATCH_UNIT_SCADA` and `DISPATCHLOAD` tables, from
`nemweb.com.au`.

## Arguments

- duid:

  Optional. One or more dispatchable unit identifiers, such as `"BW01"`.
  The default is every unit.
  [`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md)
  lists them.

- start, end:

  The period, as dates, date-times or text such as `"2026-11-15 14:30"`.
  See **Times**.

- measure:

  `"scada_mw"` (default), `"target_mw"` or `"both"`.

- intervention:

  Logical, for targets. When AEMO intervenes it runs dispatch twice.
  `FALSE` (default) returns the physical run, which is what units were
  told to do. `TRUE` returns both, told apart by the `intervention`
  column (0 for the pricing run, 1 for the physical run).

## Value

An `aemo_tbl` data frame sorted by time and unit, with `settlementdate`
(end of the interval, in market time), `duid` and:

- scadavalue:

  Output at the start of the interval, MW.

- initialmw:

  The same, as used by the dispatch run, MW.

- totalcleared:

  Target for the end of the interval, MW.

- availability:

  The most the unit offered, MW; for wind and solar farms, capped by the
  forecast.

- rampuprate, rampdownrate:

  MW per hour.

- semidispatchcap:

  1 if a wind or solar farm was told to stay at or below its target.

- intervention:

  Which run the row is from.

## Which number

- `"scada_mw"` (default):

  `scadavalue`: the unit's output from AEMO's control system at the
  **start** of the interval. The row stamped 14:05 is the output at
  14:00. Some non-scheduled units are included.

- `"target_mw"`:

  `totalcleared`: the output the unit was told to reach by the **end**
  of the interval, with `initialmw` (output at its start) and
  `availability`.

- `"both"`:

  The two joined, one row per unit and interval.

AEMO publishes targets the morning after, so `"target_mw"` and `"both"`
stop at 04:00 today or earlier.

Batteries and pumps can be negative: they are taking power from the
grid.

## Download size

AEMO files are not split by unit, so asking for one unit downloads the
file for all of them: about 1 MB a day for output and 8 MB a day for
targets.

## See also

Other dispatch:
[`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md),
[`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md),
[`aemo_fcas_enablement()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas_enablement.md),
[`aemo_gencon()`](https://charlescoverdale.github.io/aemo/reference/aemo_gencon.md),
[`aemo_interconnector()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnector.md),
[`aemo_market_notices()`](https://charlescoverdale.github.io/aemo/reference/aemo_market_notices.md),
[`aemo_outages()`](https://charlescoverdale.github.io/aemo/reference/aemo_outages.md),
[`aemo_spd_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_spd_constraints.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  now <- Sys.time()
  aemo_dispatch_units("BW01", now - 3600, now)
})
#> Downloading 12 files from NEMweb (45.0 KB).
#> Reading NEMweb files ■■■■■■                            17% | ETA:  6s
#> Reading NEMweb files ■■■■■■■■■■■                       33% | ETA:  5s
#> Reading NEMweb files ■■■■■■■■■■■■■■■■■■■■■             67% | ETA:  3s
#> Reading NEMweb files ■■■■■■■■■■■■■■■■■■■■■■■■■■        83% | ETA:  2s
#> Reading NEMweb files ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  100% | ETA:  0s
#> # Unit output
#> # Source:  https://nemweb.com.au/Reports/CURRENT/Dispatch_SCADA/PUBLIC_DISPATCHSCADA_202612280015_0000000556430641.zip
#> #          and 11 more files
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 15:13 UTC
#> # 12 rows, 3 columns
#> 
#>         settlementdate duid scadavalue
#> 1  2026-12-28 00:15:00 BW01   508.5405
#> 2  2026-12-28 00:20:00 BW01   523.9948
#> 3  2026-12-28 00:25:00 BW01   519.2340
#> 4  2026-12-28 00:30:00 BW01   507.2465
#> 5  2026-12-28 00:35:00 BW01   511.0063
#> 6  2026-12-28 00:40:00 BW01   505.3422
#> 7  2026-12-28 00:45:00 BW01   493.1106
#> 8  2026-12-28 00:50:00 BW01   508.1743
#> 9  2026-12-28 00:55:00 BW01   510.7378
#> 10 2026-12-28 01:00:00 BW01   497.2854
#> # ... 2 more rows
options(op)
# }
```
