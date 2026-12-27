# What a constraint means

Looks up AEMO's definition of a constraint: what it protects, the reason
for it and its type.

## Usage

``` r
aemo_gencon(constraint_id = NULL, type = NULL, months = 24)
```

## Source

AEMO, `GENCONDATA` table, from the monthly archive at
<https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/>.

## Arguments

- constraint_id:

  The result of
  [`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md),
  or a character vector of constraint names, or `NULL`.

- type:

  Optional. Keep only `"<="`, `">="` or `"="` constraints (`"LE"`,
  `"GE"` and `"EQ"` also work).

- months:

  How many months to search back when names are given.

## Value

An `aemo_tbl` data frame. The main columns are `genconid` (the name),
`effectivedate` and `versionno`, `constrainttype`, `description`,
`impact`, `limittype`, `reason`, `source`, `constraintvalue` (the
default right-hand side) and `genericconstraintweight` (how costly it is
to break). AEMO's other columns follow.

## Where definitions are kept

AEMO's archive has one file of definitions a month, holding only those
written or changed **that month**. A constraint that has not changed
since 2019 is in a 2019 file.

- Given the result of
  [`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md),
  this goes straight to the right months and returns the exact version
  that was in force.

- Given constraint names, it searches back from the newest month until
  each is found or `months` runs out, and returns the newest version.

- Given nothing, it returns everything in the newest month's file.

Definitions last changed before January 2015 are not available as
separate files, and those changed in the last few weeks are not out yet.
A warning says which could not be found.

## See also

Other dispatch:
[`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md),
[`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md),
[`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md),
[`aemo_fcas_enablement()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas_enablement.md),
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
  b <- aemo_constraints(now - 600, now)
  top <- b[which.max(abs(b$marginalvalue)), ]
  aemo_gencon(top)[, c("genconid", "description", "reason")]
})
#> Warning: No definition was found for 1 constraint: "VSML_ZERO".
#> ℹ Those last changed before January 2015 are not in AEMO's monthly files.
#> Downloading
#> <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23GENCONDATA%23FILE01%23202611010000.zip>
#> # Constraint definitions
#> # Source:  https://nemweb.com.au
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 02:26 UTC
#> # 0 rows, 3 columns
#> 
#> [1] genconid    description reason     
#> <0 rows> (or 0-length row.names)
options(op)
# }
```
