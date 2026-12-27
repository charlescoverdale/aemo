# Cache management

#' @noRd
aemo_cache_dir <- function() {
  d <- getOption("aemo.cache_dir",
                 default = tools::R_user_dir("aemo", "cache"))
  if (!dir.exists(d)) dir.create(d, recursive = TRUE)
  d
}

# The files in the cache folder that this package wrote. The default folder
# is the package's own. A folder set with options(aemo.cache_dir = ) may
# also hold the user's work, so there only files with the names this package
# gives them count.
.aemo_cache_files <- function(dir) {
  files <- list.files(dir, full.names = TRUE)
  own <- tools::R_user_dir("aemo", "cache")
  if (normalizePath(dir, mustWork = FALSE) == normalizePath(own, mustWork = FALSE)) {
    return(files)
  }
  pattern <- "^([0-9a-f]{16}|[0-9]{10}_[0-9]{4})(\\.[A-Za-z0-9]+)?(\\.part[0-9]+)?$"
  files[grepl(pattern, basename(files)) & !dir.exists(files)]
}

# How many other files and folders are in the cache folder.
.aemo_cache_others <- function(dir) {
  length(setdiff(list.files(dir), basename(.aemo_cache_files(dir))))
}

#' Clear the aemo cache
#'
#' In a folder set with `options(aemo.cache_dir = )`, only files that aemo
#' downloaded are deleted. Anything else there is left alone.
#'
#' @return Invisibly returns `NULL`.
#' @family configuration
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = file.path(tempdir(), "aemo"))
#' aemo_clear_cache()
#' options(op)
#' }
aemo_clear_cache <- function() {
  d <- aemo_cache_dir()
  files <- .aemo_cache_files(d)
  others <- .aemo_cache_others(d)
  n <- length(files)
  if (n > 0L) unlink(files, recursive = TRUE)
  cli::cli_inform("Removed {n} cached file{?s} from {.path {d}}.")
  if (others > 0L) {
    cli::cli_inform("Left {others} other file{?s} or folder{?s} there alone.")
  }
  invisible(NULL)
}

#' Inspect the local aemo cache
#'
#' @return A list with `dir`, `n_files`, `size_bytes`, `size_human`, `files`.
#' @family configuration
#' @export
#' @examples
#' \donttest{
#' op <- options(aemo.cache_dir = file.path(tempdir(), "aemo"))
#' aemo_cache_info()
#' options(op)
#' }
aemo_cache_info <- function() {
  d <- aemo_cache_dir()
  empty <- data.frame(name = character(0L), size_bytes = numeric(0L),
                      modified = as.POSIXct(character(0L)),
                      stringsAsFactors = FALSE)
  paths <- .aemo_cache_files(d)
  if (length(paths) == 0L) {
    return(list(dir = d, n_files = 0L, size_bytes = 0,
                size_human = "0 B", files = empty))
  }
  info <- file.info(paths)
  files <- data.frame(name = basename(paths),
                      size_bytes = info$size,
                      modified = info$mtime,
                      stringsAsFactors = FALSE)
  files <- files[order(-files$size_bytes), , drop = FALSE]
  rownames(files) <- NULL
  total <- sum(files$size_bytes)
  list(dir = d, n_files = nrow(files), size_bytes = total,
       size_human = aemo_format_bytes(total), files = files)
}

#' Configure request throttling
#'
#' Sets the pause between requests to NEMweb. The default is one second.
#' NEMweb is a shared public server and turns away clients that ask too
#' quickly, so shorten the pause with care.
#'
#' @param delay Seconds between requests, above zero.
#' @return The previous value, invisibly.
#' @family configuration
#' @export
#' @examples
#' old <- aemo_throttle(2)
#' aemo_throttle(old)
aemo_throttle <- function(delay = 1) {
  if (!is.numeric(delay) || length(delay) != 1L || !is.finite(delay) || delay <= 0) {
    cli::cli_abort("{.arg delay} must be one number above zero.",
                   class = "aemo_bad_argument")
  }
  old <- getOption("aemo.throttle_delay", 1)
  options(aemo.throttle_delay = delay)
  invisible(old)
}
