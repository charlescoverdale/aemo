# List files in a NEMweb folder

Reads one of NEMweb's folder pages. Use it to find reports that aemo has
no function for, then fetch them with
[`aemo_nemweb_download()`](https://charlescoverdale.github.io/aemo/reference/aemo_nemweb_download.md).

## Usage

``` r
aemo_nemweb_ls(path)
```

## Source

AEMO NEMweb, `nemweb.com.au`.

## Arguments

- path:

  Folder path such as `"/Reports/Current/DispatchIS_Reports/"`, or a
  full address. Leading and trailing slashes are optional.

## Value

A data frame with one row per file or sub-folder:

- name:

  File or folder name.

- modified:

  When it was last changed, in market time (UTC+10).

- size:

  Size in bytes; `NA` for a folder.

- is_dir:

  `TRUE` for a folder.

- url:

  Full address.

An empty folder gives no rows.

## See also

Other low-level:
[`aemo_nemweb_download()`](https://charlescoverdale.github.io/aemo/reference/aemo_nemweb_download.md),
[`aemo_read_nemweb()`](https://charlescoverdale.github.io/aemo/reference/aemo_read_nemweb.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  files <- aemo_nemweb_ls("/Reports/Current/DispatchIS_Reports/")
  head(files)
})
#>                                                  name            modified  size
#> 1                                           DUPLICATE 2026-10-12 21:02:00    NA
#> 2 PUBLIC_DISPATCHIS_202612260120_0000000556076073.zip 2026-12-26 01:15:00 19074
#> 3 PUBLIC_DISPATCHIS_202612260125_0000000556076783.zip 2026-12-26 01:21:00 19198
#> 4 PUBLIC_DISPATCHIS_202612260130_0000000556077440.zip 2026-12-26 01:25:00 19135
#> 5 PUBLIC_DISPATCHIS_202612260135_0000000556077997.zip 2026-12-26 01:33:00 19217
#> 6 PUBLIC_DISPATCHIS_202612260140_0000000556078672.zip 2026-12-26 01:35:00 19190
#>   is_dir
#> 1   TRUE
#> 2  FALSE
#> 3  FALSE
#> 4  FALSE
#> 5  FALSE
#> 6  FALSE
#>                                                                                                            url
#> 1                                           https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/DUPLICATE
#> 2 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612260120_0000000556076073.zip
#> 3 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612260125_0000000556076783.zip
#> 4 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612260130_0000000556077440.zip
#> 5 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612260135_0000000556077997.zip
#> 6 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612260140_0000000556078672.zip
options(op)
# }
```
