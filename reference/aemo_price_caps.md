# Market price cap, floor and cumulative price threshold

The limits on NEM prices for each financial year from 2008-09, taken
from AEMO's own register. The table comes with the package, so this
needs no download.

## Usage

``` r
aemo_price_caps()
```

## Source

AEMO, `MARKET_PRICE_THRESHOLDS` and `REGIONAPCINTERVALS` tables, from
<https://nemweb.com.au>. The start of the AUD 300 administered cap is
from the [AEMC's 2008
determination](https://www.aemc.gov.au/markets-reviews-advice/determination-of-schedule-for-the-administered-pri).
AEMO's [guide to administered
pricing](https://www.aemo.com.au/-/media/files/electricity/nem/security_and_reliability/dispatch/policy_and_process/guide-to-administered-pricing.pdf)
explains how the threshold works.

## Value

An `aemo_tbl` data frame with one row for each period in which nothing
changed. 2021-22 and 2022-23 have two rows. The columns are `year`
(financial year, `"2025-26"`), `effective_from`, `effective_to` (the
last day), `market_price_cap_aud_per_mwh`,
`market_price_floor_aud_per_mwh`, `cumulative_price_threshold_aud`,
`administered_price_cap_aud_per_mwh` and
`administered_price_floor_aud_per_mwh`.

## Details

Prices normally stay between the market price floor and the market price
cap. If the prices of the last seven days in a region add up to more
than the cumulative price threshold, AEMO applies the administered cap
and floor there instead. Since 1 October 2021 the sum is over 2,016
five-minute prices. Before, it was over 336 half-hour prices, which is
why the threshold rose sixfold on that day while the market price cap
stayed the same.

The administered cap has been the same in every region since 25 May
2008. It rose from AUD 300 to AUD 600 on 1 December 2022.

## See also

Other reference:
[`aemo_dlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_dlf.md),
[`aemo_interconnectors()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnectors.md),
[`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md),
[`aemo_participants()`](https://charlescoverdale.github.io/aemo/reference/aemo_participants.md),
[`aemo_regions()`](https://charlescoverdale.github.io/aemo/reference/aemo_regions.md),
[`aemo_settlement()`](https://charlescoverdale.github.io/aemo/reference/aemo_settlement.md),
[`aemo_snapshot()`](https://charlescoverdale.github.io/aemo/reference/aemo_snapshot.md),
[`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md)

## Examples

``` r
caps <- aemo_price_caps()
tail(caps[, c("year", "market_price_cap_aud_per_mwh",
              "cumulative_price_threshold_aud")], 5)
#> # NEM market price caps, floors and cumulative price threshold
#> # Source:  https://nemweb.com.au
#> # Licence: AEMO Copyright Permissions Notice
#> # 5 rows, 3 columns
#> 
#>       year market_price_cap_aud_per_mwh cumulative_price_threshold_aud
#> 17 2022-23                        15500                        1398100
#> 18 2023-24                        16600                        1490200
#> 19 2024-25                        17500                        1573700
#> 20 2025-26                        20300                        1823600
#> 21 2026-27                        23200                        2225900

# The cap on a given day
day <- as.Date("2022-06-14")
caps[caps$effective_from <= day & caps$effective_to >= day, ]
#> # NEM market price caps, floors and cumulative price threshold
#> # Source:  https://nemweb.com.au
#> # Licence: AEMO Copyright Permissions Notice
#> # 1 row, 8 columns
#> 
#>       year effective_from effective_to market_price_cap_aud_per_mwh
#> 15 2021-22     2021-10-01   2022-06-30                        15100
#>    market_price_floor_aud_per_mwh cumulative_price_threshold_aud
#> 15                          -1000                        1359100
#>    administered_price_cap_aud_per_mwh administered_price_floor_aud_per_mwh
#> 15                                300                                 -300
```
