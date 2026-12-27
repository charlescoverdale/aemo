# Terms in a constraint

The left-hand side of a constraint is a sum of terms, each a factor
times the output of a unit, the flow on an interconnector or a region's
ancillary services. This returns the factors.

## Usage

``` r
aemo_spd_constraints(
  table = c("region", "interconnector", "connection_point"),
  constraint_id = NULL,
  months = 24
)
```

## Source

AEMO, `SPDREGIONCONSTRAINT`, `SPDINTERCONNECTORCONSTRAINT` and
`SPDCONNECTIONPOINTCONSTRAINT` tables, from the monthly archive at
<https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/>.

## Arguments

- table:

  Which terms: `"region"` (ancillary services in a region),
  `"interconnector"` (flows) or `"connection_point"` (units).

- constraint_id:

  The result of
  [`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md),
  or a character vector of constraint names, or `NULL`.

- months:

  How many months to search back when names are given.

## Value

An `aemo_tbl` data frame with `genconid`, `effectivedate`, `versionno`,
one of `regionid`, `interconnectorid` or `connectionpointid`, `factor`,
and `bidtype` for regions and connection points. A constraint without
terms of the kind asked for gives no rows.

## Details

It finds the right files in the same way as
[`aemo_gencon()`](https://charlescoverdale.github.io/aemo/reference/aemo_gencon.md);
see there.

## See also

Other dispatch:
[`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md),
[`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md),
[`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md),
[`aemo_fcas_enablement()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas_enablement.md),
[`aemo_gencon()`](https://charlescoverdale.github.io/aemo/reference/aemo_gencon.md),
[`aemo_interconnector()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnector.md),
[`aemo_market_notices()`](https://charlescoverdale.github.io/aemo/reference/aemo_market_notices.md),
[`aemo_outages()`](https://charlescoverdale.github.io/aemo/reference/aemo_outages.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  head(aemo_spd_constraints("interconnector"))
})
#> Downloading
#> <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23SPDINTERCONNECTORCONSTRAINT%23FILE01%23202611010000.zip>
#> # Constraint terms, by interconnector
#> # Source:  https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23SPDINTERCONNECTORCONSTRAINT%23FILE01%23202611010000.zip
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 15:15 UTC
#> # 6 rows, 6 columns
#> 
#>              genconid effectivedate versionno interconnectorid factor
#> 1 #NSW1-QLD1_RAMP_I_F    2026-11-03         1        NSW1-QLD1      1
#> 2 #NSW1-QLD1_RAMP_I_F    2026-11-03         2        NSW1-QLD1      1
#> 3 #NSW1-QLD1_RAMP_I_F    2026-11-04         1        NSW1-QLD1      1
#> 4 #NSW1-QLD1_RAMP_I_F    2026-11-05         1        NSW1-QLD1      1
#> 5 #NSW1-QLD1_RAMP_I_F    2026-11-07         1        NSW1-QLD1      1
#> 6 #NSW1-QLD1_RAMP_I_F    2026-11-13         1        NSW1-QLD1      1
#>           lastchanged
#> 1 2026-11-03 05:42:20
#> 2 2026-11-03 06:38:12
#> 3 2026-11-04 06:05:17
#> 4 2026-11-05 06:19:42
#> 5 2026-11-07 06:14:54
#> 6 2026-11-13 05:49:23
options(op)
# }
```
