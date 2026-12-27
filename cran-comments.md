# CRAN submission comments: aemo 0.5.0

## Reason for this submission

Corrects results. Several functions returned a table other than the one asked
for, ignored a filter, or failed for every date. Results and column names
change; NEWS.md lists every change.

## R CMD check results

To be filled in from the final check before submission.

Tests use small extracts of AEMO's published files and need no connection.
Tests that need one are skipped on CRAN. Network examples are in `\donttest{}`
and wrapped in `try()`.

## Downstream dependencies

None on CRAN.
