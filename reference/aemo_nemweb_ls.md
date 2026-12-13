# List files in a NEMweb directory

Returns a data frame of files in a NEMweb path, parsed from the Apache
directory-listing HTML.

## Usage

``` r
aemo_nemweb_ls(path)
```

## Source

AEMO NEMweb
<https://www.aemo.com.au/energy-systems/electricity/national-electricity-market-nem/data-nem/market-data-nemweb>,
published under the AEMO Copyright Permissions Notice.

## Arguments

- path:

  NEMweb subpath (e.g. `"/Reports/Current/DispatchIS_Reports/"`).
  Leading and trailing slashes are optional.

## Value

A data frame with `name`, `modified`, `size`, `url`.

## See also

Other low-level:
[`aemo_nemweb_download()`](https://charlescoverdale.github.io/aemo/reference/aemo_nemweb_download.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  files <- aemo_nemweb_ls("/Reports/Current/DispatchIS_Reports/")
  head(files)
})
#>                                                  name
#> 1 PUBLIC_DISPATCHIS_202612112235_0000000553473425.zip
#> 2 PUBLIC_DISPATCHIS_202612112240_0000000553474121.zip
#> 3 PUBLIC_DISPATCHIS_202612112245_0000000553474634.zip
#> 4 PUBLIC_DISPATCHIS_202612112250_0000000553475273.zip
#> 5 PUBLIC_DISPATCHIS_202612112255_0000000553475939.zip
#> 6 PUBLIC_DISPATCHIS_202612112300_0000000553476576.zip
#>                             modified  size
#> 1 Friday, December 11, 2026 10:31 PM 18993
#> 2 Friday, December 11, 2026 10:35 PM 18988
#> 3 Friday, December 11, 2026 10:40 PM 19107
#> 4 Friday, December 11, 2026 10:46 PM 19116
#> 5 Friday, December 11, 2026 10:51 PM 19092
#> 6 Friday, December 11, 2026 10:55 PM 19139
#>                                                                                                            url
#> 1 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612112235_0000000553473425.zip
#> 2 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612112240_0000000553474121.zip
#> 3 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612112245_0000000553474634.zip
#> 4 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612112250_0000000553475273.zip
#> 5 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612112255_0000000553475939.zip
#> 6 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612112300_0000000553476576.zip
options(op)
# }
```
