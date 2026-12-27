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
#> 2 PUBLIC_DISPATCHIS_202612251230_0000000555974470.zip 2026-12-25 12:26:00 19726
#> 3 PUBLIC_DISPATCHIS_202612251235_0000000555975029.zip 2026-12-25 12:30:00 19830
#> 4 PUBLIC_DISPATCHIS_202612251240_0000000555975682.zip 2026-12-25 12:35:00 19632
#> 5 PUBLIC_DISPATCHIS_202612251245_0000000555976326.zip 2026-12-25 12:40:00 19680
#> 6 PUBLIC_DISPATCHIS_202612251250_0000000555976962.zip 2026-12-25 12:47:00 19678
#>   is_dir
#> 1   TRUE
#> 2  FALSE
#> 3  FALSE
#> 4  FALSE
#> 5  FALSE
#> 6  FALSE
#>                                                                                                            url
#> 1                                           https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/DUPLICATE
#> 2 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612251230_0000000555974470.zip
#> 3 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612251235_0000000555975029.zip
#> 4 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612251240_0000000555975682.zip
#> 5 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612251245_0000000555976326.zip
#> 6 https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612251250_0000000555976962.zip
options(op)
# }
```
