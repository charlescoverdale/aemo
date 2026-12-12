# Frequency control ancillary services (FCAS) prices

Returns regional FCAS market prices across the eight contingency
services plus the two regulation services. Ten services are live in the
NEM since R1/L1 Very Fast commenced on 9 October 2023.

## Usage

``` r
aemo_fcas(region, start, end, service = NULL, intervention = FALSE)
```

## Arguments

- region:

  NEM region code.

- start, end:

  Window (inclusive).

- service:

  Optional character vector of service names (e.g. `"RAISE6SEC"`,
  `"LOWER60SEC"`, `"RAISE1SEC"`).

- intervention:

  Logical. See
  [`aemo_price()`](https://charlescoverdale.github.io/aemo/reference/aemo_price.md).

## Value

An `aemo_tbl` with one row per interval and columns for each requested
FCAS RRP (AUD/MW).

## Details

Thin wrapper over `aemo_price(..., market = "fcas")`.

## See also

Other price:
[`aemo_price()`](https://charlescoverdale.github.io/aemo/reference/aemo_price.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  now <- Sys.time()
  f <- aemo_fcas("NSW1", now - 3600, now)
  head(f)
})
#> # aemo_tbl: AEMO 5min fcas price NSW1
#> # Source:   https://nemweb.com.au
#> # Licence:  AEMO Copyright Permissions Notice
#> # Retrieved: 2026-12-12 15:49 UTC 
#> # Rows: 6  Cols: 14
#> 
#>        settlementdate regionid runno intervention raise6secrrp raise60secrrp
#> 1 2026-12-13 00:50:00     NSW1     1            0         0.04          0.04
#> 2 2026-12-13 00:55:00     NSW1     1            0         0.04          0.02
#> 3 2026-12-13 01:00:00     NSW1     1            0         0.04          0.04
#> 4 2026-12-13 01:05:00     NSW1     1            0         0.04          0.02
#> 5 2026-12-13 01:10:00     NSW1     1            0         0.04          0.02
#> 6 2026-12-13 01:15:00     NSW1     1            0         0.04          0.02
#>   raise5minrrp raiseregrrp lower6secrrp lower60secrrp lower5minrrp lowerregrrp
#> 1         0.01        6.80         0.01          0.01         0.01        1.00
#> 2         0.01        5.00         0.01          0.01         0.01        1.05
#> 3         0.01        7.80         0.01          0.01         0.01        1.00
#> 4         0.01        4.98         0.01          0.01         0.01        1.03
#> 5         0.01        4.98         0.01          0.01         0.01        1.00
#> 6         0.01        4.98         0.01          0.01         0.01        1.05
#>   raise1secrrp lower1secrrp
#> 1         0.01            0
#> 2         0.01            0
#> 3         0.01            0
#> 4         0.01            0
#> 5         0.01            0
#> 6         0.01            0
options(op)
# }
```
