# Builds inst/extdata/price_caps.csv from AEMO's own register.
#
# MARKET_PRICE_THRESHOLDS has the market price cap, floor and cumulative price
# threshold. REGIONAPCINTERVALS has the administered cap and floor. Until 2012
# it has a record only for days when AEMO applied them, the first at AUD 300
# being 29 January 2009, so the start of that value is from the AEMC's schedule:
# trading intervals ending from 4:30 am on 25 May 2008.
# https://www.aemc.gov.au/markets-reviews-advice/determination-of-schedule-for-the-administered-pri
# Run from the package root each July, once the values for the new financial
# year are in the archive.

devtools::load_all(".", quiet = TRUE)

caps <- as.data.frame(aemo_register("MARKET_PRICE_THRESHOLDS"))
caps$from <- as.Date(caps$effectivedate, tz = AEMO_TIMEZONE)
caps <- caps[order(caps$from, caps$versionno), ]
caps <- caps[!duplicated(caps$from, fromLast = TRUE), ]

newest <- aemo_mmsdm_latest("REGIONAPCINTERVALS")
adm <- as.data.frame(aemo_mmsdm_table(
  "REGIONAPCINTERVALS", c("AP", "REGIONAPCINTERVALS"), newest$files))
adm$from <- as.Date(adm$effectivedate, tz = AEMO_TIMEZONE)
adm <- adm[adm$from >= as.Date("2008-05-25"), ]
adm <- unique(adm[c("from", "regionid", "versionno", "apcvalue", "apfvalue")])
print(adm)
stopifnot(!anyDuplicated(adm[c("from", "regionid", "versionno")]))
adm <- unique(adm[c("from", "apcvalue", "apfvalue")])
stopifnot(!anyDuplicated(adm$from))  # the same in every region
adm <- rbind(data.frame(from = as.Date("2008-05-25"), apcvalue = 300, apfvalue = NA),
             adm[order(adm$from), ])
# The floor column was added later. Before that the floor was the negative of
# the cap (see the guide cited in ?aemo_price_caps).
adm$apfvalue <- ifelse(is.na(adm$apfvalue), -adm$apcvalue, adm$apfvalue)
same <- c(FALSE, diff(adm$apcvalue) == 0 & diff(adm$apfvalue) == 0)
adm <- adm[!same, ]

in_force <- function(tab, day) tab[max(which(tab$from <= day)), ]
last <- max(caps$from)
last_year <- as.integer(format(last, "%Y")) + (format(last, "%m") < "07") * -1L
rows <- do.call(rbind, lapply(2008:last_year, function(y) {
  from <- as.Date(paste0(y, "-07-01"))
  to <- as.Date(paste0(y + 1L, "-06-30"))
  change <- c(caps$from, adm$from)
  starts <- sort(unique(c(from, change[change > from & change <= to])))
  do.call(rbind, lapply(seq_along(starts), function(i) {
    m <- in_force(caps, starts[i])
    a <- in_force(adm, starts[i])
    data.frame(
      year = sprintf("%d-%02d", y, (y + 1L) %% 100L),
      effective_from = starts[i],
      effective_to = if (i < length(starts)) starts[i + 1L] - 1 else to,
      market_price_cap_aud_per_mwh = m$voll,
      market_price_floor_aud_per_mwh = m$marketpricefloor,
      cumulative_price_threshold_aud = m$administered_price_threshold,
      administered_price_cap_aud_per_mwh = a$apcvalue,
      administered_price_floor_aud_per_mwh = a$apfvalue)
  }))
}))
print(rows)
dir.create("inst/extdata", showWarnings = FALSE, recursive = TRUE)
utils::write.csv(rows, "inst/extdata/price_caps.csv", row.names = FALSE, quote = FALSE)
