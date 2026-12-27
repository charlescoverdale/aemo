# Generating units, batteries and loads

The register of units: where each one is, who runs it, what it burns and
how big it is.

## Usage

``` r
aemo_units(as_of = NULL)
```

## Source

AEMO, `DUDETAILSUMMARY`, `DUDETAIL`, `DUALLOC`, `GENUNITS`, `STATION`
and `PARTICIPANT` tables, from <https://nemweb.com.au>.

## Arguments

- as_of:

  A date. The default is today.

## Value

An `aemo_tbl` data frame with one row per unit:

- duid:

  Dispatchable unit identifier.

- stationname, stationid:

  Power station.

- regionid:

  Region.

- participantid, participant:

  Code and name of the company registered for the unit. It is often a
  subsidiary, so adding up by this name does not give totals by
  corporate group.

- dispatchtype:

  `"GENERATOR"`, `"LOAD"` or `"BIDIRECTIONAL"` (batteries).

- dispatchsubtype:

  `"WDR"` for wholesale demand response, which AEMO treats as a load.
  Otherwise missing.

- schedule_type:

  `"SCHEDULED"`, `"SEMI-SCHEDULED"` (large wind and solar) or
  `"NON-SCHEDULED"`.

- energy_source:

  Fuel or technology, as AEMO records it for its emissions factors. More
  than one is separated by a semicolon. Missing for most loads.

- registeredcapacity, maxcapacity:

  MW.

- count_capacity:

  Whether to count the row in a total. See below.

- connectionpointid:

  Where the unit joins the network.

- transmissionlossfactor, distributionlossfactor:

  See
  [`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md).

- start_date, end_date:

  Dates of this record, not of the unit's life. `end_date` is `NA` when
  the record is still open.

## Dates

AEMO starts a new record for a unit whenever a detail changes, such as
its loss factor every 1 July. You get the record in force on `as_of`, so
each unit has one row. Units that had closed by then are left out: to
study Hazelwood, ask for a date before it closed.

The register is in AEMO's monthly archive, which appears about a week
after the month ends. Units registered since then are missing.

## Adding up capacity

Not every row is a power station of its own. AEMO has 29 entries of
3,000 MW each for reserves it may contract (`RT_VIC1`, `DG_VIC1` and so
on), and it lists the Snowy scheme's Murray and Tumut stations both
whole and machine by machine. Before 2002 every Snowy station has the
capacity of the whole scheme, and Basslink, Murraylink and Directlink
were once listed as generators. `count_capacity` is `FALSE` for the
entries to leave out, so add up only the rows where it is `TRUE`.

## See also

Other reference:
[`aemo_dlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_dlf.md),
[`aemo_interconnectors()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnectors.md),
[`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md),
[`aemo_participants()`](https://charlescoverdale.github.io/aemo/reference/aemo_participants.md),
[`aemo_price_caps()`](https://charlescoverdale.github.io/aemo/reference/aemo_price_caps.md),
[`aemo_regions()`](https://charlescoverdale.github.io/aemo/reference/aemo_regions.md),
[`aemo_settlement()`](https://charlescoverdale.github.io/aemo/reference/aemo_settlement.md),
[`aemo_snapshot()`](https://charlescoverdale.github.io/aemo/reference/aemo_snapshot.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  u <- aemo_units()
  gen <- u[u$dispatchtype == "GENERATOR" & u$count_capacity, ]
  tapply(gen$registeredcapacity, gen[c("energy_source", "regionid")], sum)

  # Before Liddell closed
  old <- aemo_units("2022-01-01")
  old[old$stationid == "LIDDELL", c("duid", "stationname", "maxcapacity")]
})
#> # NEM units on 2022-01-01
#> # Source:  https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23DUDETAILSUMMARY%23FILE01%23202611010000.zip
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:46 UTC
#> # 5 rows, 3 columns
#> 
#>        duid           stationname maxcapacity
#> 255    LD01 Liddell Power Station         550
#> 256    LD02 Liddell Power Station         550
#> 257    LD03 Liddell Power Station         550
#> 258    LD04 Liddell Power Station         550
#> 262 LIDDNL1 Liddell Power Station          30
options(op)
# }
```
