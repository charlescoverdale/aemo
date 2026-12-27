# Frequency control ancillary services (FCAS) prices

Prices for the services that keep the power system at 50 hertz: raise
and lower, each at 1 second, 6 seconds, 60 seconds and 5 minutes, plus
regulation. It is a shortcut for `aemo_price(market = "fcas")`.

## Usage

``` r
aemo_fcas(region, start, end, service = NULL, intervention = FALSE)
```

## Source

AEMO, `DISPATCHPRICE` table, from <https://nemweb.com.au>.

## Arguments

- region:

  One or more of `"NSW1"`, `"QLD1"`, `"SA1"`, `"TAS1"` and `"VIC1"`.
  `NULL` gives all five.

- start, end:

  The period, as dates, date-times or text such as `"2026-11-15 14:30"`.
  See **Times**.

- service:

  Optional. One or more of `"RAISE1SEC"`, `"RAISE6SEC"`, `"RAISE60SEC"`,
  `"RAISE5MIN"`, `"RAISEREG"`, `"LOWER1SEC"`, `"LOWER6SEC"`,
  `"LOWER60SEC"`, `"LOWER5MIN"` and `"LOWERREG"`. The default is all
  ten.

- intervention:

  Logical. When AEMO intervenes in the market it runs dispatch twice: a
  pricing run, which sets the price, and a physical run, which sets what
  units are told to do. `FALSE` (default) returns the pricing run.
  `TRUE` returns both, told apart by the `intervention` column (0 for
  pricing, 1 for physical). It applies to five-minute prices only.

## Value

An `aemo_tbl` data frame with `settlementdate`, `regionid`, one column
per service (for example `raise6secrrp`, in AUD per MW per hour) and
`intervention`.

## Details

The one-second (very fast) services started on 9 October 2023, so their
prices are `NA` before then.

## See also

[`aemo_fcas_enablement()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas_enablement.md)
for the amounts each unit provided.

Other price:
[`aemo_price()`](https://charlescoverdale.github.io/aemo/reference/aemo_price.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  now <- Sys.time()
  aemo_fcas("NSW1", now - 3600, now, service = "RAISEREG")
})
#> # 5min FCAS prices, NSW1
#> # Source:  https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612271050_0000000556326980.zip
#> #          and 11 more files
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:45 UTC
#> # 12 rows, 4 columns
#> 
#>         settlementdate regionid raiseregrrp intervention
#> 1  2026-12-27 10:50:00     NSW1        4.65            0
#> 2  2026-12-27 10:55:00     NSW1        2.38            0
#> 3  2026-12-27 11:00:00     NSW1        2.64            0
#> 4  2026-12-27 11:05:00     NSW1        2.40            0
#> 5  2026-12-27 11:10:00     NSW1        2.40            0
#> 6  2026-12-27 11:15:00     NSW1        2.40            0
#> 7  2026-12-27 11:20:00     NSW1        2.64            0
#> 8  2026-12-27 11:25:00     NSW1        4.65            0
#> 9  2026-12-27 11:30:00     NSW1        4.65            0
#> 10 2026-12-27 11:35:00     NSW1        1.05            0
#> # ... 2 more rows
options(op)
# }
```
