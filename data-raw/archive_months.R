# Which months of AEMO's archive hold each table, and how big the files are.
# Writes vignettes/archive_months.csv, used by vignettes/tables.Rmd.orig. One
# or two folder pages a month: about ten minutes. Run from the package root.
devtools::load_all(".", quiet = TRUE)

reports <- c("price", "regionsum", "interconnector", "constraint", "trading_price",
             "scada", "unit_solution", "bid_day", "bid_period", "rooftop_actual",
             "rooftop_forecast", "operational_demand", "predispatch_price",
             "predispatch_region", "p5min", "pasa_short", "pasa_medium")
found <- lapply(reports, function(r) tryCatch(aemo_report(r), error = function(e) NULL))
stopifnot(!vapply(found, is.null, logical(1)))
tables <- unique(rbind(
  data.frame(table = vapply(found, `[[`, "", "mmsdm"),
             dir = vapply(found, function(r) r$mmsdm_dir %||% "DATA", "")),
  data.frame(table = c(
    "GENCONDATA", "SPDREGIONCONSTRAINT", "SPDINTERCONNECTORCONSTRAINT",
    "SPDCONNECTIONPOINTCONSTRAINT", "MARKETNOTICEDATA", "NETWORK_OUTAGEDETAIL",
    "DUDETAILSUMMARY", "TRANSMISSIONLOSSFACTOR", vapply(AEMO_SETTLEMENT, `[[`, "", "file")),
    dir = "DATA")))

months <- seq(AEMO_MMSDM_FIRST, aemo_month_start(aemo_month_start(aemo_today()) - 1),
              by = "month")
out <- list()
for (m in seq_along(months)) {
  for (i in seq_len(nrow(tables))) {
    f <- aemo_mmsdm_files(tables$table[i], months[m], tables$dir[i])
    if (nrow(f) > 0L) {
      out[[length(out) + 1L]] <- data.frame(
        month = format(months[m], "%Y-%m"), table = tables$table[i],
        files = nrow(f), mb = round(sum(f$size) / 1e6, 3))
    }
  }
}
out <- do.call(rbind, out)
write.csv(out[order(out$table, out$month), ], "vignettes/archive_months.csv",
          row.names = FALSE, quote = FALSE)
