# Wholesale electricity prices

Prices in the regions of the National Electricity Market (NEM), every
five minutes or every half-hour, for energy or for frequency control
services.

## Usage

``` r
aemo_price(
  region = NULL,
  start,
  end,
  interval = c("5min", "30min"),
  market = c("energy", "fcas"),
  intervention = FALSE
)
```

## Source

AEMO, tables `DISPATCHPRICE` and `TRADINGPRICE`, from
<https://nemweb.com.au/Reports/Current/>.

## Arguments

- region:

  One or more of `"NSW1"`, `"QLD1"`, `"SA1"`, `"TAS1"` and `"VIC1"`.
  `NULL` (default) gives all five.

- start, end:

  The period, as dates, date-times or text such as `"2026-11-15 14:30"`.
  See **Times**.

- interval:

  `"5min"` (default) or `"30min"`.

- market:

  `"energy"` (default), or `"fcas"` for the frequency control ancillary
  services that keep the power system at 50 hertz.

- intervention:

  `FALSE` (default) returns the pricing run. `TRUE` returns both runs,
  told apart by the column `intervention` (0 for pricing, 1 for
  physical). It applies to five-minute prices only.

## Value

A data frame sorted by time and region.

- settlementdate:

  End of the interval, in market time.

- regionid:

  Region.

- rrp:

  Energy price, AUD per MWh.

- rop:

  Energy price before any cap or override, AUD per MWh.

- raise1secrrp, raise6secrrp, raise60secrrp, raise5minrrp, raiseregrrp,
  lower1secrrp, lower6secrrp, lower60secrrp, lower5minrrp, lowerregrrp:

  With `market = "fcas"`, in place of `rrp` and `rop`: the price of each
  service, AUD per MW per hour. The one-second services began at 13:00
  on 9 October 2023 and are `NA` before that. AEMO's monthly archive
  leaves them out until August 2024, so they are also `NA` from then to
  31 July 2024, with a warning.

Five-minute tables also have `intervention`. Those for energy have
`apcflag`, `marketsuspendedflag` and `price_status` (`"FIRM"` or
`"NOT FIRM"`) too, as AEMO publishes them.

## Times

Every time is market time: Australian Eastern Standard Time (UTC+10) all
year, with no daylight saving. A row has the time its interval **ends**,
so `00:05` is the five minutes from 00:00 to 00:05.

`start` and `end` pick the intervals that end after `start` and up to
`end`. One whole day is `start = "2026-11-15", end = "2026-11-16"`,
which gives 288 five-minute intervals for each region. A date-time
object such as [`Sys.time()`](https://rdrr.io/r/base/Sys.time.html) is
converted to market time.

## Where the prices come from

`rrp` is the regional reference price, the one the market settles on,
after any cap or administered price. `rop` is the price before those
were applied, and `apcflag` is above zero where one was.

A suspension of the market is different. AEMO then replaces the price as
well, but often leaves `apcflag` at 0: in June 2022 at two thirds of the
prices that it replaced. `marketsuspendedflag` was 2 while AEMO replaced
prices, and 1 in the last day and a half, when it did not. AEMO's
archive has it from January 2018, and it is `NA` before. To find every
price that was changed, compare `rrp` with `rop`.

Prices come from AEMO's monthly archive when it has the month, because
those include later revisions. It starts in January 2015, and a month
usually appears there by the middle of the next one. Newer prices come
from NEMweb's daily and five-minute files. The addresses read are in
`attr(x, "aemo_source")`.

If NEMweb lacks part of the period, a warning says which part. If it has
none of it, there is an error. One month of prices is a download of
about 2 MB. A request that needs more than 500 MB stops and says so: see
`options(aemo.max_download_mb = )` in
[aemo-package](https://charlescoverdale.github.io/aemo/reference/aemo-package.md).

## Half-hour prices

Until 30 September 2021 the market settled on half-hour prices, each the
average of six five-minute ones. For that period `interval = "30min"`
returns AEMO's own `TRADINGPRICE` table. Since then the market has
settled every five minutes, so half-hour prices are worked out here, as
the plain average of the six five-minute prices. A half-hour that lacks
one of them is left out, with a warning.

## Interventions

When AEMO intervenes in the market it runs dispatch twice: a pricing
run, which sets the price, and a physical run, which sets what units are
told to do.

## Examples

``` r
if (FALSE) { # interactive()
p <- aemo_price("NSW1", "2026-11-15", "2026-11-16")
head(p)
}
```
