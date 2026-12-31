# Generating units, batteries and loads

AEMO's register of the units in the National Electricity Market (NEM):
where each one is, who runs it, what it burns and how big it is.

## Usage

``` r
aemo_units(as_of = NULL)
```

## Source

AEMO, tables `DUDETAILSUMMARY`, `DUDETAIL`, `DUALLOC`, `GENUNITS`,
`STATION` and `PARTICIPANT`, from
<https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/>.

## Arguments

- as_of:

  A date. `NULL` (default) is today.

## Value

A data frame with one row for each unit.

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
  Otherwise `NA`.

- schedule_type:

  `"SCHEDULED"`, `"SEMI-SCHEDULED"` (large wind and solar) or
  `"NON-SCHEDULED"`.

- energy_source:

  Fuel or technology, as AEMO records it for its emissions factors. More
  than one is separated by a semicolon. `NA` where AEMO gives none, as
  for most loads.

- registeredcapacity, maxcapacity:

  MW.

- count_capacity:

  Whether to count the row in a total: see above.

- connectionpointid:

  Where the unit joins the network.

- transmissionlossfactor, distributionlossfactor:

  What the unit's output is multiplied by to allow for losses in the
  network.

- start_date, end_date:

  Dates of this record, not of the unit's life. `end_date` is `NA` when
  the record is still open.

## Where the list comes from

It is AEMO's own register, from the newest month in its monthly archive
on NEMweb. Nothing is stored in this package. A month usually appears
there by the middle of the next one, so the list is a few weeks old, and
units registered since are missing. Printing the table shows which month
it is from. If that is more than three months ago, there is a warning.

## Dates

AEMO starts a new record for a unit whenever a detail changes, such as
its loss factor every 1 July. You get the record in force on `as_of`, so
each unit has one row. Units that had closed by then are left out: to
study Hazelwood, ask for a date before it closed. The register starts on
25 October 1998.

AEMO keeps only the newest names of stations and companies, and only the
newest energy source, so those are today's even for an old date.

## Adding up capacity

Not every row is a power station of its own. The register has entries of
3,000 MW each for reserves that AEMO may contract (`RT_VIC1`, `DG_VIC1`
and so on), and it lists the Snowy scheme's Murray and Tumut stations
both whole and machine by machine. Until September 2001 each large Snowy
station has the capacity of the whole scheme, 3,756 MW. The links
Basslink (until June 2026), Murraylink and Directlink were listed as
generators.

Past dates have more stations that are there twice: Shoalhaven until
2003, Blowering until 2010, Guthega until 2011, Valley Power from 2006
to 2015, and in Tasmania Gordon, Trevallyn, Poatina, Tungatinah,
Catagunya and Lemonthyme from 2005 to 2009 or 2010.

It also lists as generators the connections through which a power
station draws its own supply, nearly all of them with 25 MW: `LIDDNL1`
is still there though Liddell has closed. AEMO's reports on loss factors
call them "PS Load". One "generator" is a pump (`SNOWYGJP`, once
`SNWYGJP2`), and `SNUG2`, `SNUG3` and `SNUG4` are part of the capacity
of `SNUG1`.

`count_capacity` is `FALSE` for all of these. For the capacity of
generators, add up the rows where it is `TRUE` and `dispatchtype` is
`"GENERATOR"`: no station is in that total twice. Do not add the
batteries to it for a day from July to December 2024. AEMO was moving
them from `"GENERATOR"` to `"BIDIRECTIONAL"`, and many are there as
both.

## Examples

``` r
if (FALSE) { # interactive()
u <- aemo_units()
gen <- u[u$dispatchtype == "GENERATOR" & u$count_capacity, ]
tapply(gen$registeredcapacity, gen[c("energy_source", "regionid")], sum)

# Before Liddell closed
old <- aemo_units("2022-01-01")
old[old$stationid == "LIDDELL", c("duid", "stationname", "maxcapacity")]
}
```
