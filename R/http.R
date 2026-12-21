# HTTP helpers

#' @noRd
OFGEM_BASE_URL <- "https://www.ofgem.gov.uk"

#' @noRd
ofgem_user_agent <- function() {
  paste0("readofgem R package/", getNamespaceVersion("readofgem"),
         " (+https://github.com/charlescoverdale/readofgem)")
}

#' @noRd
ofgem_request <- function(url, timeout = 120) {
  delay <- getOption("readofgem.delay", 0.5)
  req <- httr2::request(url)
  req <- httr2::req_user_agent(req, ofgem_user_agent())
  req <- httr2::req_throttle(req, rate = 1 / delay, realm = "readofgem")
  req <- httr2::req_timeout(req, timeout)
  req <- httr2::req_retry(req, max_tries = 3)
  httr2::req_error(req, is_error = function(resp) FALSE)
}

#' Turn a URL into a safe, readable cache file name.
#' @noRd
ofgem_cache_name <- function(url, ext = NULL) {
  x <- sub("^https?://", "", url)
  x <- gsub("[^A-Za-z0-9.]+", "_", x)
  x <- gsub("_+", "_", x)
  if (nchar(x) > 150L) {
    # Keep the tail (file name) and a checksum of the whole URL.
    sum <- sum(as.integer(charToRaw(url)) * seq_len(nchar(url, type = "bytes")))
    x <- paste0(substr(x, 1L, 60L), "_", sum %% 1e9, "_",
                substr(x, nchar(x) - 80L, nchar(x)))
  }
  if (!is.null(ext) && !grepl(paste0("\\.", ext, "$"), x)) x <- paste0(x, ".", ext)
  x
}

#' Is a cached file younger than the maximum age?
#' @noRd
ofgem_is_fresh <- function(path, max_age = getOption("readofgem.cache_max_age", 24)) {
  if (!file.exists(path) || file.size(path) == 0L) return(FALSE)
  age <- difftime(Sys.time(), file.info(path)$mtime, units = "hours")
  as.numeric(age) < max_age
}

#' Download a URL into the cache and return the local path.
#'
#' Uses the cached copy when it is fresh. If Ofgem cannot be reached and a
#' stale copy exists, warns and returns the stale copy; otherwise aborts
#' with an informative error.
#' @noRd
ofgem_fetch <- function(url, refresh = FALSE, ext = NULL, what = "Ofgem data") {
  path <- file.path(ofgem_cache_dir(), ofgem_cache_name(url, ext))
  if (!isTRUE(refresh) && ofgem_is_fresh(path)) return(path)

  tmp <- paste0(path, ".part")
  on.exit(unlink(tmp, force = TRUE), add = TRUE)
  resp <- tryCatch(
    httr2::req_perform(ofgem_request(url), path = tmp),
    error = function(e) e
  )

  failed <- NULL
  if (inherits(resp, "error")) {
    failed <- conditionMessage(resp)
  } else if (httr2::resp_status(resp) >= 400L) {
    failed <- paste0("HTTP ", httr2::resp_status(resp), " ",
                     httr2::resp_status_desc(resp))
  } else if (!file.exists(tmp) || file.size(tmp) == 0L) {
    failed <- "empty response"
  }

  if (!is.null(failed)) {
    if (file.exists(path) && file.size(path) > 0L) {
      cli::cli_warn(c(
        "Could not refresh {what} from Ofgem; using the cached copy.",
        "x" = failed,
        "i" = "Cached {format(file.info(path)$mtime, '%Y-%m-%d %H:%M')}."
      ))
      return(path)
    }
    cli::cli_abort(c(
      "Could not download {what} from Ofgem.",
      "x" = failed,
      "i" = "URL: {.url {url}}",
      "i" = "Check your connection, or try again later if Ofgem's site is down."
    ), call = NULL)
  }

  file.copy(tmp, path, overwrite = TRUE)
  path
}

#' Read a cached text file as one UTF-8 string.
#' @noRd
ofgem_read_text <- function(path) {
  x <- readLines(path, warn = FALSE, encoding = "UTF-8")
  paste(x, collapse = "\n")
}

#' Make a site-relative Ofgem link absolute.
#' @noRd
ofgem_abs_url <- function(href) {
  ifelse(grepl("^https?://", href), href, paste0(OFGEM_BASE_URL, href))
}
