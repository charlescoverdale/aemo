# Configure request throttling

Sets the pause between requests to NEMweb. The default is one second.
NEMweb is a shared public server and turns away clients that ask too
quickly, so shorten the pause with care.

## Usage

``` r
aemo_throttle(delay = 1)
```

## Arguments

- delay:

  Seconds between requests, above zero.

## Value

The previous value, invisibly.

## See also

Other configuration:
[`aemo_cache_info()`](https://charlescoverdale.github.io/aemo/reference/aemo_cache_info.md),
[`aemo_clear_cache()`](https://charlescoverdale.github.io/aemo/reference/aemo_clear_cache.md)

## Examples

``` r
old <- aemo_throttle(2)
aemo_throttle(old)
```
