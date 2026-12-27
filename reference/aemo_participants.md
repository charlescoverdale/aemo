# Companies and the units they are registered for

Companies and the units they are registered for

## Usage

``` r
aemo_participants(as_of = NULL)
```

## Source

AEMO, `PARTICIPANT` table and those in
[`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md),
from <https://nemweb.com.au>.

## Arguments

- as_of:

  A date. The default is today.

## Value

An `aemo_tbl` data frame with one row per unit, sorted by company:
`participantid`, `name`, `participantclassid`, `duid`, `stationname`,
`stationid`, `regionid`, `dispatchtype`, `schedule_type` and
`registeredcapacity`. A company is often a subsidiary, so one corporate
group can have several names.

## See also

Other reference:
[`aemo_dlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_dlf.md),
[`aemo_interconnectors()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnectors.md),
[`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md),
[`aemo_price_caps()`](https://charlescoverdale.github.io/aemo/reference/aemo_price_caps.md),
[`aemo_regions()`](https://charlescoverdale.github.io/aemo/reference/aemo_regions.md),
[`aemo_settlement()`](https://charlescoverdale.github.io/aemo/reference/aemo_settlement.md),
[`aemo_snapshot()`](https://charlescoverdale.github.io/aemo/reference/aemo_snapshot.md),
[`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  p <- aemo_participants()
  p[grepl("AGL", p$name), c("name", "duid", "stationname")]
})
#> Downloading
#> <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23DUDETAIL%23FILE01%23202611010000.zip>
#> Downloading
#> <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23STATION%23FILE01%23202611010000.zip>
#> Downloading
#> <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23PARTICIPANT%23FILE01%23202611010000.zip>
#> Downloading
#> <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23DUALLOC%23FILE01%23202611010000.zip>
#> Downloading
#> <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23GENUNITS%23FILE01%23202611010000.zip>
#> # NEM participants and their units on 2026-12-27
#> # Source:  https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23PARTICIPANT%23FILE01%23202611010000.zip
#> #          and 1 more file
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:46 UTC
#> # 46 rows, 3 columns
#> 
#>                                  name     duid
#> 4   AGL Australia Markets Pty Limited     ICSM
#> 5         AGL South Australia Pty Ltd VSSAE1V1
#> 6     AGL Energy Services Pty Limited  DRAESN3
#> 7     AGL Energy Services Pty Limited  DRAESS1
#> 8            AGL Liddell BESS Pty Ltd  LDBESS1
#> 133         AGL Dalrymple Pty Limited  DALNTH1
#> 370    AGL Loy Yang Marketing Pty Ltd     LYA1
#> 371    AGL Loy Yang Marketing Pty Ltd     LYA2
#> 372    AGL Loy Yang Marketing Pty Ltd     LYA3
#> 373    AGL Loy Yang Marketing Pty Ltd     LYA4
#>                                     stationname
#> 4   ISIS Central Sugar Mill Co-generation Plant
#> 5                                 VPP AGLE SA 1
#> 6                                       DRAESN3
#> 7                                       DRAESS1
#> 8         Liddell Battery Energy Storage System
#> 133                        Dalrymple North BESS
#> 370                    LOY YANG A POWER STATION
#> 371                    LOY YANG A POWER STATION
#> 372                    LOY YANG A POWER STATION
#> 373                    LOY YANG A POWER STATION
#> # ... 36 more rows
options(op)
# }
```
