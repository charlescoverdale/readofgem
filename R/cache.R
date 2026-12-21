# Cache management

#' @noRd
ofgem_cache_dir <- function() {
  d <- getOption("readofgem.cache_dir",
                 default = tools::R_user_dir("readofgem", "cache"))
  if (!dir.exists(d)) dir.create(d, recursive = TRUE, showWarnings = FALSE)
  d
}

#' Inspect the readofgem cache
#'
#' Lists the files that live functions have downloaded from Ofgem. The
#' cache lives in `tools::R_user_dir("readofgem", "cache")` unless the
#' `readofgem.cache_dir` option points elsewhere.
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
  paths <- list.files(d, full.names = TRUE)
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

#' Clear the readofgem cache
#'
#' Deletes every file that live functions have downloaded. The next call
#' to a live function downloads afresh.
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
  files <- list.files(d, full.names = TRUE)
  n <- length(files)
  if (n > 0L) unlink(files, recursive = TRUE, force = TRUE)
  cli::cli_inform("Removed {n} cached file{?s} from {.path {d}}.")
  invisible(n)
}
