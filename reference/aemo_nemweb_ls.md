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
#> 1 PUBLIC_DISPATCHIS_202612140610_0000000553886461.zip
#> 2 PUBLIC_DISPATCHIS_202612140615_0000000553886963.zip
#> 3 PUBLIC_DISPATCHIS_202612140620_0000000553887483.zip
#> 4 PUBLIC_DISPATCHIS_202612140625_0000000553888207.zip
#> 5 PUBLIC_DISPATCHIS_202612140630_0000000553888660.zip
#> 6 PUBLIC_DISPATCHIS_202612140635_0000000553889221.zip
#>                             modified  size
#> 1 Monday, December 14, 2026 06:05 AM 19897
#> 2 Monday, December 14, 2026 06:10 AM 19893
#> 3 Monday, December 14, 2026 06:15 AM 19889
#> 4 Monday, December 14, 2026 06:20 AM 19884
#> 5 Monday, December 14, 2026 06:25 AM 19949
#> 6 Monday, December 14, 2026 06:30 AM 19801
#>                                                                                                            url
#> 1 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612140610_0000000553886461.zip
#> 2 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612140615_0000000553886963.zip
#> 3 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612140620_0000000553887483.zip
#> 4 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612140625_0000000553888207.zip
#> 5 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612140630_0000000553888660.zip
#> 6 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612140635_0000000553889221.zip
options(op)
# }
```
