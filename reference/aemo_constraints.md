# Constraints that bound in dispatch

AEMO's dispatch run is held within limits on the network and on units,
each written as a constraint. This returns the constraints that limited
dispatch in each five minutes, with their shadow prices. It is the place
to look when asking why a price was high, or why a wind farm was turned
down.

## Usage

``` r
aemo_constraints(
  start,
  end,
  constraint_id = NULL,
  intervention = FALSE,
  min_marginal_value = 0.01
)
```

## Source

AEMO, `DISPATCHCONSTRAINT` table, from `nemweb.com.au`.

## Arguments

- start, end:

  The period, as dates, date-times or text such as `"2026-11-15 14:30"`.
  See **Times**.

- constraint_id:

  Optional. One or more constraint identifiers, exactly as AEMO writes
  them. The default is all of them.

- intervention:

  Logical. When AEMO intervenes in the market it runs dispatch twice: a
  pricing run, which sets the price, and a physical run, which sets what
  units are told to do. `FALSE` (default) returns the pricing run.
  `TRUE` returns both, told apart by the `intervention` column (0 for
  pricing, 1 for physical). It applies to five-minute prices only.

- min_marginal_value:

  Smallest shadow price to keep, ignoring its sign. The default, 0.01,
  keeps constraints that bound. `0` keeps every constraint AEMO
  reported, about 1,000 in each interval.

## Value

An `aemo_tbl` data frame sorted by time and constraint.

- settlementdate:

  End of the interval, in market time.

- constraintid:

  Constraint identifier.

- marginalvalue:

  Shadow price, AUD per MWh. See above.

- rhs, lhs:

  Right-hand side (the limit) and left-hand side.

- violationdegree:

  How far the limit was broken, MW.

- genconid_effectivedate, genconid_versionno:

  Which version of the definition was used.
  [`aemo_gencon()`](https://charlescoverdale.github.io/aemo/reference/aemo_gencon.md)
  looks it up.

- intervention:

  0 for the pricing run, 1 for the physical run.

## Reading the shadow price

`marginalvalue` is what one more MW on the right-hand side would have
saved, in AUD per MWh. Its sign follows from the way the constraint is
written: it is **negative or zero for `<=` constraints**, which most
network limits are, positive or zero for `>=` constraints, such as
ancillary service requirements, and either for `=` ones. Rank by
`abs(marginalvalue)`. Values in the millions are penalty prices that the
dispatch engine uses to keep to its most important limits; nobody pays
them.

## Download size

The files hold every constraint, so this is one of the larger tables:
about 6 MB for each day, or 180 MB for a month.

## See also

[`aemo_gencon()`](https://charlescoverdale.github.io/aemo/reference/aemo_gencon.md)
for what each constraint means, and
[`aemo_spd_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_spd_constraints.md)
for the terms in it.

Other dispatch:
[`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md),
[`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md),
[`aemo_fcas_enablement()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas_enablement.md),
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
  now <- Sys.time()
  b <- aemo_constraints(now - 1800, now)
  b <- b[order(-abs(b$marginalvalue)), ]
  head(b[, c("settlementdate", "constraintid", "marginalvalue", "rhs")])
})
#> Downloading 7 files from NEMweb (138.2 KB).
#> Reading NEMweb files ■■■■■■■■■■                        29% | ETA:  4s
#> Reading NEMweb files ■■■■■■■■■■■■■■                    43% | ETA:  4s
#> Reading NEMweb files ■■■■■■■■■■■■■■■■■■■■■■■■■■■       86% | ETA:  1s
#> Reading NEMweb files ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  100% | ETA:  0s
#> # Binding dispatch constraints
#> # Source:  https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612271200_0000000556335742.zip
#> #          and 6 more files
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 02:26 UTC
#> # 6 rows, 4 columns
#> 
#>         settlementdate constraintid marginalvalue rhs
#> 11 2026-12-27 12:00:00    SVML_ZERO     -26912000   0
#> 24 2026-12-27 12:05:00    SVML_ZERO     -26912000   0
#> 39 2026-12-27 12:10:00    SVML_ZERO     -26912000   0
#> 54 2026-12-27 12:15:00    SVML_ZERO     -26912000   0
#> 65 2026-12-27 12:20:00    VSML_ZERO     -26912000   0
#> 77 2026-12-27 12:25:00    SVML_ZERO     -26912000   0
options(op)
# }
```
