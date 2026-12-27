# Marginal loss factors

The marginal loss factor (MLF) of each point where a generator, load or
distribution network joins the transmission network. AEMO multiplies the
regional price by it, so a unit with an MLF of 0.97 is paid 97 per cent
of the price.

## Usage

``` r
aemo_mlf(year = NULL, duid = NULL)
```

## Source

AEMO, daily marginal loss factor reports (from 2020-21), and the
`TRANSMISSIONLOSSFACTOR` and `DUDETAILSUMMARY` tables, from
<https://nemweb.com.au>.

## Arguments

- year:

  Financial years, such as `"2025-26"`. The default is the current one.

- duid:

  Units, such as `"ARWF1"`. The default is every connection point.

## Value

An `aemo_tbl` data frame:

- financial_year:

  Year asked for, 1 July to 30 June.

- connectionpointid:

  Connection point.

- duid:

  Unit at that point, if it has one.

- regionid:

  Region.

- mlf:

  Marginal loss factor. For a unit that both uses and generates power
  and has two factors, the one for when it uses power.

- secondary_mlf:

  The factor for when such a unit generates. Missing if `mlf` applies to
  both. Mostly batteries.

- effectivedate:

  Date it took effect.

## Details

AEMO sets a factor for each point every year, from 1 July. New points
and corrections come during the year, so a point can have more than one
row for a year: use the last `effectivedate` on or before the day you
need. The first row for a point can have a date before the year began,
if its factor did not change on 1 July.

With `duid`, factors come from AEMO's register of units, which goes back
to 1998-99. Without it you get every connection point, including those
of distribution networks, from 2015-16. For 2015-16 to 2019-20 the list
is made from the changes AEMO published each month from June 2015, so a
point whose factor has not changed since then is missing.

## References

AEMO (2012). *Treatment of Loss Factors in the National Electricity
Market*. Sections 6.1 and 9.

## See also

Other reference:
[`aemo_dlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_dlf.md),
[`aemo_interconnectors()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnectors.md),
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
  # Ararat Wind Farm over the years
  aemo_mlf(c("2017-18", "2019-20", "2025-26"), duid = "ARWF1")
})
#> # NEM marginal loss factors
#> # Source:  https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23DUDETAILSUMMARY%23FILE01%23202611010000.zip
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:45 UTC
#> # 3 rows, 7 columns
#> 
#>   financial_year connectionpointid  duid regionid    mlf secondary_mlf
#> 1        2017-18            VART1A ARWF1     VIC1 1.0019            NA
#> 2        2019-20            VART1A ARWF1     VIC1 0.9038            NA
#> 3        2025-26            VART1A ARWF1     VIC1 0.9031            NA
#>   effectivedate
#> 1    2017-07-01
#> 2    2019-07-01
#> 3    2025-07-01
options(op)
# }
```
