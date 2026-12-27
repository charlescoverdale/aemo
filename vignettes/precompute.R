# Build README.md and the guides, which use real figures from NEMweb.
#
# CRAN's machines should not download from AEMO, so these pages are knitted
# here and the output is committed. Run from the package root:
#   Rscript vignettes/precompute.R
#
# README.Rmd is knitted into README.md, and each vignettes/*.Rmd.orig into the
# matching .Rmd. vignettes/tables.Rmd.orig uses vignettes/archive_months.csv,
# made by data-raw/archive_months.R: run that first to bring it up to date.
# Set AEMO_CACHE_DIR to use files saved elsewhere.

if (!file.exists("DESCRIPTION")) stop("Run from the package root.")

pkgload::load_all(quiet = TRUE)
if (nzchar(Sys.getenv("AEMO_CACHE_DIR"))) {
  options(aemo.cache_dir = normalizePath(Sys.getenv("AEMO_CACHE_DIR")))
}
# A page must not be built from code that fails
knitr::opts_chunk$set(error = FALSE)

message("Knitting README.Rmd -> README.md")
readme <- knitr::knit("README.Rmd", output = "README.md", quiet = TRUE)
text <- readLines(readme)
text <- text[-seq_len(which(text == "---")[2])]
writeLines(text[cumsum(nzchar(text)) > 0], readme)

old <- setwd("vignettes")
on.exit(setwd(old))

for (orig in list.files(pattern = "\\.Rmd\\.orig$")) {
  out <- sub("\\.orig$", "", orig)
  message("Knitting ", orig, " -> ", out)
  knitr::knit(orig, output = out, quiet = TRUE)
}

message("Done. Commit README.md, man/figures and vignettes/*.Rmd.")
