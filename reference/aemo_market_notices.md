# Market notices

AEMO's notices to the market: forecasts and declarations of a lack of
reserve, directions, use of the reserve trader, market suspensions,
administered prices, prices under review, network events and more.

## Usage

``` r
aemo_market_notices(start, end, notice_type = NULL, region = NULL)
```

## Source

AEMO, `MARKETNOTICEDATA` table and market notice reports, from
<https://nemweb.com.au>.

## Arguments

- start, end:

  Period, by time of issue. A date means midnight at its start, so one
  day is `start = "2022-06-15", end = "2022-06-16"`. Times are market
  time (UTC+10, no daylight saving).

- notice_type:

  Words to look for, such as `"LOR3"` or `"MARKET SUSPENSION"`. A notice
  with any of them is returned.

- region:

  Region codes. The default is every notice, whether or not it names a
  region.

## Value

An `aemo_tbl` data frame with one row per notice:

- noticeid:

  AEMO's number for the notice.

- effectivedate:

  Time of issue.

- typeid:

  AEMO's type of notice.

- externalreference:

  Title.

- reason:

  Text of the notice.

## What AEMO keeps

Two sets of notices are public, with a gap between them:

- January 2015 to July 2024, in the monthly archive.

- About the last two months, on NEMweb. Each notice is a file of its
  own, and the package reads one a second, so a week takes a few minutes
  the first time.

A period in the gap is an error. A period that is partly in it gives a
warning.

## Finding notices

`typeid` is broad: every notice about a lack of reserve is a
`"RESERVE NOTICE"`. So `notice_type` looks for your words in the type,
the title and the text. It matches the start of a word and ignores case:
`"LOR"` finds LOR1, LOR2 and LOR3. A notice that cancels a declaration,
or only mentions it, matches too.

Notices have no field for the region. `region` finds those that name it,
such as "NSW Region", "New South Wales" or "VIC1-NSW1".

## See also

Other dispatch:
[`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md),
[`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md),
[`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md),
[`aemo_fcas_enablement()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas_enablement.md),
[`aemo_gencon()`](https://charlescoverdale.github.io/aemo/reference/aemo_gencon.md),
[`aemo_interconnector()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnector.md),
[`aemo_outages()`](https://charlescoverdale.github.io/aemo/reference/aemo_outages.md),
[`aemo_spd_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_spd_constraints.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  # The day AEMO suspended the market
  n <- aemo_market_notices("2022-06-15", "2022-06-16",
                           notice_type = "MARKET SUSPENSION")
  n[, c("effectivedate", "externalreference")]
  cat(n$reason[1])
})
#> Downloading
#> <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2022/MMSDM_2022_06/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_DVD_MARKETNOTICEDATA_202206010000.zip>
#> AEMO ELECTRICITY MARKET NOTICE
#> Declaration of electricity market suspension
#> AEMO declares the spot market suspended in New South Wales, Queensland, South Australia, Tasmania and Victoria with Market Suspension Schedule Pricing (refer NER clause 3.14.5(b)) from Trading Interval 1405 hrs on 15 June 2022 until further notice.
#> Dispatch prices for the first one or two dispatch intervals of this market suspension will be reviewed manually.
#> 
#> AEMO has determined that it is necessary to suspend the spot market in all regions under NER clause 3.14.3(s)3) because it has become impossible to operate the spot market in accordance with the provisions of the Rules.
#> Manager NEM Real Time Operation
options(op)
# }
```
