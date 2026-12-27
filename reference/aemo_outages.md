# Planned outages on the transmission network

Lines, transformers and other equipment that their owners took, or plan
to take, out of service. With
[`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md)
this helps explain why part of the network was at its limit.

## Usage

``` r
aemo_outages(start, end, equipment_id = NULL, region = NULL, withdrawn = FALSE)
```

## Source

AEMO, `NETWORK_OUTAGEDETAIL`, `NETWORK_SUBSTATIONDETAIL` and
`NETWORK_EQUIPMENTDETAIL` tables, from <https://nemweb.com.au>. The full
list, back to 2003, is one file of about 25 MB.

## Arguments

- start, end:

  Period. A date means midnight at its start, so one day is
  `start = "2026-11-15", end = "2026-11-16"`. Times are market time
  (UTC+10, no daylight saving). Dates in the future are allowed.

- equipment_id:

  Equipment, as in the column `equipmentid`, such as `"275KV_8869"`. The
  default is all. Owners reuse short names such as `"89"`, so check the
  substation too.

- region:

  Region codes. The default is all. About one outage in eight is at a
  place that AEMO's list of substations does not have, so its region is
  not known: asking for a region leaves those out, and says how many.

- withdrawn:

  Whether to include outages that were withdrawn or replaced.

## Value

An `aemo_tbl` data frame with one row per outage and piece of equipment:

- outageid:

  AEMO's number for the outage.

- starttime, endtime:

  Planned start and end.

- actual_starttime, actual_endtime:

  Actual start and end, where recorded.

- status:

  Such as `"Completed"`, `"Submitted"`, `"Permission to Proceed"`,
  `"Unlikely to proceed"` or `"Withdrawn"`.

- regionid, substationid, substation:

  Where it is.

- equipmenttype:

  `"LINE"`, `"TRANS"` (transformer), `"CB"` (circuit breaker), `"BUS"`
  (busbar), `"CAP"` (capacitor), `"REAC"` (reactor) and others.

- equipmentid, equipment:

  Name and description.

- issecondary:

  1 if the equipment itself stays in service.

- reason:

  Reason the owner gave.

- recalltimeday, recalltimenight:

  Minutes needed to bring the equipment back, by day and by night.

- submitteddate:

  When it was first submitted.

- resubmitoutageid:

  Number of the outage that replaced it.

## What is in it

- AEMO's list is of *planned* outages that owners submit. It has no
  record of faults: look for those in
  [`aemo_market_notices()`](https://charlescoverdale.github.io/aemo/reference/aemo_market_notices.md).

- About half of the entries never went ahead: they were withdrawn, or
  submitted again with new dates. They are left out unless
  `withdrawn = TRUE`.

- Where `issecondary` is 1 the work is on secondary equipment, such as
  protection, and the line or transformer itself stays in service.

- A line has a row for each end, with the same `outageid`.

## Times

An outage counts as in the period if any part of it is. The actual start
and end are used where AEMO has them, and the planned ones otherwise.
For outages still to come, only the plan is known, and plans can be
years ahead.

## See also

Other dispatch:
[`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md),
[`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md),
[`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md),
[`aemo_fcas_enablement()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas_enablement.md),
[`aemo_gencon()`](https://charlescoverdale.github.io/aemo/reference/aemo_gencon.md),
[`aemo_interconnector()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnector.md),
[`aemo_market_notices()`](https://charlescoverdale.github.io/aemo/reference/aemo_market_notices.md),
[`aemo_spd_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_spd_constraints.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  o <- aemo_outages("2026-11-15", "2026-11-16", region = "SA1")
  o[o$equipmenttype == "LINE", c("starttime", "endtime", "equipment")]
})
#> Downloading 1 file from NEMweb (24.1 MB).
#> Downloading
#> <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23NETWORK_OUTAGEDETAIL%23FILE01%23202611010000.zip>
#> Downloading
#> <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23NETWORK_SUBSTATIONDETAIL%23FILE01%23202611010000.zip>
#> 39 outages in this period are left out because AEMO's list does not give their
#> region.
#> Downloading
#> <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23NETWORK_EQUIPMENTDETAIL%23FILE01%23202611010000.zip>
#> Downloading
#> <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23NETWORK_OUTAGESTATUSCODE%23FILE01%23202611010000.zip>
#> # NEM planned network outages
#> # Source:  https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23NETWORK_OUTAGEDETAIL%23FILE01%23202611010000.zip
#> #          and 1 more file
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:46 UTC
#> # 8 rows, 3 columns
#> 
#>              starttime             endtime                          equipment
#> 3  2026-06-10 00:00:00 2027-12-31 00:00:00 Tailem_Bnd South_East 1 275kV LINE
#> 6  2026-06-10 00:00:00 2027-12-31 00:00:00 Tailem_Bnd South_East 1 275kV LINE
#> 8  2026-11-05 01:00:00 2026-12-02 08:00:00   Murrylnk-V Murrylnk-S 165kV LINE
#> 15 2026-11-15 07:00:00 2026-12-07 07:00:00    TemplersW-Brinkworth 275kV LINE
#> 21 2026-11-15 07:00:00 2026-12-07 07:00:00    Brinkworth Davenport 275kV LINE
#> 29 2026-11-15 07:00:00 2026-12-07 07:00:00    Brinkworth Davenport 275kV LINE
#> 31 2026-11-15 08:00:00 2026-11-15 16:00:00     Penola_W South_East 132kV LINE
#> 34 2026-11-15 08:00:00 2026-11-15 16:00:00     Penola_W South_East 132kV LINE
options(op)
# }
```
