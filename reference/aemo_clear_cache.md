# Clear the aemo cache

In a folder set with `options(aemo.cache_dir = )`, only files that aemo
downloaded are deleted. Anything else there is left alone.

## Usage

``` r
aemo_clear_cache()
```

## Value

Invisibly returns `NULL`.

## See also

Other configuration:
[`aemo_cache_info()`](https://charlescoverdale.github.io/aemo/reference/aemo_cache_info.md),
[`aemo_throttle()`](https://charlescoverdale.github.io/aemo/reference/aemo_throttle.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = file.path(tempdir(), "aemo"))
aemo_clear_cache()
#> Removed 0 cached files from /tmp/Rtmp1WufIE/aemo.
options(op)
# }
```
