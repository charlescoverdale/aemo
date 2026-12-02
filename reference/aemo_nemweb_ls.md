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
#> 1 PUBLIC_DISPATCHIS_202612010630_0000000551533366.zip
#> 2 PUBLIC_DISPATCHIS_202612010635_0000000551533938.zip
#> 3 PUBLIC_DISPATCHIS_202612010640_0000000551534539.zip
#> 4 PUBLIC_DISPATCHIS_202612010645_0000000551535049.zip
#> 5 PUBLIC_DISPATCHIS_202612010650_0000000551535597.zip
#> 6 PUBLIC_DISPATCHIS_202612010655_0000000551536248.zip
#>                             modified  size
#> 1 Tuesday, December 1, 2026 06:25 AM 21774
#> 2 Tuesday, December 1, 2026 06:30 AM 21406
#> 3 Tuesday, December 1, 2026 06:35 AM 21457
#> 4 Tuesday, December 1, 2026 06:40 AM 21498
#> 5 Tuesday, December 1, 2026 06:45 AM 21456
#> 6 Tuesday, December 1, 2026 06:50 AM 21497
#>                                                                                                            url
#> 1 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612010630_0000000551533366.zip
#> 2 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612010635_0000000551533938.zip
#> 3 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612010640_0000000551534539.zip
#> 4 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612010645_0000000551535049.zip
#> 5 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612010650_0000000551535597.zip
#> 6 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612010655_0000000551536248.zip
options(op)
# }
```
