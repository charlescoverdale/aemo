# Flows between regions

Flow, limits and losses on the interconnectors between regions of the
National Electricity Market (NEM), every five minutes.

## Usage

``` r
aemo_interconnector(flow = NULL, start, end, intervention = FALSE)
```

## Source

AEMO, table `DISPATCHINTERCONNECTORRES`, from
<https://nemweb.com.au/Reports/Current/>. Names and directions: AEMO's
table `INTERCONNECTOR`, and AEMO (2024), *Interconnector Capabilities*.

## Arguments

- flow:

  One or more interconnector codes, such as `"VIC1-NSW1"`. `NULL`
  (default) gives all of them.

- start, end:

  The period, as dates, date-times or text such as `"2026-11-15 14:30"`.
  See **Times**.

- intervention:

  When AEMO intervenes in the market it runs dispatch twice. `FALSE`
  (default) returns the physical run, the one that was carried out.
  `TRUE` returns both, told apart by the column `intervention` (0 for
  the pricing run, 1 for the physical run).

## Value

A data frame sorted by time and interconnector.

- settlementdate:

  End of the interval, in market time.

- interconnectorid:

  Interconnector code.

- meteredmwflow:

  Measured flow at the start of the interval, MW.

- mwflow:

  Target flow for the end of the interval, MW.

- mwlosses:

  Calculated losses, MW.

- exportlimit, importlimit:

  The most that could flow in the positive direction, and the limit in
  the other direction, MW.

- marginalvalue:

  Shadow price of the interconnector's own limit, AUD per MWh. It is
  nearly always zero, because the limits printed here come from network
  constraints (`exportgenconid` and `importgenconid`), and what those
  cost is not in this table.

- marginalloss:

  Marginal loss factor between the regions.

- exportgenconid, importgenconid:

  AEMO's code for the network constraint that set each limit.

- violationdegree:

  How far the interconnector's constraints were broken.

- intervention:

  Which run the row is from.

## Direction and timing

A positive flow runs in the direction of the first column below.

|  |  |  |
|----|----|----|
| Code | Positive flow | Name |
| `N-Q-MNSP1` | New South Wales to Queensland | Terranora (Directlink) |
| `NSW1-QLD1` | New South Wales to Queensland | QNI |
| `NSW1-SA1` | New South Wales to South Australia | Project EnergyConnect, from 1 October 2026 |
| `T-V-MNSP1` | Tasmania to Victoria | Basslink |
| `V-S-MNSP1` | Victoria to South Australia | Murraylink |
| `V-SA` | Victoria to South Australia | Heywood |
| `VIC1-NSW1` | Victoria to New South Wales | VNI |

`meteredmwflow` is what was measured at the **start** of the interval.
`mwflow` is the target for the **end** of it.

## Missing periods

If NEMweb lacks part of the period, a warning says which part. If it has
none of it, there is an error. One month is a download of about 2 MB. A
request that needs more than 500 MB stops and says so: see
`options(aemo.max_download_mb = )` in
[aemo-package](https://charlescoverdale.github.io/aemo/reference/aemo-package.md).

## Times

Every time is market time: Australian Eastern Standard Time (UTC+10) all
year, with no daylight saving. A row has the time its interval **ends**,
so `00:05` is the five minutes from 00:00 to 00:05.

`start` and `end` pick the intervals that end after `start` and up to
`end`. One whole day is `start = "2026-11-15", end = "2026-11-16"`,
which gives 288 five-minute intervals for each region. A date-time
object such as [`Sys.time()`](https://rdrr.io/r/base/Sys.time.html) is
converted to market time.

## Examples

``` r
if (FALSE) { # interactive()
f <- aemo_interconnector("NSW1-QLD1", "2026-12-20", "2026-12-21")
f[1:6, c("settlementdate", "meteredmwflow", "exportlimit", "importlimit")]
}
```
