# Offers from generators, batteries and loads

What each unit offered to sell or buy, at which prices, for energy and
for each FCAS market.

## Usage

``` r
aemo_bids(
  duid,
  start,
  end,
  resolution = c("day", "period", "joined"),
  allow_large = FALSE
)
```

## Source

AEMO, `BIDDAYOFFER_D` and `BIDPEROFFER_D` tables, from
<https://nemweb.com.au>.

## Arguments

- duid:

  One or more dispatchable unit identifiers, such as `"BW01"`. See
  [`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md).

- start, end:

  Start and end of the period, in market time. With `resolution = "day"`
  you get every market day that the period touches, so
  `start = "2026-11-15 04:00", end = "2026-11-16 04:00"` is one day and
  `start = "2026-11-15"` also brings in the market day of the 14th.

- resolution:

  `"day"` (default), `"period"` or `"joined"`. See **How an offer
  works**.

- allow_large:

  Logical. `TRUE` lifts the limit on the size of a download (option
  `aemo.max_download_mb`, 500 by default) for this call.

## Value

An `aemo_tbl` data frame with:

- settlementdate:

  The market day, as a date.

- interval_datetime:

  End of the interval, except for `"day"`.

- duid, bidtype, direction:

  The unit; the market, `"ENERGY"` or an FCAS service such as
  `"RAISE6SEC"`; and whether the offer is to generate (`"GEN"`), to
  consume (`"LOAD"`) or both (`"BIDIRECTIONAL"`). Blank in files from
  before 2024.

- offerdate:

  When the offer was made.

- priceband1 to priceband10:

  Prices, AUD per MWh for energy and AUD per MW per hour for FCAS.
  `"day"` and `"joined"`.

- bandavail1 to bandavail10:

  MW offered in each band. `"period"` and `"joined"`.

- maxavail:

  The most the unit offers in the interval, in MW. The amounts in the
  bands can add up to more. `"period"` and `"joined"`.

`"day"` also has `participantid`, `entrytype` (`"DAILY"` if made before
12:30 on the day before, otherwise `"REBID"`), `rebidexplanation`,
`dailyenergyconstraint`, `minimumload` and the fast-start times `t1` to
`t4`. `"period"` and `"joined"` also have `fixedload`, `rocup` and
`rocdown` (ramp rates in MW per minute), `pasaavailability`, and for
FCAS `enablementmin`, `enablementmax`, `lowbreakpoint` and
`highbreakpoint`.

## How an offer works

A unit offers its capacity in ten price bands. The ten prices are fixed
at 12:30 on the day before and hold for the whole market day, which runs
from 04:00 to 04:00. The amount offered in each band is set for every
five-minute interval and can be changed by a rebid until shortly before
dispatch.

AEMO publishes the two parts in separate tables, the morning after:

- `resolution = "day"`:

  `BIDDAYOFFER_D`: one row per unit, market and day, with the prices.
  The row is the offer in force when the market day began, so
  `offerdate`, `entrytype` and `rebidexplanation` do not cover rebids
  made later in the day.

- `resolution = "period"`:

  `BIDPEROFFER_D`: one row per interval, with the amounts in the offer
  that was used. `offerdate` shows when it was made.

- `resolution = "joined"`:

  The amounts with the prices beside them.

Every version of every offer, with the reasons for rebids, is in the
folder `/Reports/Current/Next_Day_Offer_Energy_SPARSE/`. Read it with
[`aemo_read_nemweb()`](https://charlescoverdale.github.io/aemo/reference/aemo_read_nemweb.md).

## What AEMO keeps

About 60 days of daily files of 9 MB, and a monthly file of the prices
(about 2 MB) and of the amounts (about 190 MB). **The monthly archive
has neither table from March 2021 to July 2024.**

## See also

Other dispatch:
[`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md),
[`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md),
[`aemo_fcas_enablement()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas_enablement.md),
[`aemo_gencon()`](https://charlescoverdale.github.io/aemo/reference/aemo_gencon.md),
[`aemo_interconnector()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnector.md),
[`aemo_market_notices()`](https://charlescoverdale.github.io/aemo/reference/aemo_market_notices.md),
[`aemo_outages()`](https://charlescoverdale.github.io/aemo/reference/aemo_outages.md),
[`aemo_spd_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_spd_constraints.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  # The latest full market day (a 9 MB download)
  day <- Sys.Date() - 2
  b <- aemo_bids("BW01", paste(day, "04:00"), paste(day + 1, "04:00"))
  b[b$bidtype == "ENERGY", c("settlementdate", "priceband1", "priceband10")]
})
#> # Offers (day), BW01
#> # Source:  https://nemweb.com.au/Reports/CURRENT/Bidmove_Complete/PUBLIC_BIDMOVE_COMPLETE_20261225_0000000556102389.zip
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:44 UTC
#> # 1 row, 3 columns
#> 
#>   settlementdate priceband1 priceband10
#> 1     2026-12-25     -962.3       22200
options(op)
# }
```
