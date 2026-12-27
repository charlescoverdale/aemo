# Settlement by region

What AEMO's settlement of the market came to, by region: energy and
money, surpluses on interconnectors, and the cost of ancillary services.
Amounts for a single company are confidential and are not on NEMweb.

## Usage

``` r
aemo_settlement(
  table = c("energy", "residues", "fcas_recovery", "ancillary"),
  start,
  end,
  revised = FALSE
)
```

## Source

AEMO, `SET_ENERGY_REGION_SUMMARY`, `SETIRSURPLUS`,
`SETFCASREGIONRECOVERY` and `SET_ANCILLARY_SUMMARY` tables, from
<https://nemweb.com.au>.

## Arguments

- table:

  Which table:

  `"energy"`

  :   Energy bought and sold, in MWh and dollars.

  `"residues"`

  :   Settlement residue on each interconnector: the value of the energy
      arriving less that of the energy leaving.

  `"fcas_recovery"`

  :   Cost of frequency control services recovered in each region.

  `"ancillary"`

  :   Payments for other ancillary services, such as system restart and
      reactive power.

- start, end:

  Period. Gives the intervals that end after `start`, up to and
  including `end`. A date means midnight at its start, so one day is
  `start = "2026-10-15", end = "2026-10-16"`. Times are market time
  (UTC+10, no daylight saving). AEMO's monthly files appear about a week
  after the month ends.

- revised:

  Whether to look for the revisions made 20 and 30 weeks later. It takes
  more downloads.

## Value

An `aemo_tbl` data frame. All have `interval_datetime` (end of the
five-minute interval, or half hour before 1 October 2021), `regionid`,
`run` (settlement run number) and `lastchanged` (when it was run).

`"energy"` adds, as AEMO signs them, consumption as negative and
generation as positive: `ce_mwh` (energy consumed), `ufea_mwh`
(unaccounted-for energy), `ace_mwh` and `ace_amount` (adjusted consumed
energy, and dollars), `asoe_mwh` and `asoe_amount` (adjusted sent-out
energy, and dollars), and `total_mwh` and `total_amount`.

`"residues"` adds `interconnectorid`, `flow_mwh` (energy into the region
at its reference node, negative for energy out), `losses_mwh` and
`surplusvalue` (dollars). Each interval has a row for each end, and the
surplus is the sum of the two. AEMO calls the second and third `MWFLOW`
and `LOSSFACTOR`, though they are energy.

`"fcas_recovery"` adds `bidtype` (the service) and the amounts
recovered: `regionrecovery` until 2 June 2024, and after it
`regionrecoveryamount`, split into `regionrecoveryamount_ace` and
`regionrecoveryamount_asoe`, with the energy it was spread over.

`"ancillary"` adds `service`, `paymenttype` and `paymentamount`
(dollars).

## Runs

AEMO settles each day several times as meter data improve: the next day,
then for the preliminary and final statements about one and three weeks
later, then in revisions about 20 and 30 weeks later. You get one row
for each interval, from the last run made up to five weeks after `end`.
That is normally the final statement. `revised = TRUE` also reads the
files that hold the revisions, which come months later. For `"energy"`
the files stop at about a week after the month, so late days have an
earlier run and `revised` makes no difference from August 2026.

## What AEMO's files cover

Files are monthly, by the date of the run. Those for May to November
2021 and for January to November of 2022 and 2023 are nearly empty, and
the December file has the whole year. For `"fcas_recovery"` those
December files are 330 to 870 MB each, so they need a higher
`aemo.max_download_mb`. The first runs for January to July 2024 were
never archived: the figures for those months are from the revisions.
`"energy"` starts on 2 June 2024.

## See also

Other reference:
[`aemo_dlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_dlf.md),
[`aemo_interconnectors()`](https://charlescoverdale.github.io/aemo/reference/aemo_interconnectors.md),
[`aemo_mlf()`](https://charlescoverdale.github.io/aemo/reference/aemo_mlf.md),
[`aemo_participants()`](https://charlescoverdale.github.io/aemo/reference/aemo_participants.md),
[`aemo_price_caps()`](https://charlescoverdale.github.io/aemo/reference/aemo_price_caps.md),
[`aemo_regions()`](https://charlescoverdale.github.io/aemo/reference/aemo_regions.md),
[`aemo_snapshot()`](https://charlescoverdale.github.io/aemo/reference/aemo_snapshot.md),
[`aemo_units()`](https://charlescoverdale.github.io/aemo/reference/aemo_units.md)

## Examples

``` r
# \donttest{
op <- options(aemo.cache_dir = tempdir())
try({
  # Surplus on each interconnector over a day
  s <- aemo_settlement("residues", "2026-10-15", "2026-10-16")
  tapply(s$surplusvalue, s$interconnectorid, sum)
})
#> Downloading 2 files from NEMweb (21.2 MB).
#> Downloading
#> <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_10/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23SETIRSURPLUS%23FILE01%23202610010000.zip>
#> Downloading
#> <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/2026/MMSDM_2026_11/MMSDM_Historical_Data_SQLLoader/DATA/PUBLIC_ARCHIVE%23SETIRSURPLUS%23FILE01%23202611010000.zip>
#>   N-Q-MNSP1   NSW1-QLD1    NSW1-SA1   T-V-MNSP1   V-S-MNSP1        V-SA 
#>   4128.8524  90647.2900    581.5782  56227.4639   3353.3274  18455.4545 
#>   VIC1-NSW1 
#> -65704.8444 
options(op)
# }
```
