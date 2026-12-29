# Checking what the user passes in. Every problem stops with a message that
# names the argument and says what is allowed (class "aemo_bad_argument").

AEMO_REGIONS <- c("NSW1", "QLD1", "SA1", "TAS1", "VIC1")

aemo_bad <- function(message, env = parent.frame()) {
  cli::cli_abort(message, class = "aemo_bad_argument", call = NULL, .envir = env)
}

# Region codes. NULL means all five, and "NSW" is read as "NSW1".
aemo_check_region <- function(region) {
  if (is.null(region)) return(AEMO_REGIONS)
  region <- aemo_check_codes(region, "region")
  short <- region %in% sub("1$", "", AEMO_REGIONS)
  region[short] <- paste0(region[short], "1")
  bad <- setdiff(region, AEMO_REGIONS)
  if (length(bad) > 0L) {
    aemo_bad(c(
      "{.arg region} has {cli::qty(bad)}{?a code/codes} that {?is/are} not a NEM region: {.val {bad}}.",
      "i" = "The regions are {.val {AEMO_REGIONS}}.",
      "i" = "Western Australia and the Northern Territory are not in the NEM."
    ))
  }
  unique(region)
}

# Codes of units or interconnectors. NULL means all of them.
aemo_check_codes <- function(x, arg) {
  if (is.null(x)) return(NULL)
  if (is.factor(x)) x <- as.character(x)
  if (!is.character(x) || length(x) == 0L || anyNA(x) || !all(nzchar(trimws(x)))) {
    aemo_bad(c(
      "{.arg {arg}} must be one or more codes, as text with no missing values.",
      "i" = "Use {.code NULL} for all of them."
    ))
  }
  unique(toupper(trimws(x)))
}

# One of a few words. The default in the function is the whole set.
aemo_check_choice <- function(x, choices, arg) {
  if (identical(x, choices)) return(choices[1L])
  if (!is.character(x) || length(x) != 1L || !x %in% choices) {
    aemo_bad("{.arg {arg}} must be one of {.or {.val {choices}}}.")
  }
  x
}

aemo_check_flag <- function(x, arg) {
  if (!is.logical(x) || length(x) != 1L || is.na(x)) {
    aemo_bad("{.arg {arg}} must be {.code TRUE} or {.code FALSE}.")
  }
  x
}

aemo_check_period <- function(start, end) {
  if (missing(start) || missing(end)) {
    aemo_bad(c(
      "Give both {.arg start} and {.arg end}.",
      "i" = "One whole day is {.code start = \"2026-11-15\", end = \"2026-11-16\"}."
    ))
  }
  start <- aemo_check_time(start, "start")
  end <- aemo_check_time(end, "end")
  if (end <= start) {
    aemo_bad(c(
      "{.arg start} must be before {.arg end}.",
      "i" = "A date means midnight at its start, so one whole day is {.code start = \"2026-11-15\", end = \"2026-11-16\"}."
    ))
  }
  list(start = start, end = end)
}

# A time in market time. A date means midnight at its start. Text with no time
# zone is market time. A date-time object is a moment, so it is converted.
aemo_check_time <- function(x, arg) {
  fail <- function() {
    aemo_bad(c(
      "{.arg {arg}} must be one date or date-time.",
      "i" = "Use {.val 2026-11-15} or {.val 2026-11-15 14:30}, in market time (UTC+10)."
    ))
  }
  if (length(x) != 1L || is.list(x) && !inherits(x, "POSIXlt")) fail()
  if (inherits(x, "POSIXt")) {
    out <- as.POSIXct(x)
  } else if (inherits(x, "Date")) {
    if (!is.finite(x)) fail()
    out <- aemo_midnight(x)
  } else if (is.character(x) && !is.na(x)) {
    x <- gsub("/", "-", sub("T", " ", trimws(x), fixed = TRUE), fixed = TRUE)
    zone <- if (grepl("Z$", x)) "UTC" else AEMO_TIMEZONE
    x <- sub("Z$", "", x)
    if (!grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$", x)) fail()
    x <- paste0(x, substring("0000-00-00 00:00:00", nchar(x) + 1L))
    out <- as.POSIXct(x, format = "%Y-%m-%d %H:%M:%S", tz = zone)
  } else {
    fail()
  }
  if (!is.finite(out)) fail()
  attr(out, "tzone") <- AEMO_TIMEZONE
  out
}

# A setting made with options(): one number above zero.
aemo_number_option <- function(name, default) {
  x <- getOption(name, default)
  if (!is.numeric(x) || length(x) != 1L || !is.finite(x) || x <= 0) {
    aemo_bad("The option {.code {name}} must be one number above zero.")
  }
  x
}
