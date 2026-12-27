# FCAS amounts enabled for each unit

How much of each frequency control ancillary service (FCAS) every unit
was enabled to provide, every five minutes. These are targets from the
dispatch run, not measured responses.

## Usage

``` r
aemo_fcas_enablement(
  duid = NULL,
  start,
  end,
  service = NULL,
  intervention = FALSE
)
```

## Source

AEMO, `DISPATCHLOAD` table, from <https://nemweb.com.au>.

## Arguments

- duid:

  Optional. One or more dispatchable unit identifiers, such as `"BW01"`.
  The default is every unit.
  [`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md)
  lists them.

- start, end:

  The period, as dates, date-times or text such as `"2026-11-15 14:30"`.
  See **Times**.

- service:

  Optional. One or more of `"RAISE1SEC"`, `"RAISE6SEC"`, `"RAISE60SEC"`,
  `"RAISE5MIN"`, `"RAISEREG"`, `"LOWER1SEC"`, `"LOWER6SEC"`,
  `"LOWER60SEC"`, `"LOWER5MIN"` and `"LOWERREG"`. The default is all
  ten.

- intervention:

  Logical, for targets. When AEMO intervenes it runs dispatch twice.
  `FALSE` (default) returns the physical run, which is what units were
  told to do. `TRUE` returns both, told apart by the `intervention`
  column (0 for the pricing run, 1 for the physical run).

## Value

An `aemo_tbl` data frame with `settlementdate` (end of the interval, in
market time), `duid`, one column per service in MW (for example
`raise6sec`) and `intervention`. The one-second services are `NA` before
9 October 2023.

## Details

AEMO publishes them the morning after, about 8 MB for each day.

## See also

[`aemo_fcas()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas.md)
for prices.

Other dispatch:
[`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md),
[`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md),
[`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md),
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
  day <- Sys.Date() - 3
  aemo_fcas_enablement("HPR1", day, day + 1, service = "RAISEREG")
})
#> Downloading 2 files from NEMweb (17.0 MB).
#> # FCAS amounts enabled, by unit
#> # Source:  https://nemweb.com.au/Reports/CURRENT/Next_Day_Dispatch/PUBLIC_NEXT_DAY_DISPATCH_20261223_0000000555731455.zip
#> #          and 1 more file
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:45 UTC
#> # 288 rows, 4 columns
#> 
#>         settlementdate duid raisereg intervention
#> 1  2026-12-24 00:05:00 HPR1  0.00000            0
#> 2  2026-12-24 00:10:00 HPR1  0.00000            0
#> 3  2026-12-24 00:15:00 HPR1  0.00000            0
#> 4  2026-12-24 00:20:00 HPR1  7.00000            0
#> 5  2026-12-24 00:25:00 HPR1  0.00000            0
#> 6  2026-12-24 00:30:00 HPR1  0.00000            0
#> 7  2026-12-24 00:35:00 HPR1 23.27586            0
#> 8  2026-12-24 00:40:00 HPR1  0.00000            0
#> 9  2026-12-24 00:45:00 HPR1 37.24138            0
#> 10 2026-12-24 00:50:00 HPR1  0.00000            0
#> # ... 278 more rows
options(op)
# }
```
