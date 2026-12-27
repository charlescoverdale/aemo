# Record where a table came from

Gives one row per table with its title, source, size and a fingerprint
of its contents, to keep with an analysis or put in an appendix. If you
run the same request later and the fingerprint differs, AEMO's data have
changed, or the rows or columns are in a different order.

## Usage

``` r
aemo_snapshot(x)
```

## Arguments

- x:

  A data frame returned by an aemo function, or a list of them.

## Value

A data frame with one row per table: `title`, `source` (the first file
read), `n_files`, `licence`, `retrieved` (when it was read; missing for
tables that come with the package), `rows`, `cols` and `sha256`. The
addresses of all the files are in `attr(x, "aemo_source")`.

## Details

The fingerprint is the SHA-256 hash of the column names and values.
Numbers are written to 15 significant digits and times in UTC, so it
does not depend on your time zone or version of R. Fingerprints from
aemo 0.4.3 and earlier were made in another way and will not match.

## See also

Other reference:
[`aemo_dlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_dlf.md),
[`aemo_interconnectors()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnectors.md),
[`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md),
[`aemo_participants()`](https://charlescoverdale.github.io/aemo/reference/aemo_participants.md),
[`aemo_price_caps()`](https://charlescoverdale.github.io/aemo/reference/aemo_price_caps.md),
[`aemo_regions()`](https://charlescoverdale.github.io/aemo/reference/aemo_regions.md),
[`aemo_settlement()`](https://charlescoverdale.github.io/aemo/reference/aemo_settlement.md),
[`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md)

## Examples

``` r
aemo_snapshot(list(aemo_regions(), aemo_price_caps()))
#>                                                          title
#> 1                                                  NEM regions
#> 2 NEM market price caps, floors and cumulative price threshold
#>                  source n_files                           licence retrieved
#> 1 https://nemweb.com.au       1 AEMO Copyright Permissions Notice      <NA>
#> 2 https://nemweb.com.au       1 AEMO Copyright Permissions Notice      <NA>
#>   rows cols                                                           sha256
#> 1    5    6 147cba627ca428c7c961410c1f8dd381659f9a445bca796a8f31b01e440b40cd
#> 2   21    8 e1ead30260d8f472cd658cab9ce7a26f30e25a2f0a4e55ad218d652c9889311a
```
