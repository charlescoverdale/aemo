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
#> 1 PUBLIC_DISPATCHIS_202612110240_0000000553313758.zip
#> 2 PUBLIC_DISPATCHIS_202612110245_0000000553314300.zip
#> 3 PUBLIC_DISPATCHIS_202612110250_0000000553314853.zip
#> 4 PUBLIC_DISPATCHIS_202612110255_0000000553315570.zip
#> 5 PUBLIC_DISPATCHIS_202612110300_0000000553316075.zip
#> 6 PUBLIC_DISPATCHIS_202612110305_0000000553316678.zip
#>                             modified  size
#> 1 Friday, December 11, 2026 02:35 AM 18990
#> 2 Friday, December 11, 2026 02:40 AM 18947
#> 3 Friday, December 11, 2026 02:45 AM 18945
#> 4 Friday, December 11, 2026 02:50 AM 18970
#> 5 Friday, December 11, 2026 02:55 AM 19008
#> 6 Friday, December 11, 2026 03:00 AM 19038
#>                                                                                                            url
#> 1 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612110240_0000000553313758.zip
#> 2 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612110245_0000000553314300.zip
#> 3 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612110250_0000000553314853.zip
#> 4 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612110255_0000000553315570.zip
#> 5 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612110300_0000000553316075.zip
#> 6 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612110305_0000000553316678.zip
options(op)
# }
```
