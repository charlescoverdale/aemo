# Build README.md and the guide, which use real figures from NEMweb.
#
# CRAN's machines should not download from AEMO, so these pages are made here and
# the output is committed. Install the package, then run from its folder:
#   Rscript vignettes/precompute.R
# Set AEMO_CACHE_DIR to use files saved elsewhere.

if (!file.exists("DESCRIPTION")) stop("Run from the package root.")

rmarkdown::render("README.Rmd", quiet = TRUE)
unlink("README.html")

library(aemo)
if (nzchar(Sys.getenv("AEMO_CACHE_DIR"))) options(aemo.cache_dir = Sys.getenv("AEMO_CACHE_DIR"))
# A page must not be built from code that fails.
knitr::opts_chunk$set(error = FALSE)
knitr::knit("vignettes/timestamps.Rmd.orig", output = "vignettes/timestamps.Rmd", quiet = TRUE)
