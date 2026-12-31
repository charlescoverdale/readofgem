# Requests, downloads and cached files.
#
# Three rules hold throughout:
#   - a download replaces the saved copy only once it is complete and is the
#     kind of file expected;
#   - when a saved copy has to be used because Ofgem did not answer, a warning
#     says so and gives its date;
#   - a request is never repeated for longer than a user would wait.

#' @noRd
OFGEM_BASE_URL <- "https://www.ofgem.gov.uk"

#' @noRd
ofgem_user_agent <- function() {
  paste0("readofgem R package/", getNamespaceVersion("readofgem"),
         " (+https://github.com/charlescoverdale/readofgem)")
}

#' @noRd
ofgem_request <- function(url, stall = 60) {
  delay <- getOption("readofgem.delay", 0.5)
  req <- httr2::request(url)
  req <- httr2::req_user_agent(req, ofgem_user_agent())
  # Give up when nothing has arrived for `stall` seconds.
  req <- httr2::req_options(req, connecttimeout = 30, low_speed_limit = 1,
                            low_speed_time = stall)
  if (is.numeric(delay) && length(delay) == 1L && !is.na(delay) && delay > 0) {
    # One request, then a pause: `rate =` would allow a burst first.
    req <- httr2::req_throttle(req, capacity = 1, fill_time_s = delay,
                               realm = "readofgem")
  }
  req <- httr2::req_retry(
    req, max_tries = 3L, max_seconds = 60,
    # httr2 sleeps for as long as the server asks, whatever `max_seconds`
    # says. Report a long wait and let the user choose.
    is_transient = function(resp) {
      wait <- httr2::resp_retry_after(resp)
      httr2::resp_status(resp) %in% c(429L, 502L, 503L, 504L) &&
        (is.na(wait) || wait <= 20)
    },
    backoff = function(i) 2^i
  )
  httr2::req_error(req, is_error = function(resp) FALSE)
}

#' File name in the cache for a URL: the readable end of the address, then a
#' checksum of all of it. Chart ids that differ only in case or punctuation
#' ("ab-C", "ab_c") therefore never share a file.
#' @noRd
ofgem_cache_name <- function(url, ext = NULL) {
  host <- sub("^https?://([^/]+).*$", "\\1", url)
  tail <- gsub("[^A-Za-z0-9.]+", "_", sub("^https?://[^/]+/?", "", url))
  if (is.null(ext)) ext <- tolower(tools::file_ext(sub("[?#].*$", "", url)))
  tail <- sub(paste0("\\.", ext, "$"), "", tail)
  tail <- gsub("^_+|_+$", "", substr(tail, max(1L, nchar(tail) - 59L), nchar(tail)))
  paste0(host, "_", tail, "_", ofgem_checksum(url), if (nzchar(ext)) paste0(".", ext))
}

#' First twelve digits of the MD5 checksum of a string.
#' @noRd
ofgem_checksum <- function(x) {
  tmp <- tempfile("readofgem_")
  on.exit(unlink(tmp))
  writeBin(charToRaw(enc2utf8(x)), tmp)
  substr(unname(tools::md5sum(tmp)), 1L, 12L)
}

#' Is a cached file younger than the maximum age, in hours?
#' @noRd
ofgem_is_fresh <- function(path, max_age = getOption("readofgem.cache_max_age", 24)) {
  if (!file.exists(path) || file.size(path) == 0L) return(FALSE)
  age <- difftime(Sys.time(), file.info(path)$mtime, units = "hours")
  as.numeric(age) < max_age
}

#' Download a URL into the cache and return the local path.
#'
#' Uses the cached copy when it is fresh and still whole: a full disk or a
#' program that syncs files can cut it short. If Ofgem cannot be reached and an
#' older copy exists, warns and returns that; otherwise aborts. Errors have
#' class "readofgem_error" and one of
#'   readofgem_not_found   nothing at this address (404, 410)
#'   readofgem_http        any other error status, or a reply that is not the
#'                         kind of file asked for
#'   readofgem_connection  no answer
#' @noRd
ofgem_fetch <- function(url, refresh = FALSE, ext = NULL, what = "Ofgem data") {
  path <- file.path(ofgem_cache_dir(), ofgem_cache_name(url, ext))
  saved <- ofgem_is_whole(path)
  if (!isTRUE(refresh) && saved && ofgem_is_fresh(path)) return(path)

  # A name of its own, so that two sessions cannot write to the same file.
  tmp <- tempfile("readofgem_dl_", tmpdir = dirname(path))
  on.exit(unlink(tmp, force = TRUE), add = TRUE)
  host <- sub("^https?://([^/]+).*$", "\\1", url)
  resp <- tryCatch(httr2::req_perform(ofgem_request(url), path = tmp),
                   error = function(e) e)

  problem <- NULL
  hint <- NULL
  class <- "readofgem_http"
  if (inherits(resp, "error")) {
    cause <- conditionMessage(resp$parent %||% resp)
    problem <- paste0("The connection to ", host, " failed: ",
                      strsplit(cause, "\n", fixed = TRUE)[[1L]][1L])
    class <- "readofgem_connection"
  } else {
    status <- httr2::resp_status(resp)
    if (status >= 400L) {
      problem <- paste0(host, " answered with HTTP ", status, ".")
      if (status %in% c(404L, 410L)) class <- "readofgem_not_found"
      wait <- httr2::resp_retry_after(resp)
      if (!is.na(wait)) {
        hint <- paste("It asks for a wait of", ceiling(wait),
                      "seconds before the next try.")
      }
    } else {
      # Mocked responses carry the body rather than a file path.
      if (!file.exists(tmp) && httr2::resp_has_body(resp)) {
        writeBin(httr2::resp_body_raw(resp), tmp)
      }
      problem <- ofgem_bad_file(tmp, tools::file_ext(path))
    }
  }

  if (!is.null(problem)) {
    if (saved) {
      day <- format(file.info(path)$mtime, "%Y-%m-%d %H:%M")
      cli::cli_warn(c(
        "Could not refresh {what}. Using the copy saved on {day}.",
        "x" = "{problem}",
        "i" = if (!is.null(hint)) "{hint}"
      ), class = "readofgem_stale")
      return(path)
    }
    cli::cli_abort(c(
      "Could not download {what}.",
      "x" = "{problem}",
      "i" = if (!is.null(hint)) "{hint}",
      "i" = "Address: {.url {url}}"
    ), class = c(class, "readofgem_error"), call = NULL)
  }

  if (!suppressWarnings(file.rename(tmp, path)) &&
        !file.copy(tmp, path, overwrite = TRUE)) {
    cli::cli_abort("Could not write to {.path {path}}.", class = "readofgem_error",
                   call = NULL)
  }
  path
}

#' Why a downloaded file is not what its name says, or NULL when it is fine.
#' @noRd
ofgem_bad_file <- function(path, ext) {
  if (!file.exists(path) || file.size(path) == 0L) return("The reply was empty.")
  start <- readBin(path, "raw", 512L)
  text <- rawToChar(start[start > as.raw(0L) & start < as.raw(128L)])
  html <- grepl("^[[:space:]]*<(!doctype|html|head)", text, ignore.case = TRUE)
  if (ext %in% c("xlsx", "xlsm")) {
    # A spreadsheet is a zip archive with its index at the end, so one that
    # was cut short cannot be listed.
    whole <- tryCatch(nrow(utils::unzip(path, list = TRUE)) > 0L,
                      error = function(e) FALSE, warning = function(w) FALSE)
    if (!whole) return("The reply was not a complete spreadsheet.")
  } else if (ext == "json") {
    if (!grepl("^[[:space:]]*[[{]", text)) return("The reply was not JSON.")
    if (!isTRUE(try(jsonlite::validate(ofgem_read_text(path)), silent = TRUE)[1L])) {
      return("The reply was not complete JSON.")
    }
  } else if (ext == "js" && html) {
    return("The reply was a web page, not a chart.")
  } else if (ext == "html" && !grepl("<", text, fixed = TRUE)) {
    return("The reply was not a web page.")
  }
  NULL
}

#' Is a saved file still as it was downloaded? A web page or a chart that was cut
#' short can look right, with some of the figures missing, so its end has to be there.
#' This is not asked of a download, whose length is checked on arrival: if Ofgem's
#' pages come to end in another way, they are only fetched more often.
#' @noRd
ofgem_is_whole <- function(path) {
  ext <- tools::file_ext(path)
  if (!is.null(ofgem_bad_file(path, ext))) return(FALSE)
  ending <- switch(ext, html = "</html>", js = "\\}\\)?\\(\\)\\)?;?")
  if (is.null(ending)) return(TRUE)
  end <- utils::tail(readBin(path, "raw", file.size(path)), 200L)
  end <- rawToChar(end[end > as.raw(0L) & end < as.raw(128L)])
  grepl(paste0(ending, "[[:space:]]*$"), end, ignore.case = TRUE)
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
