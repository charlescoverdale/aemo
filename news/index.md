# Changelog

## aemo (development version)

Every function was checked against AEMO’s own files and definitions, and
most were rewritten. **Results change.** In 0.4.3 several functions
returned the wrong table, ignored filters or could not find their data.
If you have used it for anything that matters, run it again.

### Results that were wrong

- [`aemo_predispatch()`](https://charlescoverdale.github.io/aemo/reference/aemo_predispatch.md)
  returned a table of solver statistics, with no prices or demand in it.
  It returns the forecasts.
- [`aemo_fcas_enablement()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas_enablement.md)
  returned times and no amounts. It returns the MW enabled in each
  service.
- [`aemo_rooftop_pv()`](https://charlescoverdale.github.io/aemo/reference/aemo_rooftop_pv.md)
  returned two estimates for each half-hour, from meters and from
  satellites, with nothing to say so. Adding up the rows doubled the
  output. It returns the better of the two. Use `estimates = "all"` for
  both.
- `aemo_demand(measure = "native")` returned total demand, and
  `"operational"` was not AEMO’s operational demand either. The measures
  are now `"total"` (the default, and the same figures as before),
  `"operational"` and `"operational_less_snsg"`, each from its own
  table. `"native"` is an error.
- [`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md)
  gave every record since 1998 (23,427 rows) as the current list. It
  gives one row for each unit on the date you ask for. A new column,
  `count_capacity`, marks the entries that would be counted twice or
  stand for no real plant: AEMO lists reserve contracts at 3,000 MW
  each.
- [`aemo_price_caps()`](https://charlescoverdale.github.io/aemo/reference/aemo_price_caps.md)
  had the wrong cumulative price threshold for nine of its eleven years,
  the wrong price cap for 2025-26 (AUD 17,500 for 20,300) and an
  administered cap of AUD 300 throughout (it has been 600 since December
  2022). The table is now built from AEMO’s own, from 2008-09 to
  2026-27.
- [`aemo_dlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_dlf.md)
  returned interconnector demand coefficients. It returns distribution
  loss factors.
- [`aemo_gencon()`](https://charlescoverdale.github.io/aemo/reference/aemo_gencon.md)
  and
  [`aemo_spd_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_spd_constraints.md)
  looked in one month’s file, which holds only what changed that month,
  so they found few of the constraints that bind (1 of 17 in one
  half-hour we checked). Pass them the result of
  [`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md)
  and they find the version in force.
- [`aemo_outages()`](https://charlescoverdale.github.io/aemo/reference/aemo_outages.md)
  ignored `region`. Half of what it returned had been withdrawn and
  never happened. Withdrawn outages are left out unless you ask. AEMO’s
  list has only planned outages, so `outage_type` has gone.
- `aemo_settlement("fcas_recovery")` returned every settlement run
  stacked together. AEMO settles each day several times, so adding up
  the rows counted each amount three or four times. It returns the
  latest run, and says which one it is.
- [`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md)
  returned the wrong market day for the hours before 04:00, and
  `resolution = "joined"` repeated a battery’s rows, matching prices for
  charging with quantities for discharging.
- `aemo_price(interval = "30min")` gave a price for the first half-hour
  from only one of its six prices, and returned other columns that were
  not averages.
- [`aemo_interconnectors()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnectors.md)
  had a code for Project EnergyConnect that AEMO does not use, and dates
  that could not be traced. A `commissioned` year with a source replaces
  them, and is `NA` where we found none.
- [`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md)
  and
  [`aemo_interconnector()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnector.md)
  gave the run that sets prices. When AEMO intervenes, the run that was
  carried out is a different one, and that is now the default for
  targets, amounts and flows.

### Things that did not work

- [`aemo_market_notices()`](https://charlescoverdale.github.io/aemo/reference/aemo_market_notices.md),
  [`aemo_gas()`](https://charlescoverdale.github.io/aemo/reference/aemo_gas.md),
  and
  [`aemo_settlement()`](https://charlescoverdale.github.io/aemo/reference/aemo_settlement.md)
  for cash flows and residues failed for every date we tried. They
  looked for folders and tables that do not exist or that AEMO does not
  publish. They are rewritten, and settlement gains energy and ancillary
  service amounts by region. `aemo_settlement("cashflow")` is an error,
  because those tables are not public.
- Prices, demand, dispatch, flows and constraints stopped about 13
  months ago. They now go back to January 2015, and offers, forecasts
  and the rest as far as AEMO’s archive does: see
  [`vignette("tables")`](https://charlescoverdale.github.io/aemo/articles/tables.md).
- `aemo_pasa("medium")` with no dates found nothing.
- [`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md)
  failed for years before 2025-26. It works from 2015-16, or from
  1998-99 by unit.

### Other changes you may notice

- Links to NEMweb open its folder of current files. The site’s bare
  address now redirects to a page on AEMO’s website.

- **Periods.** `start` and `end` now give the intervals that end after
  `start`, up to and including `end`. Before, the interval that ended at
  `start` was included, so an hour had 13 five-minute prices.

- **Columns.** Each function returns a fixed set of columns, listed in
  its help page, in the same order for every year. Numbers are numbers,
  and codes stay text.

- **Missing data.** A gap in the period gives a warning that says where.
  If a file does not hold the table asked for, that is an error. Before,
  you got the first table in the file.

- **Large requests** stop and say how big they are if they need more
  than 500 MB. Change this with `options(aemo.max_download_mb = )`.

- **Errors** have classes, such as `aemo_no_data` and
  `aemo_bad_argument`.

- `aemo_outages(element_id = )` is now `equipment_id`.

- [`aemo_snapshot()`](https://charlescoverdale.github.io/aemo/reference/aemo_snapshot.md)
  gives a fingerprint that is the same on every computer and version
  of R. Fingerprints from 0.4.3 will not match.

### New

- [`aemo_read_nemweb()`](https://charlescoverdale.github.io/aemo/reference/aemo_read_nemweb.md)
  reads any table from a file in AEMO’s report format.
- [`aemo_predispatch()`](https://charlescoverdale.github.io/aemo/reference/aemo_predispatch.md)
  and
  [`aemo_pasa()`](https://charlescoverdale.github.io/aemo/reference/aemo_pasa.md)
  give the newest run if you leave out the dates.
- [`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md)
  and
  [`aemo_participants()`](https://charlescoverdale.github.io/aemo/reference/aemo_participants.md)
  take a date,
  [`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md)
  and
  [`aemo_dlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_dlf.md)
  take `duid`.
- A damaged or cut-short download is noticed and not kept.
- Tables keep their source when you take rows or columns.
- The README and both guides are built from real results.

### Bug fixes

- [`aemo_clear_cache()`](https://charlescoverdale.github.io/aemo/reference/aemo_clear_cache.md)
  deletes only files that aemo downloaded. If you had pointed
  `options(aemo.cache_dir = )` at a folder that held your own work, it
  deleted everything in it, including subfolders. The default cache
  folder was never affected.
  [`aemo_cache_info()`](https://charlescoverdale.github.io/aemo/reference/aemo_cache_info.md)
  counts the same files.
- The package no longer lists NEMOSIS and NEMSEER in `citation("aemo")`.
  It does not use them.

### Requirements

- `httr2` 1.2.2 or later.

## aemo 0.4.3

CRAN release: 2026-11-01

Bug-fix release. Most queries for data more than about two days old
failed, the download cache never worked,
[`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md)
failed for every date and
[`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md)
outside July. Live tests that would have shown this were being skipped.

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

- [`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md)
  failed for every date with “arguments imply differing number of rows:
  0, 1”. Its default `resolution = "day"` (and `"joined"`) read
  `Next_Day_Offer_Energy`, which AEMO has emptied in favour of
  `Next_Day_Offer_Energy_SPARSE`, and listing an empty NEMweb folder
  crashed
  [`aemo_nemweb_ls()`](https://charlescoverdale.github.io/aemo/reference/aemo_nemweb_ls.md).
  Day bids are now read from `Bidmove_Complete`, which carries both
  `BIDDAYOFFER_D` and `BIDPEROFFER_D`, and an empty folder lists as an
  empty data frame.

- `resolution = "period"` returned `BIDDAYOFFER_D`, the daily table,
  because it took the first table in each `Bidmove_Complete` file. It
  now names `BIDPEROFFER_D`, and `"day"` names `BIDDAYOFFER_D`.

- Monthly archive rollups named by a single date
  (`PUBLIC_BIDMOVE_COMPLETE_20251002.zip`, which holds 2 October to 1
  November) were treated as covering that one day, so a request for any
  other day in the month missed them. A single-date rollup now runs to
  the next rollup; daily rollups are unaffected.

### Marginal loss factors

[`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md)
read the newest monthly MMSDM `TRANSMISSIONLOSSFACTOR` file. Only the
June file holds the full determination for the year ahead; the other
months carry a few revisions, so outside July the function found too few
rows and reported MMSDM as unreachable. Each requested year is now built
from its June file and the revisions after it, keeping the latest
version of each factor. `year = NULL` returns the current financial year
(previously documented as all years).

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

[`aemo_fcas_enablement()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas_enablement.md)
validated its `service` argument only after fetching dispatch data, so
an unknown service name surfaced the underlying fetch error (for example
“NEMweb returned HTTP 403”) rather than the intended “No matching FCAS
service columns” message. On check machines that could not reach NEMweb
this broke the bad-service-name test in `test-dispatch.R`, producing an
intermittent R CMD check ERROR on the flavours where the archive
happened to be unreachable.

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
- [`aemo_price_caps()`](https://charlescoverdale.github.io/aemo/reference/aemo_price_caps.md):
  static reference table of Market Price Cap, Floor, CPT, and APC by
  financial year. Per-row source citations to the specific AEMC
  determination.

#### Dispatch and flow

- [`aemo_dispatch_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_dispatch_units.md):
  per-DUID generator output at 5-min. `measure = "scada_mw"` (default)
  returns SCADA actual; `"target_mw"` returns DISPATCHLOAD TOTALCLEARED;
  `"both"` returns INITIALMW + TOTALCLEARED + SCADAVALUE paired,
  enabling ramp-trajectory research.
- [`aemo_interconnector()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnector.md):
  NEM interconnector flows.
- [`aemo_rooftop_pv()`](https://charlescoverdale.github.io/aemo/reference/aemo_rooftop_pv.md):
  estimated rooftop PV actual or forecast.
- [`aemo_fcas()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas.md),
  [`aemo_fcas_enablement()`](https://charlescoverdale.github.io/aemo/reference/aemo_fcas_enablement.md):
  FCAS prices and enablement across the ten services live since 9 Oct
  2023.
- [`aemo_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_constraints.md):
  binding transmission and system constraints with shadow prices.
- [`aemo_gencon()`](https://charlescoverdale.github.io/aemo/reference/aemo_gencon.md):
  GENCONDATA constraint equations.
- [`aemo_spd_constraints()`](https://charlescoverdale.github.io/aemo/reference/aemo_spd_constraints.md):
  SPD constraint coefficient tables (SPDREGIONCONSTRAINT,
  SPDINTERCONNECTORCONSTRAINT, SPDCONNECTIONPOINTCONSTRAINT). Required
  for nempy-style dispatch replication (Gorman et al. 2022 JOSS 7(70)
  3596).
- [`aemo_outages()`](https://charlescoverdale.github.io/aemo/reference/aemo_outages.md):
  NETWORK_OUTAGEDETAIL.
- [`aemo_market_notices()`](https://charlescoverdale.github.io/aemo/reference/aemo_market_notices.md):
  MARKETNOTICEDATA feed (LOR, RERT, interventions, suspensions). Pairs
  with the above for market- event forensics (Rangarajan et al. 2025,
  Energy Economics 141).

#### Bids and forecasts

- [`aemo_bids()`](https://charlescoverdale.github.io/aemo/reference/aemo_bids.md):
  generator bid stack. `resolution = "day"` (BIDDAYOFFER_D), `"period"`
  (BIDPEROFFER_D), or `"joined"` (the two inner-joined on (duid,
  settlementdate, bidtype) so price bands and volumes are accessible
  together).
- [`aemo_predispatch()`](https://charlescoverdale.github.io/aemo/reference/aemo_predispatch.md):
  P5MIN or PREDISPATCH forecasts. Pass `run_datetime` to pin a specific
  forecast vintage (required for forecast-error research; mirrors
  NEMSEER’s workflow, Prakash 2023 JOSS 8(92) 5883).
- [`aemo_pasa()`](https://charlescoverdale.github.io/aemo/reference/aemo_pasa.md):
  short-term or medium-term projected assessment of system adequacy.
  Default windows are horizon-aware.

#### Gas

- [`aemo_gas()`](https://charlescoverdale.github.io/aemo/reference/aemo_gas.md):
  STTM and DWGM.

#### Reference and settlement

- [`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md):
  DUID registry. `as_of` argument performs an effective-date join on
  DUDETAILSUMMARY so historical queries see the registry as it was at
  any point in time (e.g. Liddell’s DUIDs pre-2023 retirement).
- [`aemo_participants()`](https://charlescoverdale.github.io/aemo/reference/aemo_participants.md):
  PARTICIPANT + DUDETAILSUMMARY.
- [`aemo_regions()`](https://charlescoverdale.github.io/aemo/reference/aemo_regions.md),
  [`aemo_interconnectors()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnectors.md):
  static metadata.
- [`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md),
  [`aemo_dlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_dlf.md):
  marginal and distribution loss factors from MMSDM.
- [`aemo_settlement()`](https://charlescoverdale.github.io/aemo/reference/aemo_settlement.md):
  SETCFM (energy cashflow), SETFCASREGIONRECOVERY (FCAS recovery), and
  SETRESIDUECONTRACTPAYMENT (settlement residues) for gentailer
  reconciliation workflows.

#### Reproducibility

- [`aemo_snapshot()`](https://charlescoverdale.github.io/aemo/reference/aemo_snapshot.md):
  returns a provenance record (source URL, SHA-256 of the table body,
  row count, retrieved-at timestamp) suitable for Zenodo deposit or
  paper appendix.

#### Low-level access and configuration

- [`aemo_nemweb_ls()`](https://charlescoverdale.github.io/aemo/reference/aemo_nemweb_ls.md),
  [`aemo_nemweb_download()`](https://charlescoverdale.github.io/aemo/reference/aemo_nemweb_download.md):
  escape hatches for arbitrary NEMweb paths.
- [`aemo_cache_info()`](https://charlescoverdale.github.io/aemo/reference/aemo_cache_info.md),
  [`aemo_clear_cache()`](https://charlescoverdale.github.io/aemo/reference/aemo_clear_cache.md),
  [`aemo_throttle()`](https://charlescoverdale.github.io/aemo/reference/aemo_throttle.md).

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
