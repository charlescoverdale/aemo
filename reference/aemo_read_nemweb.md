# Read the tables in a NEMweb file

AEMO's files hold several tables one after another, which
[`utils::read.csv()`](https://rdrr.io/r/utils/read.table.html) cannot
read. This splits them and gives each column a type. It reads zipped
files, zips of zips, and plain CSV files.

## Usage

``` r
aemo_read_nemweb(path, table = NULL)
```

## Arguments

- path:

  Path to a file, such as
  [`aemo_nemweb_download()`](https://charlescoverdale.github.io/aemo/reference/aemo_nemweb_download.md)
  returns.

- table:

  Optional. Which table to read, as `"REPORT TABLE"` (for example
  `"DISPATCH PRICE"`). By default all of them are read, which needs a
  lot of memory for the monthly files.

## Value

With `table`, a data frame. Without, a named list of data frames. Times
are in market time (UTC+10).

## See also

Other low-level:
[`aemo_nemweb_download()`](https://charlescoverdale.github.io/aemo/reference/aemo_nemweb_download.md),
[`aemo_nemweb_ls()`](https://charlescoverdale.github.io/aemo/reference/aemo_nemweb_ls.md)

## Examples

``` r
f <- system.file("extdata", "PUBLIC_DISPATCHIS_202611151430.zip",
                 package = "aemo")
names(aemo_read_nemweb(f))
#> [1] "DISPATCH CASE_SOLUTION"     "DISPATCH LOCAL_PRICE"      
#> [3] "DISPATCH PRICE"             "DISPATCH REGIONSUM"        
#> [5] "DISPATCH INTERCONNECTORRES" "DISPATCH CONSTRAINT"       
#> [7] "DISPATCH INTERCONNECTION"  
aemo_read_nemweb(f, "DISPATCH PRICE")[, c("settlementdate", "regionid", "rrp")]
#>        settlementdate regionid       rrp
#> 1 2026-11-15 14:30:00     NSW1 129.72000
#> 2 2026-11-15 14:30:00     QLD1 116.51000
#> 3 2026-11-15 14:30:00      SA1 -30.00000
#> 4 2026-11-15 14:30:00     TAS1  -7.76914
#> 5 2026-11-15 14:30:00     VIC1  -8.00992
```
