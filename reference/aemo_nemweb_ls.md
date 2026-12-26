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
#> 1 PUBLIC_DISPATCHIS_202612250425_0000000555916321.zip
#> 2 PUBLIC_DISPATCHIS_202612250430_0000000555916815.zip
#> 3 PUBLIC_DISPATCHIS_202612250435_0000000555917346.zip
#> 4 PUBLIC_DISPATCHIS_202612250440_0000000555917909.zip
#> 5 PUBLIC_DISPATCHIS_202612250445_0000000555918437.zip
#> 6 PUBLIC_DISPATCHIS_202612250450_0000000555918926.zip
#>                             modified  size
#> 1 Friday, December 25, 2026 04:22 AM 19082
#> 2 Friday, December 25, 2026 04:26 AM 19058
#> 3 Friday, December 25, 2026 04:30 AM 19100
#> 4 Friday, December 25, 2026 04:36 AM 19110
#> 5 Friday, December 25, 2026 04:41 AM 19032
#> 6 Friday, December 25, 2026 04:45 AM 19050
#>                                                                                                            url
#> 1 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612250425_0000000555916321.zip
#> 2 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612250430_0000000555916815.zip
#> 3 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612250435_0000000555917346.zip
#> 4 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612250440_0000000555917909.zip
#> 5 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612250445_0000000555918437.zip
#> 6 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612250450_0000000555918926.zip
options(op)
# }
```
