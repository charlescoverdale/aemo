# Delete saved files

Downloads are kept, so that asking again is quick. This deletes them.

## Usage

``` r
aemo_clear_cache()
```

## Value

`NULL`, invisibly. A message says how many files were deleted.

## Details

They are in `tools::R_user_dir("aemo", "cache")`, or in the folder set
with `options(aemo.cache_dir = )`. In a folder you set, only files that
this package saved are deleted. Anything else there is left alone.

## Examples

``` r
# With a temporary folder, so that your own saved files stay
old <- options(aemo.cache_dir = file.path(tempdir(), "aemo"))
aemo_clear_cache()
#> Deleted 0 saved files from /tmp/RtmpBVHZIm/aemo.
options(old)
```
