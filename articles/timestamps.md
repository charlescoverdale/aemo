# Times, half-hours and interventions

Four things about AEMO’s data are easy to get wrong: the clock, which
end of an interval its name refers to, the change from half-hour to
five-minute settlement, and the two sets of results AEMO publishes when
it steps in. This guide shows each one with real figures.

``` r

library(aemo)
```

## The market has its own clock

Market time is UTC+10 all year. There is no daylight saving, so in
summer it is an hour behind the clocks in Sydney and Melbourne. Every
time in this package is market time. Its time zone is
`"Australia/Brisbane"`, because Queensland has no daylight saving
either.

``` r

p <- aemo_price("NSW1", "2026-11-09 12:00", "2026-11-09 12:15")
attr(p$settlementdate, "tzone")
#> [1] "Australia/Brisbane"

data.frame(
  market = format(p$settlementdate, "%H:%M"),
  sydney = format(p$settlementdate, "%H:%M", tz = "Australia/Sydney"),
  adelaide = format(p$settlementdate, "%H:%M", tz = "Australia/Adelaide"),
  utc = format(p$settlementdate, "%H:%M", tz = "UTC"))
#>   market sydney adelaide   utc
#> 1  12:05  13:05    12:35 02:05
#> 2  12:10  13:10    12:40 02:10
#> 3  12:15  13:15    12:45 02:15
```

Text and dates you pass in are read as market time. A time object that
carries its own zone, such as
[`Sys.time()`](https://rdrr.io/r/base/Sys.time.html), is converted.

## An interval is named by the time it ends

The price at 12:05 is for the five minutes from 12:00 to 12:05. So
`start` and `end` pick the intervals that end after `start`, up to and
including `end`. The request above, from 12:00 to 12:15, gives three:
12:05, 12:10 and 12:15.

This makes periods join up without gaps or repeats. A day is midnight to
midnight, and its last interval is stamped 00:00 on the next date:

``` r

day <- aemo_price("NSW1", "2026-11-09", "2026-11-10")
nrow(day)
#> [1] 288
range(day$settlementdate)
#> [1] "2026-11-09 00:05:00 AEST" "2026-11-10 00:00:00 AEST"
```

To group by hour or by date, step back to the start of each interval
first. If you do not, the last interval of every hour is counted in the
next one.

``` r

start_of <- day$settlementdate - 5 * 60
table(format(start_of, "%d %b"))
#> 
#> 09 Nov 
#>    288
table(format(day$settlementdate, "%d %b"))
#> 
#> 09 Nov 10 Nov 
#>    287      1
```

One column works the other way. `scadavalue`, the metered output of a
unit in
[`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md),
is measured at the **start** of the interval it is filed under. The help
page has an example.

## Half-hours until October 2021

The market has always been dispatched every five minutes. Until 30
September 2021 it was settled every half-hour, at a price that was the
average of the six dispatch prices. From 1 October 2021 it is settled
every five minutes.

[`aemo_price()`](https://charlescoverdale.github.io/aemo/reference/aemo_price.md)
covers the change. Ask for `interval = "30min"` and you get AEMO’s own
half-hour price before the change, and the average of six prices after
it:

``` r

half <- aemo_price("NSW1", "2021-09-30 23:00", "2021-10-01 01:00", interval = "30min")
half[, c("settlementdate", "rrp")]
#> # 30min energy prices, NSW1
#> # Source:  https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2021/MMSDM_2021_09/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_DVD_TRADINGPRICE_202109010000.zip
#> #          and 1 more file
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:19 GMT
#> # 4 rows, 2 columns
#> 
#>        settlementdate      rrp
#> 1 2021-09-30 23:30:00 48.83000
#> 2 2021-10-01 00:00:00 48.10000
#> 3 2021-10-01 00:30:00 54.22894
#> 4 2021-10-01 01:00:00 54.99144
```

You can check the first of these from the five-minute prices. AEMO
rounds it to the cent.

``` r

five <- aemo_price("NSW1", "2021-09-30 23:00", "2021-09-30 23:30")
five$rrp
#> [1] 50.00000 50.54428 50.00000 44.48251 50.00000 47.96000
mean(five$rrp)
#> [1] 48.83113
```

A half-hour with any of its six prices missing is left out, not averaged
from the rest.

## When AEMO steps in, there are two answers

Sometimes AEMO overrides the market, for example by directing a
generator to run to keep the system secure. It then solves each interval
twice:

- the **pricing run** works out the price as if it had not stepped in,
- the **physical run** works out what units were in fact told to do.

AEMO marks these with `intervention` 0 and 1. They can give different
prices. On 10 March 2019 an intervention began with the interval ending
07:35:

``` r

both <- aemo_price("SA1", "2019-03-10 07:25", "2019-03-10 07:45", intervention = TRUE)
both[, c("settlementdate", "rrp", "intervention")]
#> # 5min energy prices, SA1
#> # Source:  https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2019/MMSDM_2019_03/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_DVD_DISPATCHPRICE_201903010000.zip
#> # Licence: AEMO Copyright Permissions Notice
#> # Read:    2026-12-27 01:19 GMT
#> # 7 rows, 3 columns
#> 
#>        settlementdate      rrp intervention
#> 1 2019-03-10 07:30:00 70.58952            0
#> 2 2019-03-10 07:35:00 65.47524            0
#> 3 2019-03-10 07:35:00 65.47524            1
#> 4 2019-03-10 07:40:00 72.93063            0
#> 5 2019-03-10 07:40:00 71.00001            1
#> 6 2019-03-10 07:45:00 85.69337            0
#> 7 2019-03-10 07:45:00 84.71060            1
```

The functions choose the run that suits the question, so you do not need
to filter:

| You ask for                                    | You get          |
|------------------------------------------------|------------------|
| Prices, demand, constraints                    | The pricing run  |
| Unit targets, ancillary service amounts, flows | The physical run |

Use `intervention = TRUE` to see both. Outside an intervention there is
one run, marked 0.

## Forecasts have two times

A forecast has the time it was made for and the run it came from. AEMO
labels a half-hourly run by the half-hour it was about to begin, so the
run labelled 11:00 comes out just after 10:30.
[`aemo_predispatch()`](https://charlescoverdale.github.io/aemo/reference/aemo_predispatch.md)
and
[`aemo_pasa()`](https://charlescoverdale.github.io/aemo/reference/aemo_pasa.md)
return both times: `run_datetime`, and `interval_datetime` (or `day` for
the two-year outlook).

With no dates you get the newest run. With `start` and `end` you get
every run in that period, which is what you need to see how a forecast
changed as the time came nearer.

## The market day starts at 4 am

Offers are made for a market day that runs from 04:00 to 04:00. An offer
for 9 November covers 04:05 on the 9th to 04:00 on the 10th.
[`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md)
finds the right market days for the period you give.
