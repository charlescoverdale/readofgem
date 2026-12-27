# Cache management

#' @noRd
ofgem_cache_dir <- function() {
  d <- getOption("readofgem.cache_dir",
                 default = tools::R_user_dir("readofgem", "cache"))
  if (!dir.exists(d) && !dir.create(d, recursive = TRUE, showWarnings = FALSE)) {
    cli::cli_abort("Could not create the cache folder {.path {d}}.",
                   class = "readofgem_error", call = NULL)
  }
  d
}

#' Inspect the readofgem cache
#'
#' Lists the files that live functions have downloaded from Ofgem. The
#' cache lives in `tools::R_user_dir("readofgem", "cache")` unless the
#' `readofgem.cache_dir` option points elsewhere. A saved file is used for 24
#' hours, or for the number of hours in the `readofgem.cache_max_age` option;
#' `refresh = TRUE` in any function that downloads fetches a new one.
#'
#' @return A list with elements `dir`, `n_files`, `size_bytes` and `files`
#'   (a data frame of file name, size in bytes and modification time).
#' @family cache
#' @export
#' @examples
#' op <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem"))
#' ofgem_cache_info()
#' options(op)
ofgem_cache_info <- function() {
  d <- ofgem_cache_dir()
  paths <- .ofgem_cache_files(d)
  if (length(paths) == 0L) {
    files <- data.frame(name = character(0L), size_bytes = numeric(0L),
                        modified = as.POSIXct(character(0L)),
                        stringsAsFactors = FALSE)
    return(list(dir = d, n_files = 0L, size_bytes = 0, files = files))
  }
  info <- file.info(paths)
  files <- data.frame(name = basename(paths), size_bytes = info$size,
                      modified = info$mtime, stringsAsFactors = FALSE)
  files <- files[order(files$name), , drop = FALSE]
  rownames(files) <- NULL
  list(dir = d, n_files = nrow(files), size_bytes = sum(files$size_bytes),
       files = files)
}

# The files in the cache folder that this package wrote. The default folder
# is the package's own. A folder set with options(readofgem.cache_dir = )
# may also hold the user's work, so there only files with the names this
# package gives them count.
.ofgem_cache_files <- function(dir) {
  files <- list.files(dir, full.names = TRUE)
  own <- tools::R_user_dir("readofgem", "cache")
  if (normalizePath(dir, mustWork = FALSE) == normalizePath(own, mustWork = FALSE)) {
    return(files)
  }
  pattern <- "^(www\\.ofgem\\.gov\\.uk|app\\.everviz\\.com|readofgem_dl)_"
  files[grepl(pattern, basename(files)) & !dir.exists(files)]
}

# How many other files and folders are in the cache folder.
.ofgem_cache_others <- function(dir) {
  length(setdiff(list.files(dir), basename(.ofgem_cache_files(dir))))
}

#' Clear the readofgem cache
#'
#' Deletes every file that live functions have downloaded. The next call
#' to a live function downloads afresh.
#'
#' In a folder set with `options(readofgem.cache_dir = )`, only files that
#' readofgem downloaded are deleted. Anything else there is left alone.
#'
#' @return Invisibly, the number of files removed.
#' @family cache
#' @export
#' @examples
#' op <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem"))
#' ofgem_clear_cache()
#' options(op)
ofgem_clear_cache <- function() {
  d <- ofgem_cache_dir()
  files <- .ofgem_cache_files(d)
  others <- .ofgem_cache_others(d)
  n <- length(files)
  if (n > 0L) unlink(files, recursive = TRUE, force = TRUE)
  cli::cli_inform("Removed {n} cached file{?s} from {.path {d}}.")
  if (others > 0L) {
    cli::cli_inform("Left {others} other file{?s} or folder{?s} there alone.")
  }
  invisible(n)
}
