# List files in a NEMweb folder

Reads one of NEMweb's folder pages. Use it to find reports that aemo has
no function for, then fetch them with
[`aemo_nemweb_download()`](https://charlescoverdale.github.io/aemo/reference/aemo_nemweb_download.md).

## Usage

``` r
aemo_nemweb_ls(path)
```

## Source

AEMO NEMweb, <https://nemweb.com.au>.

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
#> 2 PUBLIC_DISPATCHIS_202612251150_0000000555969378.zip 2026-12-25 11:45:00 20210
#> 3 PUBLIC_DISPATCHIS_202612251155_0000000555970061.zip 2026-12-25 11:50:00 19710
#> 4 PUBLIC_DISPATCHIS_202612251200_0000000555970629.zip 2026-12-25 11:55:00 19735
#> 5 PUBLIC_DISPATCHIS_202612251205_0000000555971222.zip 2026-12-25 12:01:00 19792
#> 6 PUBLIC_DISPATCHIS_202612251210_0000000555971923.zip 2026-12-25 12:05:00 19781
#>   is_dir
#> 1   TRUE
#> 2  FALSE
#> 3  FALSE
#> 4  FALSE
#> 5  FALSE
#> 6  FALSE
#>                                                                                                            url
#> 1                                           https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/DUPLICATE
#> 2 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612251150_0000000555969378.zip
#> 3 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612251155_0000000555970061.zip
#> 4 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612251200_0000000555970629.zip
#> 5 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612251205_0000000555971222.zip
#> 6 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612251210_0000000555971923.zip
options(op)
# }
```
