# Download a NEMweb file to the local cache

Download a NEMweb file to the local cache

## Usage

``` r
aemo_nemweb_download(url, cache = TRUE)
```

## Arguments

- url:

  Full address of a file, for example from
  [`aemo_nemweb_ls()`](https://charlescoverdale.github.io/aemo/reference/aemo_nemweb_ls.md).

- cache:

  Logical. Use the copy in the cache if there is one? `FALSE` downloads
  the file again.

## Value

Path to the file in the cache.

## See also

[`aemo_read_nemweb()`](https://charlescoverdale.github.io/aemo/reference/aemo_read_nemweb.md)
to read the tables in it.

Other low-level:
[`aemo_nemweb_ls()`](https://charlescoverdale.github.io/aemo/reference/aemo_nemweb_ls.md),
[`aemo_read_nemweb()`](https://charlescoverdale.github.io/aemo/reference/aemo_read_nemweb.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  files <- aemo_nemweb_ls("/Reports/Current/DispatchIS_Reports/")
  f <- aemo_nemweb_download(files$url[!files$is_dir][1])
  file.exists(f)
})
#> Downloading
#> <https://nemweb.com.au/Reports/CURRENT/DispatchIS_Reports/PUBLIC_DISPATCHIS_202612260120_0000000556076073.zip>
#> [1] TRUE
options(op)
# }
```
