# Changelog

## aemo (development version)

### Labels

- [`rbind()`](https://rdrr.io/r/base/cbind.html) of two tables kept only
  the first one’s heading, so prices for Victoria under prices for New
  South Wales were labelled “NSW1”. The heading now names both, and
  leaves out what the tables do not share. With rows from elsewhere the
  result is a plain data frame.
- The help of
  [`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md)
  said that pumps are negative while they take power. They are positive,
  and so is the charging half of a battery registered as two units. Only
  a battery that is one unit is negative while it charges.
- The help of
  [`aemo_price()`](https://charlescoverdale.github.io/aemo/reference/aemo_price.md)
  says that `marketsuspendedflag` is `NA` before January 2018.

### Capacity on past dates

- `count_capacity` in
  [`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md)
  was `TRUE` for some stations twice, once whole and once as machines or
  under a second code: Gordon, Trevallyn, Poatina, Tungatinah, Catagunya
  and Lemonthyme in Tasmania (2005 to 2009 or 2010), Valley Power (2006
  to 2015), Guthega (to 2011), Blowering (to 2010) and Shoalhaven (to
  2003), a part of Upper Tumut’s supply (`SNUG4`, to 2000), and a pump
  until 2003. Tasmania came to 3,311 MW on 1 July 2005, and is 2,550.
  Lists for a day since July 2015 have not changed.

### Cut to six functions

Version 0.4.3 had 30 functions. The package now does one job: read
prices, demand, output and flows from AEMO’s files, and the list of
units they refer to. Fewer functions can be checked more thoroughly, and
kept working when AEMO changes its files.

| Removed | Use instead |
|----|----|
| `aemo_fcas()` | `aemo_price(market = "fcas")` |
| `aemo_participants()` | [`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md), which has the company of each unit |
| `aemo_mlf()`, `aemo_dlf()` | `aemo_units(as_of = )`, which has both loss factors, or AEMO’s [daily list](https://nemweb.com.au/Reports/Current/Marginal_Loss_Factors/) of transmission factors for this financial year and the last |
| `aemo_regions()`, `aemo_interconnectors()` | [`?aemo_price`](https://charlescoverdale.github.io/aemo/reference/aemo_price.md) and [`?aemo_interconnector`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnector.md), which list them |
| `aemo_bids()`, `aemo_constraints()`, `aemo_gencon()`, `aemo_spd_constraints()`, `aemo_fcas_enablement()`, `aemo_rooftop_pv()` | [NEMOSIS](https://github.com/UNSW-CEEM/NEMOSIS), in Python, which reads these tables |
| `aemo_predispatch()`, `aemo_pasa()` | [NEMSEER](https://github.com/UNSW-CEEM/NEMSEER), in Python, for past forecasts, or NEMweb’s [newest runs](https://nemweb.com.au/Reports/Current/PredispatchIS_Reports/) |
| `aemo_market_notices()` | NEMweb’s [notices](https://nemweb.com.au/Reports/Current/Market_Notice/) |
| `aemo_outages()` | NEMweb’s [network outages](https://nemweb.com.au/Reports/Current/Network/) |
| `aemo_gas()` | NEMweb’s files for the [short term trading market](https://nemweb.com.au/Reports/Current/STTM/) and for [Victoria](https://nemweb.com.au/Reports/Current/VicGas/) |
| `aemo_settlement()`, `aemo_price_caps()` | AEMO’s [monthly archive](https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/): the tables that start with `SET`, and `MARKET_PRICE_THRESHOLDS` |
| `aemo_nemweb_ls()`, `aemo_nemweb_download()` | The [folder pages](https://nemweb.com.au/Reports/Current/), [`download.file()`](https://rdrr.io/r/utils/download.file.html) and [`unzip()`](https://rdrr.io/r/utils/unzip.html) |
| `aemo_throttle()` | `options(aemo.throttle_delay = )` |
| `aemo_cache_info()` | `list.files(tools::R_user_dir("aemo", "cache"))` |
| `aemo_snapshot()` | `attr(x, "aemo_source")`, which lists the files a table came from |

### Results that were wrong

If you have used 0.4.3 for anything that matters, run it again.

- [`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md)
  gave every record since 1998 (23,427 rows) as the current list. It
  gives one row for each unit on the date you ask for. A new column,
  `count_capacity`, marks the entries that would be counted twice or
  that stand for no real plant: AEMO lists reserve contracts at 3,000 MW
  each, and 27 supply connections of 21 power stations at 25 to 100 MW,
  among them closed Liddell’s.
- `aemo_demand(measure = "native")` returned total demand, and
  `"operational"` was not AEMO’s operational demand either. The measures
  are now `"total"` (the default, and the same figures as before),
  `"operational"` and `"operational_less_snsg"`, each from its own
  table. `"native"` is an error.
- `aemo_price(interval = "30min")` gave a price for the first half-hour
  from only one of its six prices, and returned other columns that were
  not averages.
- `aemo_dispatch_units(measure = "target_mw")` gave solver statistics,
  with no units or targets in the table. With `"both"` there were no
  targets either, and if you named a unit the table was empty.
- [`aemo_interconnector()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnector.md)
  gave the run that sets prices. When AEMO intervenes, the run that was
  carried out is a different one, and that is now the default for flows,
  and for the targets of units.
- `start` and `end` now give the intervals that end after `start`, up to
  and including `end`. Before, the interval that ended at `start` was
  included, so an hour had 13 five-minute prices.

### Other changes

- **Further back.** Prices, demand, output and flows stopped about a
  year ago. They now go back to January 2015, from AEMO’s monthly
  archive.
- **Columns.** Each function returns the same columns with the same
  types every time, listed on its help page. A column or table that AEMO
  has renamed is an error that names it. Before, you got the first table
  in the file.
- **Missing data.** A gap in the period gives a warning that says where.
  The one-second prices for October 2023 to July 2024 are blank, with a
  warning: AEMO’s monthly archive leaves them out until August 2024.
- **Unknown codes.** A unit or interconnector that is not in the files
  is an error, not an empty table.
- **When NEMweb is down,** files already saved are used, with a warning
  that gives the date of the list they came from. When AEMO reissues a
  monthly file, it is downloaded again.
- **Large requests** stop and say how big they are if they need more
  than 500 MB. Change this with `options(aemo.max_download_mb = )`.
- **`region`** can be left out, which gives all five.
- **Errors** have classes, such as `aemo_no_data` and
  `aemo_bad_argument`.
- Saved files keep AEMO’s names. Files saved by older versions are not
  used:
  [`aemo_clear_cache()`](https://charlescoverdale.github.io/aemo/reference/aemo_clear_cache.md)
  deletes them.
- [`aemo_clear_cache()`](https://charlescoverdale.github.io/aemo/reference/aemo_clear_cache.md)
  deletes only files that aemo downloaded. If you had pointed
  `options(aemo.cache_dir = )` at a folder that held your own work, it
  deleted everything in it, including subfolders. The default folder was
  never affected.
- The package needs `httr2` 1.2.2 or later, and `rlang`, which error
  messages use. It no longer needs `openssl`.

### If you used a removed function

These faults are in version 0.4.3:

- `aemo_predispatch()` returned a table of solver statistics, with no
  prices or demand in it.
- `aemo_fcas_enablement()` returned times and no amounts.
- `aemo_rooftop_pv()` returned two estimates for each half-hour, so
  adding up the rows doubled the output.
- `aemo_price_caps()` had the wrong cumulative price threshold for nine
  of its eleven years, the wrong price cap for 2025-26 (AUD 17,500 for
  20,300) and an administered cap of AUD 300 throughout (it has been 600
  since December 2022).
- `aemo_dlf()` returned interconnector demand coefficients, not loss
  factors.
- `aemo_gencon()` and `aemo_spd_constraints()` found few of the
  constraints that bind: 1 of 17 in one half-hour.
- `aemo_outages()` ignored `region`, and half of what it returned had
  been withdrawn.
- `aemo_settlement("fcas_recovery")` stacked every settlement run, so
  adding up the rows could count an amount up to four times.
- `aemo_bids()` returned the wrong market day for the hours before
  04:00, and `resolution = "joined"` repeated a battery’s rows.
- `aemo_interconnectors()` had a code for Project EnergyConnect that
  AEMO does not use.

## aemo 0.4.3

CRAN release: 2026-11-01

Bug-fix release. Most queries for data more than about two days old
failed, the download cache never worked, `aemo_bids()` failed for every
date and `aemo_mlf()` outside July. Live tests that would have shown
this were being skipped.

### Queries older than two days work again

NEMweb now keeps the five-minute files in its `Current` directory for
only about two days; the package assumed 30. Any
[`aemo_price()`](https://charlescoverdale.github.io/aemo/reference/aemo_price.md),
[`aemo_demand()`](https://charlescoverdale.github.io/aemo/reference/aemo_demand.md),
[`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md)
or other NEMweb query for a day between two and 30 days ago therefore
looked only in `Current`, found nothing, and stopped with “No NEMweb
files matched the requested range”. Older days fell through to the
`Archive`, which failed too (see below). Each day is now read from an
`Archive` rollup when one exists and from `Current` otherwise, whatever
NEMweb’s retention.

- `Archive` rollups are zips of zips (a daily DispatchIS rollup holds
  the day’s 288 five-minute zips). The parser only looked for CSVs at
  the top level, so every `Archive` file was skipped as a failed
  download. Nested zips are now unpacked, and only the inner files
  inside the requested window are parsed: an hour’s query reads a dozen
  files, not 288.
- Weekly `Archive` rollups (TradingIS, used by `interval = "30min"`)
  were matched only to the first day they cover. They now count for all
  seven.
- The interval ending at 00:00 is now read from the previous day’s
  rollup, where NEMweb files it.
- When a range is older than NEMweb holds, the error now gives the
  earliest date available and points to MMSDM.
- When some files in a range fail to download, the result was returned
  with one “Skipping failed download” warning per file, which made an
  incomplete series easy to miss. There is now a single warning saying
  how many files are missing and that the result lacks those intervals
  (class `aemo_partial_download`); if every download fails the error has
  class `aemo_download_error`.

### Bids

- `aemo_bids()` failed for every date with “arguments imply differing
  number of rows: 0, 1”. Its default `resolution = "day"` (and
  `"joined"`) read `Next_Day_Offer_Energy`, which AEMO has emptied in
  favour of `Next_Day_Offer_Energy_SPARSE`, and listing an empty NEMweb
  folder crashed `aemo_nemweb_ls()`. Day bids are now read from
  `Bidmove_Complete`, which carries both `BIDDAYOFFER_D` and
  `BIDPEROFFER_D`, and an empty folder lists as an empty data frame.

- `resolution = "period"` returned `BIDDAYOFFER_D`, the daily table,
  because it took the first table in each `Bidmove_Complete` file. It
  now names `BIDPEROFFER_D`, and `"day"` names `BIDDAYOFFER_D`.

- Monthly archive rollups named by a single date
  (`PUBLIC_BIDMOVE_COMPLETE_20251002.zip`, which holds 2 October to 1
  November) were treated as covering that one day, so a request for any
  other day in the month missed them. A single-date rollup now runs to
  the next rollup; daily rollups are unaffected.

### Marginal loss factors

`aemo_mlf()` read the newest monthly MMSDM `TRANSMISSIONLOSSFACTOR`
file. Only the June file holds the full determination for the year
ahead; the other months carry a few revisions, so outside July the
function found too few rows and reported MMSDM as unreachable. Each
requested year is now built from its June file and the revisions after
it, keeping the latest version of each factor. `year = NULL` returns the
current financial year (previously documented as all years).

The `duid` filter did nothing, because MMSDM publishes MLFs by
connection point and the table has no `duid` column. DUIDs are now
mapped to connection points through
[`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md),
which adds a `duid` column. The help page also described a bundled
fallback table that the function deliberately does not have; it no
longer does.

### HTTPS

NEMweb now redirects `http://` to `https://`; the package requests
`https://nemweb.com.au` directly.

### The cache works

`aemo_sha256_file()` returned openssl’s `"hash"` object rather than a
plain string, so the integrity check against the stored digest always
failed: every cached file was reported as corrupt, deleted and
downloaded again. It now returns a plain string. It also closes the file
connection it opens, and `aemo_parse_csv()` no longer opens a text
connection per CSV line without closing it.

### Tests

The integration tests checked reachability against
`http://nemweb.com.au`, which now redirects to aemo.com.au and returns
403, so they were always skipped; their fixed 2021-2024 dates had also
aged out of NEMweb. They now probe the reports directory and use dates
relative to today.

## aemo 0.4.2

CRAN release: 2026-09-09

Maintenance release fixing a network-dependent test that could fail the
package check whenever the NEMweb archive was unreachable.

`aemo_fcas_enablement()` validated its `service` argument only after
fetching dispatch data, so an unknown service name surfaced the
underlying fetch error (for example “NEMweb returned HTTP 403”) rather
than the intended “No matching FCAS service columns” message. On check
machines that could not reach NEMweb this broke the bad-service-name
test in `test-dispatch.R`, producing an intermittent R CMD check ERROR
on the flavours where the archive happened to be unreachable.

The `service` argument is now validated before any network request, so a
bad name fails fast and offline. No change for valid calls.

## aemo 0.4.1

CRAN release: 2026-05-27

Maintenance release fixing a test-suite issue reported by CRAN on
2026-05-27. The
[`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md)
integration test made a live MMSDM request without a `skip_on_cran()`
guard, so it raised an error on CRAN check machines whenever the NEMweb
archive was unreachable. The test is now guarded like the other
network-dependent tests and split into a gated live check and an
offline-abort check that verifies the no-fallback behaviour. No
user-facing code changes.

## aemo 0.4.0

CRAN release: 2026-04-28

First release under new maintainership. Reclaims the archived `aemo`
package name (Imanuel Costigan, 2014-2020, v0.1.0 to v0.3.0, archived
2021-12-29). The prior package shipped three functions covering regional
prices and demand only; this release is an independent rewrite covering
the full NEMweb and MMSDM data surface and shares only the package name.

Version starts at 0.4.0 to sit strictly above the last archived version
(0.3.0).

### Data functions

#### Price and demand

- [`aemo_price()`](https://charlescoverdale.github.io/aemo/reference/aemo_price.md):
  5-min (DISPATCHPRICE) or 30-min (TRADINGPRICE) regional wholesale
  prices. Pre-5MS (before 2021-10-01) reads TRADINGIS; post-5MS 30-min
  prices are derived as the arithmetic mean of six 5-min dispatch prices
  within each trading interval, matching AEMO’s post-5MS TRADINGPRICE
  derivation.
- [`aemo_demand()`](https://charlescoverdale.github.io/aemo/reference/aemo_demand.md):
  regional operational, operational-less-SNSG, or native demand at 5-min
  resolution.
- `aemo_price_caps()`: static reference table of Market Price Cap,
  Floor, CPT, and APC by financial year. Per-row source citations to the
  specific AEMC determination.

#### Dispatch and flow

- [`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md):
  per-DUID generator output at 5-min. `measure = "scada_mw"` (default)
  returns SCADA actual; `"target_mw"` returns DISPATCHLOAD TOTALCLEARED;
  `"both"` returns INITIALMW + TOTALCLEARED + SCADAVALUE paired,
  enabling ramp-trajectory research.
- [`aemo_interconnector()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnector.md):
  NEM interconnector flows.
- `aemo_rooftop_pv()`: estimated rooftop PV actual or forecast.
- `aemo_fcas()`, `aemo_fcas_enablement()`: FCAS prices and enablement
  across the ten services live since 9 Oct 2023.
- `aemo_constraints()`: binding transmission and system constraints with
  shadow prices.
- `aemo_gencon()`: GENCONDATA constraint equations.
- `aemo_spd_constraints()`: SPD constraint coefficient tables
  (SPDREGIONCONSTRAINT, SPDINTERCONNECTORCONSTRAINT,
  SPDCONNECTIONPOINTCONSTRAINT). Required for nempy-style dispatch
  replication (Gorman et al. 2022 JOSS 7(70) 3596).
- `aemo_outages()`: NETWORK_OUTAGEDETAIL.
- `aemo_market_notices()`: MARKETNOTICEDATA feed (LOR, RERT,
  interventions, suspensions). Pairs with the above for market- event
  forensics (Rangarajan et al. 2025, Energy Economics 141).

#### Bids and forecasts

- `aemo_bids()`: generator bid stack. `resolution = "day"`
  (BIDDAYOFFER_D), `"period"` (BIDPEROFFER_D), or `"joined"` (the two
  inner-joined on (duid, settlementdate, bidtype) so price bands and
  volumes are accessible together).
- `aemo_predispatch()`: P5MIN or PREDISPATCH forecasts. Pass
  `run_datetime` to pin a specific forecast vintage (required for
  forecast-error research; mirrors NEMSEER’s workflow, Prakash 2023 JOSS
  8(92) 5883).
- `aemo_pasa()`: short-term or medium-term projected assessment of
  system adequacy. Default windows are horizon-aware.

#### Gas

- `aemo_gas()`: STTM and DWGM.

#### Reference and settlement

- [`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md):
  DUID registry. `as_of` argument performs an effective-date join on
  DUDETAILSUMMARY so historical queries see the registry as it was at
  any point in time (e.g. Liddell’s DUIDs pre-2023 retirement).
- `aemo_participants()`: PARTICIPANT + DUDETAILSUMMARY.
- `aemo_regions()`, `aemo_interconnectors()`: static metadata.
- `aemo_mlf()`, `aemo_dlf()`: marginal and distribution loss factors
  from MMSDM.
- `aemo_settlement()`: SETCFM (energy cashflow), SETFCASREGIONRECOVERY
  (FCAS recovery), and SETRESIDUECONTRACTPAYMENT (settlement residues)
  for gentailer reconciliation workflows.

#### Reproducibility

- `aemo_snapshot()`: returns a provenance record (source URL, SHA-256 of
  the table body, row count, retrieved-at timestamp) suitable for Zenodo
  deposit or paper appendix.

#### Low-level access and configuration

- `aemo_nemweb_ls()`, `aemo_nemweb_download()`: escape hatches for
  arbitrary NEMweb paths.
- `aemo_cache_info()`,
  [`aemo_clear_cache()`](https://charlescoverdale.github.io/aemo/reference/aemo_clear_cache.md),
  `aemo_throttle()`.

### Conventions

- All timestamps are POSIXct in `Australia/Brisbane` (AEST, UTC+10, no
  DST). NER cl. 2.2.6. Using `Australia/Sydney` would silently shift
  every summer interval by one hour.
- Period-ending timestamps throughout.
- `intervention = FALSE` (default) filters DISPATCHPRICE to the market
  pricing run (`INTERVENTION = 0`) used in settlement. Pass
  `intervention = TRUE` for intervention runs (e.g. the June 2022 NEM
  suspension).
- `options("aemo.base_url")` and `options("aemo.mmsdm_base")` override
  the NEMweb host endpoints, supporting the 30 April 2026 NEMweb URL
  migration without a reinstall.

### Data source

Data is published by AEMO at `nemweb.com.au` under the AEMO Copyright
Permissions Notice
<https://www.aemo.com.au/privacy-and-legal-notices/copyright-permissions>.
Downloads are cached to `tools::R_user_dir("aemo", "cache")` on first
use, with SHA-256 content verification on reuse.
