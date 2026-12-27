# Interconnectors between regions

The seven interconnectors in AEMO's dispatch, and which way a positive
flow runs.

## Usage

``` r
aemo_interconnectors()
```

## Source

AEMO, `INTERCONNECTOR` and `DISPATCHINTERCONNECTORRES` tables, from
<https://nemweb.com.au>, and AEMO (2024), *Interconnector Capabilities*.

## Value

An `aemo_tbl` data frame with one row per interconnector:

- interconnector_id:

  AEMO's code, the `interconnectorid` of
  [`aemo_interconnector()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnector.md).

- from_region, to_region:

  A positive flow runs from the first to the second.

- name:

  The name in common use.

- commissioned:

  Year it was commissioned. `NA` for Victoria to New South Wales, which
  grew with the Snowy scheme. For Project EnergyConnect it is the year
  AEMO began to dispatch it.

Two more codes, `SNOWY1` and `V-SN`, are in data from before 1 July
2008, when the Snowy region was abolished. `NSW1-SA1` is in data from 1
October 2026.

## See also

Other reference:
[`aemo_dlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_dlf.md),
[`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md),
[`aemo_participants()`](https://charlescoverdale.github.io/aemo/reference/aemo_participants.md),
[`aemo_price_caps()`](https://charlescoverdale.github.io/aemo/reference/aemo_price_caps.md),
[`aemo_regions()`](https://charlescoverdale.github.io/aemo/reference/aemo_regions.md),
[`aemo_settlement()`](https://charlescoverdale.github.io/aemo/reference/aemo_settlement.md),
[`aemo_snapshot()`](https://charlescoverdale.github.io/aemo/reference/aemo_snapshot.md),
[`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md)

## Examples

``` r
aemo_interconnectors()
#> # NEM interconnectors
#> # Source:  https://nemweb.com.au
#> # Licence: AEMO Copyright Permissions Notice
#> # 7 rows, 5 columns
#> 
#>   interconnector_id from_region to_region
#> 1         N-Q-MNSP1        NSW1      QLD1
#> 2         NSW1-QLD1        NSW1      QLD1
#> 3          NSW1-SA1        NSW1       SA1
#> 4         T-V-MNSP1        TAS1      VIC1
#> 5         V-S-MNSP1        VIC1       SA1
#> 6              V-SA        VIC1       SA1
#> 7         VIC1-NSW1        VIC1      NSW1
#>                                                 name commissioned
#> 1                             Terranora (Directlink)         2000
#> 2 Queensland to New South Wales Interconnector (QNI)         2001
#> 3                              Project EnergyConnect         2026
#> 4                                           Basslink         2006
#> 5                                         Murraylink         2002
#> 6                                            Heywood         1989
#> 7   Victoria to New South Wales Interconnector (VNI)           NA
```
