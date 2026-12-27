# Makes the small copy of NEMweb used by the tests.
#
# Runs each request below against NEMweb, notes every folder page and file it
# reads, and keeps from each file the header lines, the rows that match the
# request's pattern and the first rows of each table. It then repeats the
# requests on the cut files and stops unless the results are the same.
#
# NEMweb deletes recent files after days or months, so move the dates forward
# (here and in the tests) if you run this again. Run from the package root.
# Takes about ten minutes and downloads about 400 MB.

devtools::load_all(".", quiet = TRUE)
source("tests/testthat/helper-nemweb.R")
out <- "tests/testthat/fixtures/nemweb"
# The moment the tests take to be now. Files newer than this are ignored.
now <- as.POSIXct("2026-12-27 10:44:00", tz = AEMO_TIMEZONE)

# Each request, with a pattern for the rows to keep. A third item picks the
# rows to compare, where the cut files hold only part of the answer.
some_units <- c("BW01", "HPR1", "MURRAY", "MURR1-1", "DRXVDX01", "RT_NSW1", "BLNKTAS",
                "LOYYB1", "ER01")
unit_rows <- function(x) {
  ids <- unlist(lapply(x[intersect(names(x), c("duid", "stationid", "participantid"))],
                       as.character))
  paste0("[,\"](", paste(gsub("([.+*?()])", "\\\\\\1", unique(stats::na.omit(ids))),
                        collapse = "|"), ")[,\"]")
}
cases <- list(
  # Prices from the monthly archive
  list(quote(aemo_price(c("SA1", "NSW1"), "2026-11-15 14:00", "2026-11-15 15:00")),
       "2026/11/15 (14:|15:00).*"),
  # Prices from daily rollups, over midnight; other dispatch tables beside them
  list(quote(aemo_price(NULL, "2026-12-20 23:45", "2026-12-21 00:15")), "^D"),
  list(quote(aemo_demand(NULL, "2026-12-20 23:45", "2026-12-21 00:15")), "^D"),
  list(quote(aemo_interconnector(NULL, "2026-12-20 23:45", "2026-12-21 00:15")), "^D"),
  list(quote(aemo_constraints("2026-12-20 23:45", "2026-12-21 00:15")), "^D"),
  # Prices from single files
  list(quote(aemo_price("VIC1", now - 1500, now - 900)), "^D"),
  # AEMO's intervention began with the interval ending 07:35
  list(quote(aemo_price("SA1", "2019-03-10 07:20", "2019-03-10 07:45", intervention = TRUE)),
       "2019/03/10 07:[2-4]"),
  # Either side of five-minute settlement
  list(quote(aemo_price("NSW1", "2021-09-30 23:00", "2021-10-01 01:00", interval = "30min")),
       "2021/(09/30 23:|10/01 0[01]:)"),
  # Demand
  list(quote(aemo_demand("SA1", "2026-12-15 11:00", "2026-12-15 13:00", "operational")),
       "2026/12/15 1[123]:"),
  list(quote(aemo_demand("SA1", "2026-12-15 11:00", "2026-12-15 13:00", "operational_less_snsg")),
       "2026/12/15 1[123]:"),
  # Rooftop solar
  list(quote(aemo_rooftop_pv(NULL, "2026-12-15 11:00", "2026-12-15 12:00", estimates = "all")),
       "2026/12/15 1[12]:"),
  list(quote(aemo_rooftop_pv("SA1", "2026-12-15 11:00", "2026-12-15 11:30", type = "forecast")),
       ",SA1,"),
  # Units
  list(quote(aemo_dispatch_units(c("BW01", "HPR1"), "2026-12-20 23:45", "2026-12-21 00:15", "both")),
       "2026/12/2(0 23:[45]|1 00:[01]).*,(BW01|HPR1),"),
  list(quote(aemo_fcas_enablement(c("BW01", "LDBESS1"), "2026-12-20 23:45", "2026-12-21 00:15")),
       "2026/12/2(0 23:[45]|1 00:[01]).*,(BW01|LDBESS1),"),
  # Offers
  list(quote(aemo_bids("HPR1", "2026-12-20 23:45", "2026-12-21 00:15", "joined")),
       "HPR1,.*(BIDDAY|2026/12/2(0 23:[45]|1 00:[01])|DAILY|REBID)"),
  # Forecasts
  list(quote(aemo_predispatch("SA1")), ",SA1,"),
  list(quote(aemo_predispatch("SA1", measure = "demand")), ",SA1,"),
  list(quote(aemo_predispatch("SA1", horizon = "p5min")), ",SA1,"),
  list(quote(aemo_pasa("short", "SA1")), ",SA1,"),
  list(quote(aemo_pasa("medium", "SA1")), ",SA1,"),
  # Registers
  list(quote(aemo_units("2026-12-01")),
       function(x) unit_rows(x[x$duid %in% some_units, ]),
       function(x) x[x$duid %in% some_units, ]),
  list(quote(aemo_participants("2026-12-01")),
       function(x) unit_rows(x[x$duid %in% some_units, ]),
       function(x) x[x$duid %in% some_units, ]),
  list(quote(aemo_mlf("2025-26")), "NBAY1|SMTL1|HPR"),
  list(quote(aemo_mlf("2025-26", duid = c("BW01", "HPR1"))), ",(BW01|HPR1),"),
  list(quote(aemo_dlf("2025-26", duid = c("BW01", "HPR1"))), ",(BW01|HPR1),"),
  # Notices, the archive and single files
  list(quote(aemo_market_notices("2022-06-15 13:00", "2022-06-15 15:00")),
       "2022/06/15 1[345]:"),
  list(quote(aemo_market_notices("2026-12-26 12:00", "2026-12-26 16:00")), "."),
  # Outages
  list(quote(aemo_outages("2026-11-15", "2026-11-16", region = "SA1", withdrawn = TRUE)),
       function(x) {
         any_of <- function(v) paste0("(", paste(unique(v), collapse = "|"), ")")
         c(paste0("NETWORK,OUTAGEDETAIL,[0-9]+,", any_of(x$outageid), ","),
           paste0("NETWORK,(SUBSTATION|EQUIPMENT)DETAIL,[0-9]+,\"?", any_of(x$substationid), "\"?,"),
           "OUTAGESTATUSCODE")
       }),
  # Settlement
  list(quote(aemo_settlement("residues", "2026-10-15", "2026-10-15 00:30")),
       "2026/10/15 00:00:00\"?,[0-9]+,[1-6],"),
  list(quote(aemo_settlement("fcas_recovery", "2026-10-15", "2026-10-15 00:30")),
       "2026/10/15 00:00:00\"?,.*,[1-6],"),
  list(quote(aemo_settlement("ancillary", "2026-10-15", "2026-10-15 00:30")),
       "2026/10/15 00:00:00\"?,.*,[1-6],"),
  list(quote(aemo_settlement("energy", "2026-10-15", "2026-10-15 00:30")),
       "2026/10/15 00:00:00\"?,[0-9]+,[1-6],"),
  # Gas
  list(quote(aemo_gas("sttm", start = "2026-12-14", end = "2026-12-27")), "."),
  # Constraint definitions, filed by the month they were written
  list(quote(aemo_gencon(data.frame(
    constraintid = "F_T_NIL_MINP_R6", genconid_versionno = 1,
    genconid_effectivedate = aemo_parse_time("2026-05-01")))),
       "F_T_NIL_MINP_R6"),
  list(quote(aemo_gencon("N^^N_NIL_LTWG")), "N\\^\\^N_NIL_LTWG,"),
  list(quote(aemo_spd_constraints("region", data.frame(
    constraintid = "F_T_NIL_MINP_R6", genconid_versionno = 1,
    genconid_effectivedate = aemo_parse_time("2026-05-01")))),
       "F_T_NIL_MINP_R6"),
  # Loss factors from the monthly files of changes
  list(quote(aemo_mlf("2018-19")), "NBAY1",
       function(x) x[x$connectionpointid == "NBAY1", ]),
  # A day whose first settlement runs were never filed
  list(quote(aemo_settlement("residues", "2024-03-15", "2024-03-15 00:30")),
       "2024/03/15 00:00:00\"?,[0-9]+,[1-6],"),
  list(quote(aemo_gas("dwgm", start = "2026-12-20", end = "2026-12-27")),
       "^(2[0-7] Dec 2026|0[1-3] Dec 2025)")
)

# The period a request asks for
window_of <- function(call) {
  a <- as.list(call)
  t <- lapply(Filter(function(v) is.character(v) && length(v) == 1L &&
                       grepl("^20[0-9]{2}-[0-9]{2}-[0-9]{2}", v), a[-1L]), aemo_parse_time)
  if (length(t) >= 2L) list(c(t[[1L]], t[[2L]]))
}

# --- 1. Run the requests on NEMweb -------------------------------------------
log <- new.env()
log$seen <- list()
real <- aemo_perform
pages <- list()
patterns <- list()
windows <- list()
expected <- list()
found <- character(0) # monthly files looked for, whether or not they were read
monthly <- aemo_mmsdm_files
note_monthly <- function(...) {
  x <- monthly(...)
  found <<- unique(c(found, x$url))
  x
}
listing <- aemo_parse_listing
up_to_now <- function(...) {
  x <- listing(...)
  x[is.na(x$modified) | x$modified <= now, , drop = FALSE]
}
forget <- function() rm(list = ls(.aemo_listings, all.names = TRUE), envir = .aemo_listings)

for (i in seq_along(cases)) {
  cat(i, deparse(cases[[i]][[1L]])[1L], "\n")
  forget()
  got <- character(0)
  read <- function(url, ...) { got <<- c(got, url); aemo_download_cached0(url, ...) }
  aemo_download_cached0 <- aemo_download_cached
  expected[[i]] <- suppressMessages(testthat::with_mocked_bindings(
    withCallingHandlers(eval(cases[[i]][[1L]]),
                        warning = function(w) cat("  warning:", conditionMessage(w), "\n")),
    aemo_now = function() now,
    aemo_download_cached = read,
    aemo_parse_listing = up_to_now,
    aemo_mmsdm_files = note_monthly,
    .package = "aemo"))
  for (key in ls(.aemo_listings)) {
    path <- sub(paste0(aemo_base_url(), aemo_mmsdm_base()), "", key, fixed = TRUE)
    pages[[path]] <- .aemo_listings[[key]]$files
  }
  want <- cases[[i]][[2L]]
  if (is.function(want)) want <- want(expected[[i]])
  for (u in unique(got)) {
    patterns[[u]] <- unique(c(patterns[[u]], want))
    windows[[u]] <- unique(c(windows[[u]], window_of(cases[[i]][[1L]])))
  }
  cat("  ", nrow(expected[[i]]), "rows,", length(unique(got)), "files\n")
}

# --- 2. Cut the files --------------------------------------------------------
unlink(out, recursive = TRUE)
dir.create(out, recursive = TRUE)
writeLines(format(now, "%Y-%m-%d %H:%M:%S"), file.path(out, "now.txt"))

# Header lines, the first two rows of each table and the rows that match. The
# last line says how many lines there are, so it is written again.
cut_lines <- function(con, rx) {
  kept <- character(0)
  shown <- 0L
  repeat {
    x <- readLines(con, n = 200000L, warn = FALSE, skipNul = TRUE)
    if (length(x) == 0L) break
    is_row <- startsWith(x, "D,")
    table <- cumsum(startsWith(x, "I,"))
    first <- is_row & stats::ave(as.integer(is_row), table, FUN = cumsum) <= 2L
    end <- grepl("^C,\"?END OF REPORT", x)
    # A line that carries on a quoted field follows the row it belongs to.
    row <- cummax(ifelse(grepl("^[CIDF],", x), seq_along(x), 0L))
    keep <- !is_row | first
    keep[is_row] <- keep[is_row] | grepl(rx, x[is_row], perl = TRUE, useBytes = TRUE)
    loose <- !grepl("^[CIDF],", x)
    keep[loose] <- keep[pmax(row[loose], 1L)]
    kept <- c(kept, x[keep & !end])
  }
  c(kept, sprintf("C,\"END OF REPORT\",%d", length(kept) + 1L))
}
zip_up <- function(files, to) {
  to <- file.path(normalizePath(dirname(to)), basename(to))
  unlink(to)
  old <- setwd(dirname(files[1L]))
  on.exit(setwd(old))
  utils::zip(to, basename(files), flags = "-q9X")
}
cut_zip <- function(from, to, rx, windows) {
  tmp <- tempfile("cut_")
  dir.create(tmp)
  on.exit(unlink(tmp, recursive = TRUE))
  inside <- utils::unzip(from, list = TRUE)$Name
  nested <- grepl("\\.zip$", inside, ignore.case = TRUE)
  if (any(nested)) {
    # Only the inner files near the times asked for, and one more.
    ts <- aemo_file_timestamp(inside)
    near <- Reduce(`|`, lapply(windows, function(w) {
      !is.na(ts) & ts > w[1L] - 1800 & ts <= w[2L] + 1800
    }))
    inside <- unique(c(inside[near], inside[1L]))
  }
  done <- character(0)
  for (m in inside) {
    utils::unzip(from, files = m, exdir = tmp, junkpaths = TRUE)
    f <- file.path(tmp, basename(m))
    if (grepl("\\.zip$", m, ignore.case = TRUE)) {
      g <- file.path(tmp, paste0("cut_", basename(m)))
      cut_zip(f, g, rx, windows)
      file.rename(g, f)
    } else if (!grepl("^int", basename(m))) {
      con <- file(f, "r", encoding = "latin1")
      x <- cut_lines(con, rx)
      close(con)
      writeLines(x, f)
    }
    done <- c(done, f)
  }
  if (any(grepl("^int", basename(done)))) {
    done <- done[grepl("^int65[17]_", basename(done))]
  }
  zip_up(done, to)
}
index <- list()
urls <- names(patterns)
for (i in seq_along(urls)) {
  u <- urls[i]
  src <- aemo_download_cached(u, quiet = TRUE)
  ext <- tolower(sub("^.*\\.", ".", basename(u)))
  if (!grepl("^\\.[a-z0-9]+$", ext)) ext <- ".txt"
  f <- sprintf("f%03d%s", i, ext)
  rx <- paste(patterns[[u]], collapse = "|")
  if (ext == ".zip") {
    cut_zip(src, file.path(out, f), rx, windows[[u]])
  } else if (ext == ".csv") {
    x <- readLines(src, warn = FALSE)
    writeLines(x[c(TRUE, grepl(rx, x[-1L], perl = TRUE))], file.path(out, f))
  } else {
    file.copy(src, file.path(out, f))
  }
  index[[i]] <- data.frame(url = u, file = f)
}
index <- do.call(rbind, index)

# Folder pages: the files read, and three on either side of each.
listed <- do.call(rbind, lapply(names(pages), function(p) {
  d <- pages[[p]]
  d <- d[!d$is_dir, , drop = FALSE]
  if (nrow(d) == 0L) return(NULL)
  hit <- which(tolower(d$url) %in% tolower(c(index$url, found)))
  near <- unique(unlist(lapply(hit, function(h) (h - 3L):(h + 3L))))
  near <- sort(near[near >= 1L & near <= nrow(d)])
  # The first and last show how far the folder reaches.
  if (length(near) == 0L) near <- c(1L, tail(seq_len(nrow(d)), 4L))
  d[unique(near), c("url", "size", "modified")]
}))
folder <- vapply(names(pages), function(p) {
  if (grepl("^https?://", p)) p else paste0(aemo_base_url(), p)
}, character(1))
listed <- listed[!duplicated(tolower(listed$url)), ]
listed$modified <- format(listed$modified, "%Y-%m-%d %H:%M")
listed$file <- index$file[match(tolower(listed$url), tolower(index$url))]
rest <- index[!tolower(index$url) %in% tolower(listed$url), ]
all <- rbind(
  listed[c("url", "file", "size", "modified")],
  if (nrow(rest) > 0L) data.frame(url = rest$url, file = rest$file, size = NA, modified = NA),
  data.frame(url = unname(folder), file = NA, size = NA, modified = NA))
utils::write.csv(all, file.path(out, "index.csv"), row.names = FALSE, na = "")

# --- 3. Check that the cut files give the same results ------------------------
idx <- nemweb_index(out)
bad <- 0L
for (i in seq_along(cases)) {
  forget()
  cache <- tempfile("cache_")
  dir.create(cache)
  old <- options(aemo.cache_dir = cache)
  got <- tryCatch(suppressWarnings(suppressMessages(testthat::with_mocked_bindings(
    eval(cases[[i]][[1L]]), aemo_now = function() now,
    aemo_perform = nemweb_perform(idx, normalizePath(out)), .package = "aemo"))),
    error = function(e) e)
  options(old)
  want <- expected[[i]]
  files <- !inherits(got, "error") && setequal(attr(got, "aemo_source"), attr(want, "aemo_source"))
  if (length(cases[[i]]) > 2L && !inherits(got, "error")) {
    got <- cases[[i]][[3L]](got)
    want <- cases[[i]][[3L]](want)
  }
  text <- function(x) do.call(paste, c(lapply(as.data.frame(x), as.character), sep = "|"))
  same <- if (inherits(got, "error")) conditionMessage(got) else if (
    identical(text(got), text(want))) "same" else if (
    nrow(got) > 0L && all(text(got) %in% text(want))) "part" else "DIFFERENT"
  cat(sprintf("%2d %-10s files %-5s %s rows  %s\n", i, same, files,
              if (inherits(got, "error")) "-" else nrow(got),
              substr(paste(deparse(cases[[i]][[1L]]), collapse = ""), 1L, 90L)))
  if (!same %in% c("same", "part") || !files) bad <- bad + 1L
}
cat("Size:", sum(file.size(list.files(out, full.names = TRUE))) / 1e3, "KB,",
    length(list.files(out)), "files\n")
if (bad > 0L) stop(bad, " requests give other results on the cut files.")
