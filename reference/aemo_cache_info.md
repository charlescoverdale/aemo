# Inspect the local aemo cache

Inspect the local aemo cache

## Usage

``` r
aemo_cache_info()
```

## Value

A list with `dir`, `n_files`, `size_bytes`, `size_human`, `files`.

## See also

Other configuration:
[`aemo_clear_cache()`](https://charlescoverdale.github.io/aemo/reference/aemo_clear_cache.md),
[`aemo_throttle()`](https://charlescoverdale.github.io/aemo/reference/aemo_throttle.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = file.path(tempdir(), "aemo"))
aemo_cache_info()
#> $dir
#> [1] "/tmp/Rtmp1WufIE/aemo"
#> 
#> $n_files
#> [1] 0
#> 
#> $size_bytes
#> [1] 0
#> 
#> $size_human
#> [1] "0 B"
#> 
#> $files
#> [1] name       size_bytes modified  
#> <0 rows> (or 0-length row.names)
#> 
options(op)
# }
```
