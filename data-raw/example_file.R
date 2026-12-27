# The example file for ?aemo_read_nemweb: one five-minute dispatch report, as
# AEMO published it. Run from the package root. NEMweb keeps daily rollups for
# about 13 months, so the date must move forward if this is run again.
devtools::load_all(".", quiet = TRUE)
day <- aemo_nemweb_download(paste0(
  "https://nemweb.com.au/Reports/ARCHIVE/DispatchIS_Reports/",
  "PUBLIC_DISPATCHIS_20261115.zip"))
inside <- utils::unzip(day, list = TRUE)$Name
one <- grep("DISPATCHIS_202611151430_", inside, value = TRUE)
dir.create("inst/extdata", showWarnings = FALSE, recursive = TRUE)
utils::unzip(day, files = one, exdir = tempdir(), junkpaths = TRUE)
file.copy(file.path(tempdir(), basename(one)),
          "inst/extdata/PUBLIC_DISPATCHIS_202611151430.zip", overwrite = TRUE)
