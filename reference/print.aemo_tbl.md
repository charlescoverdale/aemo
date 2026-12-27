# Print an aemo_tbl

Shows what the data are, where they came from and the first rows. The
full list of files read is in `attr(x, "aemo_source")`.

## Usage

``` r
# S3 method for class 'aemo_tbl'
print(x, n = 10L, ...)
```

## Arguments

- x:

  An `aemo_tbl`.

- n:

  Number of rows to show.

- ...:

  Passed to the data frame print method.

## Value

`x`, invisibly.

## Examples

``` r
aemo_regions()
#> # NEM regions
#> # Source:  https://nemweb.com.au
#> # Licence: AEMO Copyright Permissions Notice
#> # 5 rows, 6 columns
#> 
#>   region            name state       wall_timezone    market_timezone
#> 1   NSW1 New South Wales   NSW    Australia/Sydney Australia/Brisbane
#> 2   QLD1      Queensland   QLD  Australia/Brisbane Australia/Brisbane
#> 3    SA1 South Australia    SA  Australia/Adelaide Australia/Brisbane
#> 4   TAS1        Tasmania   TAS    Australia/Hobart Australia/Brisbane
#> 5   VIC1        Victoria   VIC Australia/Melbourne Australia/Brisbane
#>    commenced
#> 1 1998-12-13
#> 2 1998-12-13
#> 3 1998-12-13
#> 4 2005-05-29
#> 5 1998-12-13
```
