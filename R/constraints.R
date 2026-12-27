# Dispatch constraints and their definitions

#' Constraints that bound in dispatch
#'
#' AEMO's dispatch run is held within limits on the network and on units,
#' each written as a constraint. This returns the constraints that limited
#' dispatch in each five minutes, with their shadow prices. It is the place
#' to look when asking why a price was high, or why a wind farm was turned
#' down.
#'
#' @section Reading the shadow price:
#' `marginalvalue` is what one more MW on the right-hand side would have
#' saved, in AUD per MWh. Its sign follows from the way the constraint is
#' written: it is **negative or zero for `<=` constraints**, which most
#' network limits are, positive or zero for `>=` constraints, such as
#' ancillary service requirements, and either for `=` ones. Rank by `abs(marginalvalue)`. Values
#' in the millions are penalty prices that the dispatch engine uses to keep
#' to its most important limits; nobody pays them.
#'
#' @section Download size:
#' The files hold every constraint, so this is one of the larger tables:
#' about 6 MB for each day, or 180 MB for a month.
#'
#' @inheritParams aemo_price
#' @param constraint_id Optional. One or more constraint identifiers, exactly
#'   as AEMO writes them. The default is all of them.
#' @param min_marginal_value Smallest shadow price to keep, ignoring its
#'   sign. The default, 0.01, keeps constraints that bound. `0` keeps every
#'   constraint AEMO reported, about 1,000 in each interval.
#'
#' @return An `aemo_tbl` data frame sorted by time and constraint.
#'   \describe{
#'     \item{settlementdate}{End of the interval, in market time.}
#'     \item{constraintid}{Constraint identifier.}
#'     \item{marginalvalue}{Shadow price, AUD per MWh. See above.}
#'     \item{rhs, lhs}{Right-hand side (the limit) and left-hand side.}
#'     \item{violationdegree}{How far the limit was broken, MW.}
#'     \item{genconid_effectivedate, genconid_versionno}{Which version of the
#'       definition was used. [aemo_gencon()] looks it up.}
#'     \item{intervention}{0 for the pricing run, 1 for the physical run.}
#'   }
#'
#' @source AEMO, `DISPATCHCONSTRAINT` table, from <https://nemweb.com.au>.
#'
#' @seealso [aemo_gencon()] for what each constraint means, and
#'   [aemo_spd_constraints()] for the terms in it.
#' @family dispatch
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   now <- Sys.time()
#'   b <- aemo_constraints(now - 1800, now)
#'   b <- b[order(-abs(b$marginalvalue)), ]
#'   head(b[, c("settlementdate", "constraintid", "marginalvalue", "rhs")])
#' })
#' options(op)
#' }
aemo_constraints <- function(start, end, constraint_id = NULL,
                             intervention = FALSE,
                             min_marginal_value = 0.01) {
  constraint_id <- aemo_validate_ids(constraint_id, "constraint_id",
                                     upper = FALSE)
  aemo_validate_flag(intervention, "intervention")
  if (is.null(min_marginal_value)) min_marginal_value <- 0
  if (!is.numeric(min_marginal_value) || length(min_marginal_value) != 1L ||
      is.na(min_marginal_value) || min_marginal_value < 0) {
    cli::cli_abort("{.arg min_marginal_value} must be one number, zero or more.",
                   class = "aemo_bad_argument")
  }
  when <- aemo_validate_period(start, end)
  df <- aemo_fetch("constraint", when$start, when$end, contains = constraint_id,
                   check_gaps = is.null(constraint_id))
  if (!is.null(constraint_id)) {
    aemo_check_known(constraint_id, df$constraintid, "constraint")
    df <- aemo_keep(df, "constraintid", constraint_id)
  }
  if (min_marginal_value > 0) {
    big <- !is.na(df$marginalvalue) & abs(df$marginalvalue) >= min_marginal_value
    files <- attr(df, "aemo_files")
    df <- df[big, , drop = FALSE]
    attr(df, "aemo_files") <- files
  }
  df <- aemo_keep_run(df, intervention)
  df <- aemo_dedupe(df, c("settlementdate", "constraintid", "intervention"))
  df <- aemo_columns(df, c("settlementdate", "constraintid", "marginalvalue",
                           "rhs", "lhs", "violationdegree",
                           "genconid_effectivedate", "genconid_versionno",
                           "intervention"))
  df <- aemo_arrange(df, c("settlementdate", "constraintid",
                           if (intervention) "intervention"))
  new_aemo_tbl(df, title = if (min_marginal_value > 0) {
    "Binding dispatch constraints"
  } else {
    "Dispatch constraints"
  })
}

#' What a constraint means
#'
#' Looks up AEMO's definition of a constraint: what it protects, the reason
#' for it and its type.
#'
#' @section Where definitions are kept:
#' AEMO's archive has one file of definitions a month, holding only those
#' written or changed **that month**. A constraint that has not changed since
#' 2019 is in a 2019 file.
#'
#' - Given the result of [aemo_constraints()], this goes straight to the
#'   right months and returns the exact version that was in force.
#' - Given constraint names, it searches back from the newest month until each
#'   is found or `months` runs out, and returns the newest version.
#' - Given nothing, it returns everything in the newest month's file.
#'
#' Definitions last changed before January 2015 are not available as separate
#' files, and those changed in the last few weeks are not out yet. A warning
#' says which could not be found.
#'
#' @param constraint_id The result of [aemo_constraints()], or a character
#'   vector of constraint names, or `NULL`.
#' @param type Optional. Keep only `"<="`, `">="` or `"="` constraints
#'   (`"LE"`, `"GE"` and `"EQ"` also work).
#' @param months How many months to search back when names are given.
#'
#' @return An `aemo_tbl` data frame. The main columns are `genconid` (the
#'   name), `effectivedate` and `versionno`, `constrainttype`,
#'   `description`, `impact`, `limittype`, `reason`, `source`,
#'   `constraintvalue` (the default right-hand side) and
#'   `genericconstraintweight` (how costly it is to break). AEMO's other
#'   columns follow.
#'
#' @source AEMO, `GENCONDATA` table, from the monthly archive at
#'   <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/>.
#'
#' @family dispatch
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   now <- Sys.time()
#'   b <- aemo_constraints(now - 600, now)
#'   top <- b[which.max(abs(b$marginalvalue)), ]
#'   aemo_gencon(top)[, c("genconid", "description", "reason")]
#' })
#' options(op)
#' }
aemo_gencon <- function(constraint_id = NULL, type = NULL, months = 24) {
  if (!is.null(type)) {
    type <- toupper(aemo_validate_ids(type, "type"))
    type[type == "LE"] <- "<="
    type[type == "GE"] <- ">="
    type[type == "EQ"] <- "="
    bad <- setdiff(type, c("<=", ">=", "="))
    if (length(bad) > 0L) {
      cli::cli_abort("{.arg type} must be {.val <=}, {.val >=} or {.val =}, not {.val {bad}}.",
                     class = "aemo_bad_argument")
    }
  }
  df <- aemo_definitions("GENCONDATA", c("GENCONDATA", "NULL"), "genconid",
                         constraint_id, months)
  if (!is.null(type)) df <- aemo_keep(df, "constrainttype", type)
  first <- c("genconid", "effectivedate", "versionno", "constrainttype",
             "description", "impact", "limittype", "reason", "source",
             "constraintvalue", "genericconstraintweight")
  df <- aemo_columns(df, c(first, setdiff(names(df), first)))
  new_aemo_tbl(df, title = "Constraint definitions")
}

#' Terms in a constraint
#'
#' The left-hand side of a constraint is a sum of terms, each a factor times
#' the output of a unit, the flow on an interconnector or a region's
#' ancillary services. This returns the factors.
#'
#' It finds the right files in the same way as [aemo_gencon()]; see there.
#'
#' @param table Which terms: `"region"` (ancillary services in a region),
#'   `"interconnector"` (flows) or `"connection_point"` (units).
#' @inheritParams aemo_gencon
#'
#' @return An `aemo_tbl` data frame with `genconid`, `effectivedate`,
#'   `versionno`, one of `regionid`, `interconnectorid` or
#'   `connectionpointid`, `factor`, and `bidtype` for regions and connection
#'   points. A constraint without terms of the kind asked for gives no rows.
#'
#' @source AEMO, `SPDREGIONCONSTRAINT`, `SPDINTERCONNECTORCONSTRAINT` and
#'   `SPDCONNECTIONPOINTCONSTRAINT` tables, from the monthly archive at
#'   <https://nemweb.com.au/Data_Archive/Wholesale_Electricity/MMSDM/>.
#'
#' @family dispatch
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = tempdir())
#' try({
#'   head(aemo_spd_constraints("interconnector"))
#' })
#' options(op)
#' }
aemo_spd_constraints <- function(table = c("region", "interconnector",
                                           "connection_point"),
                                 constraint_id = NULL, months = 24) {
  table <- match.arg(table)
  spec <- switch(table,
    region = c("SPDREGIONCONSTRAINT", "SPDRC", "regionid"),
    interconnector = c("SPDINTERCONNECTORCONSTRAINT", "SPDICC", "interconnectorid"),
    connection_point = c("SPDCONNECTIONPOINTCONSTRAINT", "SPDCPC", "connectionpointid"))
  df <- aemo_definitions(spec[1L], c(spec[2L], "NULL"), "genconid",
                         constraint_id, months, quiet = TRUE)
  first <- c("genconid", "effectivedate", "versionno", spec[3L],
             if (table != "interconnector") "bidtype", "factor")
  df <- aemo_columns(df, c(first, setdiff(names(df), first)))
  new_aemo_tbl(df, title = paste("Constraint terms, by", sub("_", " ", table)))
}

#' Find rows in the monthly files of changes.
#'
#' @param ids `NULL`, names, or the result of [aemo_constraints()].
#' @param quiet Do not warn about names that are not found.
#' @noRd
aemo_definitions <- function(table, key, id_col, ids, months, quiet = FALSE) {
  if (!is.numeric(months) || length(months) != 1L || is.na(months) || months < 1) {
    cli::cli_abort("{.arg months} must be one number, 1 or more.",
                   class = "aemo_bad_argument", call = NULL)
  }
  newest <- aemo_mmsdm_latest(table)
  if (is.null(ids)) {
    return(aemo_sort_definitions(aemo_mmsdm_table(table, key, newest$files), id_col))
  }
  read_month <- function(m, want) {
    files <- aemo_mmsdm_files(table, m)
    if (nrow(files) == 0L) return(NULL)
    df <- aemo_mmsdm_table(table, key, files, contains = want)
    used <<- c(used, files$url)
    df[df[[id_col]] %in% want, , drop = FALSE]
  }
  used <- character(0)
  parts <- list()

  if (is.data.frame(ids)) {
    need <- c("constraintid", "genconid_effectivedate", "genconid_versionno")
    if (!all(need %in% names(ids))) {
      cli::cli_abort(c(
        "{.arg constraint_id} must be the result of {.fn aemo_constraints}, or names.",
        "i" = "The columns {.val {need}} are needed."
      ), class = "aemo_bad_argument", call = NULL)
    }
    want <- unique(as.data.frame(ids)[, need])
    names(want) <- c("id", "date", "version")
    want <- want[!is.na(want$id), , drop = FALSE]
    label <- function(id, date, version) paste(id, as.numeric(date), version)
    tag <- label(want$id, want$date, want$version)
    left <- rep(TRUE, nrow(want))
    # Rows are filed by the month they were written, usually the month they
    # took effect and sometimes the one before.
    for (back in 0:1) {
      month <- aemo_month_start(as.Date(want$date, tz = AEMO_TIMEZONE))
      if (back == 1L) month <- aemo_month_start(month - 1)
      month <- pmin(month, newest$month)
      for (m in sort(unique(month[left & !is.na(month)]), decreasing = TRUE)) {
        m <- as.Date(m, origin = "1970-01-01")
        here <- left & !is.na(month) & month == m
        got <- read_month(m, want$id[here])
        if (is.null(got) || nrow(got) == 0L) next
        gt <- label(got[[id_col]], got$effectivedate, got$versionno)
        hit <- gt %in% tag[here]
        parts[[length(parts) + 1L]] <- got[hit, , drop = FALSE]
        left[tag %in% gt] <- FALSE
      }
    }
    missing <- unique(want$id[left])
    fresh <- any(as.Date(want$date[left], tz = AEMO_TIMEZONE) >=
                   aemo_next_month(newest$month), na.rm = TRUE)
  } else {
    ids <- aemo_validate_ids(ids, "constraint_id", upper = FALSE)
    missing <- ids
    m <- newest$month
    for (i in seq_len(months)) {
      got <- read_month(m, missing)
      if (!is.null(got) && nrow(got) > 0L) {
        # The newest version is the one in force, and SPD tables have
        # several rows for each version.
        ver <- as.numeric(got$effectivedate) * 1000 + got$versionno
        top <- tapply(ver, got[[id_col]], max)
        parts[[length(parts) + 1L]] <- got[ver == top[got[[id_col]]], , drop = FALSE]
        missing <- setdiff(missing, got[[id_col]])
      }
      m <- aemo_month_start(m - 1)
      if (length(missing) == 0L || m < AEMO_MMSDM_FIRST) break
    }
  }
  if (length(missing) > 0L && !quiet) {
    cli::cli_warn(c(
      "No definition was found for {length(missing)} constraint{?s}: {.val {missing}}.",
      "i" = if (is.data.frame(ids) && fresh) {
        "AEMO's newest file is for {format(newest$month, '%Y-%m')}. Later changes appear about a week after their month ends."
      } else if (is.data.frame(ids)) {
        "Those last changed before January 2015 are not in AEMO's monthly files."
      } else {
        "Searched {months} month{?s} back from {format(newest$month, '%Y-%m')}. Raise {.arg months} to look further."
      }
    ), class = "aemo_unknown_code", call = NULL)
  }
  if (length(parts) == 0L) {
    empty <- aemo_mmsdm_table(table, key, newest$files, contains = "\r")
    parts <- list(empty)
  }
  out <- aemo_stack_typed(parts)
  attr(out, "aemo_files") <- unique(used)
  aemo_sort_definitions(out, id_col)
}

#' @noRd
aemo_sort_definitions <- function(df, id_col) {
  files <- attr(df, "aemo_files")
  df <- unique(df)
  attr(df, "aemo_files") <- files
  aemo_arrange(df, c(id_col, "effectivedate", "versionno"))
}
