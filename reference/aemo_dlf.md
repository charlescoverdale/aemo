# Distribution loss factors of units

The distribution loss factor (DLF) of each generating unit and scheduled
load. It is 1 for a unit on the transmission network. For one inside a
distribution network, AEMO multiplies its metered energy by the factor
before working out payment, so a generator with a DLF of 1.02 is
credited with 2 per cent more energy than it metered, and one with 0.95
with 5 per cent less.

## Usage

``` r
aemo_dlf(year = NULL, connection_point_id = NULL, duid = NULL)
```

## Source

AEMO, `DUDETAILSUMMARY` table, from <https://nemweb.com.au>.

## Arguments

- year:

  Financial years, such as `"2025-26"`. The default is the current one.

- connection_point_id:

  Connection points, such as `"SMTL3H"`. The default is all.

- duid:

  Units. The default is all.

## Value

An `aemo_tbl` data frame with one row per unit, or more if its factor
changed during the year: `financial_year`, `connectionpointid`, `duid`,
`regionid`, `dlf` and `effectivedate`.

## Details

Factors for ordinary customers are not on NEMweb. AEMO publishes them
each year as a document on its website.

## References

AEMO (2012). *Treatment of Loss Factors in the National Electricity
Market*. Sections 6.1 and 9.

## See also

Other reference:
[`aemo_interconnectors()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnectors.md),
[`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md),
[`aemo_participants()`](https://charlescoverdale.github.io/aemo/reference/aemo_participants.md),
[`aemo_price_caps()`](https://charlescoverdale.github.io/aemo/reference/aemo_price_caps.md),
[`aemo_regions()`](https://charlescoverdale.github.io/aemo/reference/aemo_regions.md),
[`aemo_settlement()`](https://charlescoverdale.github.io/aemo/reference/aemo_settlement.md),
[`aemo_snapshot()`](https://charlescoverdale.github.io/aemo/reference/aemo_snapshot.md),
[`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  d <- aemo_dlf("2025-26")
  # Units that are credited with much less than they generate
  d[d$dlf < 0.95, ]
})
#> Downloading
#> <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23DUDETAILSUMMARY%23FILE01%23202611010000.zip>
#> # NEM distribution loss factors
#> # Source:  https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23DUDETAILSUMMARY%23FILE01%23202611010000.zip
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:45 UTC
#> # 18 rows, 6 columns
#> 
#>     financial_year connectionpointid     duid regionid    dlf effectivedate
#> 56         2025-26            NDNH1H HILLSTN1     NSW1 0.9103    2025-07-01
#> 92         2025-26            NLS21B    BWTR1     NSW1 0.9450    2025-07-01
#> 220        2025-26            NWGJ3W WSTWYSF1     NSW1 0.9320    2025-07-01
#> 221        2025-26            NWGJ4W   WYASF1     NSW1 0.9397    2025-07-01
#> 225        2025-26            NWL82N  NYNGAN1     NSW1 0.9129    2025-07-01
#> 231        2025-26            NWLS3N NEVERSF1     NSW1 0.9198    2025-07-01
#> 318        2025-26            QLLV2L    LRSF1     QLD1 0.9260    2025-07-01
#> 328        2025-26            QMRY2M MARYRSF1     QLD1 0.9380    2025-07-01
#> 341        2025-26            QROG1K     KSP1     QLD1 0.9270    2025-07-01
#> 344        2025-26            QROW1K   KEPWF1     QLD1 0.9340    2025-07-01
#> # ... 8 more rows
options(op)
# }
```
