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
#> 1 PUBLIC_DISPATCHIS_202612110155_0000000553308475.zip
#> 2 PUBLIC_DISPATCHIS_202612110200_0000000553309012.zip
#> 3 PUBLIC_DISPATCHIS_202612110205_0000000553309646.zip
#> 4 PUBLIC_DISPATCHIS_202612110210_0000000553310195.zip
#> 5 PUBLIC_DISPATCHIS_202612110215_0000000553310733.zip
#> 6 PUBLIC_DISPATCHIS_202612110220_0000000553311317.zip
#>                             modified  size
#> 1 Friday, December 11, 2026 01:50 AM 18992
#> 2 Friday, December 11, 2026 01:55 AM 19012
#> 3 Friday, December 11, 2026 02:00 AM 18967
#> 4 Friday, December 11, 2026 02:05 AM 18975
#> 5 Friday, December 11, 2026 02:10 AM 18989
#> 6 Friday, December 11, 2026 02:15 AM 18947
#>                                                                                                            url
#> 1 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612110155_0000000553308475.zip
#> 2 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612110200_0000000553309012.zip
#> 3 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612110205_0000000553309646.zip
#> 4 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612110210_0000000553310195.zip
#> 5 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612110215_0000000553310733.zip
#> 6 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612110220_0000000553311317.zip
options(op)
# }
```
