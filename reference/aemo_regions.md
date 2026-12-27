# Regions of the National Electricity Market

The five regions, with their time zones.

## Usage

``` r
aemo_regions()
```

## Source

AEMO, `REGION` table, from <https://nemweb.com.au>. Dates: Australian
Energy Regulator (2008), *State of the energy market 2008*, chapter 2;
AEMO (2024), *Interconnector Capabilities*.

## Value

An `aemo_tbl` data frame with one row per region:

- region:

  Region code, the `regionid` of every other table.

- name, state:

  State. The New South Wales region includes the Australian Capital
  Territory.

- wall_timezone:

  Time zone people in the region live by.

- market_timezone:

  Time zone of the market.

- commenced:

  Date the region joined the market.

A sixth region, Snowy (`SNOWY1`), was abolished on 1 July 2008.

## Details

Every time in AEMO's files, and in this package, is market time:
Australian Eastern Standard Time (UTC+10) all year, with no daylight
saving. Use `wall_timezone` to turn it into the time on local clocks.

## See also

Other reference:
[`aemo_dlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_dlf.md),
[`aemo_interconnectors()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnectors.md),
[`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md),
[`aemo_participants()`](https://charlescoverdale.github.io/aemo/reference/aemo_participants.md),
[`aemo_price_caps()`](https://charlescoverdale.github.io/aemo/reference/aemo_price_caps.md),
[`aemo_settlement()`](https://charlescoverdale.github.io/aemo/reference/aemo_settlement.md),
[`aemo_snapshot()`](https://charlescoverdale.github.io/aemo/reference/aemo_snapshot.md),
[`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md)

## Examples

``` r
aemo_regions()
#> # NEM regions
#> # Source:  https://nemweb.com.au
#> # Licence: AEMO Copyright Permissions Notice
#> # 5 rows, 6 columns
#> 
#>   region            name state       wall_timezone    market_timezone
#> 1   NSW1 New South Wales   NSW    Australia/Sydney Australia/Brisbane
#> 2   QLD1      Queensland   QLD  Australia/Brisbane Australia/Brisbane
#> 3    SA1 South Australia    SA  Australia/Adelaide Australia/Brisbane
#> 4   TAS1        Tasmania   TAS    Australia/Hobart Australia/Brisbane
#> 5   VIC1        Victoria   VIC Australia/Melbourne Australia/Brisbane
#>    commenced
#> 1 1998-12-13
#> 2 1998-12-13
#> 3 1998-12-13
#> 4 2005-05-29
#> 5 1998-12-13

# The summer evening peak in Melbourne, in local time
peak <- as.POSIXct("2026-01-27 17:30", tz = "Australia/Brisbane")
format(peak, tz = "Australia/Melbourne")
#> [1] "2026-01-27 18:30:00"
```
