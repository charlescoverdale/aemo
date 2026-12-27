# Lists the text columns of the AEMO tables this package reads, for
# AEMO_TEXT_COLS in R/utils.R.
#
# Needs the text of AEMO's "MMS Data Model Report" (Electricity Data Model),
# saved from the web page or PDF, as the first argument:
#   Rscript data-raw/text_columns.R datamodel.txt

file <- commandArgs(trailingOnly = TRUE)[1L]
tables <- c(
  "DISPATCHPRICE", "DISPATCHREGIONSUM", "DISPATCHINTERCONNECTORRES",
  "DISPATCHCONSTRAINT", "TRADINGPRICE", "DISPATCH_UNIT_SCADA", "DISPATCHLOAD",
  "BIDDAYOFFER_D", "BIDPEROFFER_D", "ROOFTOP_PV_ACTUAL", "ROOFTOP_PV_FORECAST",
  "DEMANDOPERATIONALACTUAL", "PREDISPATCHPRICE", "PREDISPATCHREGIONSUM",
  "P5MIN_REGIONSOLUTION", "STPASA_REGIONSOLUTION", "MTPASA_REGIONRESULT",
  "DUDETAILSUMMARY", "DUDETAIL", "DUALLOC", "GENUNITS", "STATION",
  "PARTICIPANT", "PARTICIPANTCLASS", "INTERCONNECTOR",
  "INTERCONNECTORCONSTRAINT", "TRANSMISSIONLOSSFACTOR", "GENCONDATA",
  "GENERICCONSTRAINTRHS", "SPDREGIONCONSTRAINT",
  "SPDINTERCONNECTORCONSTRAINT", "SPDCONNECTIONPOINTCONSTRAINT",
  "MARKETNOTICEDATA", "NETWORK_OUTAGEDETAIL", "NETWORK_SUBSTATIONDETAIL",
  "NETWORK_OUTAGESTATUSCODE", "NETWORK_EQUIPMENTDETAIL",
  "SET_ENERGY_REGION_SUMMARY", "SETFCASREGIONRECOVERY", "SETIRSURPLUS",
  "SET_ANCILLARY_SUMMARY", "RESIDUE_PUBLIC_DATA", "MARKET_PRICE_THRESHOLDS",
  "REGIONAPCINTERVALS", "REGIONAPC", "AVERAGEPRICE30")

lines <- readLines(file, encoding = "UTF-8", warn = FALSE)
at <- grep("^Table: ", lines)
name <- trimws(sub("^Table: *(\\S+).*$", "\\1", lines[at]))
to <- c(at[-1L] - 1L, length(lines))
column <- paste0("\\b([A-Z][A-Z0-9_]+)\\s*\\|?\\s*",
                 "(VARCHAR2|VARCHAR|CHAR|Varchar2|NUMBER|Number|DATE|TIMESTAMP|",
                 "INTEGER|FLOAT)\\b")
found <- lapply(tables, function(t) {
  # The last mention is the table's own section.
  i <- which(name == t)
  if (length(i) == 0L) stop("Not in the report: ", t)
  i <- i[length(i)]
  body <- paste(trimws(lines[at[i]:to[i]]), collapse = " ")
  hit <- regmatches(body, gregexpr(column, body, perl = TRUE))[[1L]]
  if (length(hit) == 0L) stop("No columns read for ", t)
  data.frame(col = sub(column, "\\1", hit, perl = TRUE),
             type = toupper(sub(column, "\\2", hit, perl = TRUE)))
})
found <- do.call(rbind, found)
text <- sort(unique(tolower(found$col[grepl("CHAR", found$type)])))
text <- setdiff(text, "periodid")  # a number in the settlement tables
cat(strwrap(paste0("\"", text, "\"", collapse = ", "), 76), sep = "\n")
