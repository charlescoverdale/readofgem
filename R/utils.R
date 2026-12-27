# Internal helpers

#' @noRd
`%||%` <- function(x, y) if (is.null(x)) y else x

#' Abort unless readxl is installed.
#' @noRd
ofgem_need_readxl <- function(what) {
  if (!requireNamespace("readxl", quietly = TRUE)) {
    cli::cli_abort(c(
      "{what} needs the {.pkg readxl} package to read Ofgem's Excel files.",
      "i" = "Install it with {.code install.packages(\"readxl\")}."
    ), call = NULL)
  }
  invisible(TRUE)
}

#' Undo the HTML entities Ofgem's pages use.
#' @noRd
ofgem_html_unescape <- function(x) {
  if (length(x) == 0L) return(character(0L))
  named <- c("&quot;" = "\"", "&#039;" = "'", "&#39;" = "'", "&apos;" = "'",
             "&lt;" = "<", "&gt;" = ">", "&nbsp;" = " ", "&ndash;" = "-",
             "&mdash;" = "-", "&pound;" = "\u00a3", "&rsquo;" = "'",
             "&lsquo;" = "'", "&rdquo;" = "\"", "&ldquo;" = "\"")
  for (i in seq_along(named)) {
    x <- gsub(names(named)[i], named[[i]], x, fixed = TRUE)
  }
  # Numeric entities, then &amp; last so "&amp;quot;" stays literal.
  x <- vapply(x, function(s) {
    if (is.na(s) || !grepl("&#", s, fixed = TRUE)) return(s)
    m <- gregexpr("&#[0-9]+;", s)
    ent <- regmatches(s, m)[[1L]]
    regmatches(s, m) <- list(vapply(ent, function(e) {
      intToUtf8(as.integer(gsub("[^0-9]", "", e)))
    }, character(1L), USE.NAMES = FALSE))
    s
  }, character(1L), USE.NAMES = FALSE)
  gsub("&amp;", "&", x, fixed = TRUE)
}

#' Strip HTML tags and squash whitespace.
#' @noRd
ofgem_strip_html <- function(x) {
  x <- gsub("<br\\s*/?>|</p>|</li>|</h[1-6]>", " ", x, perl = TRUE)
  x <- gsub("<[^>]+>", "", x, perl = TRUE)
  x <- ofgem_html_unescape(x)
  x <- gsub("[[:space:]\u00a0]+", " ", x, perl = TRUE)
  trimws(x)
}

#' Percent-decode a URL path (base R only).
#' @noRd
ofgem_url_decode <- function(x) {
  vapply(x, function(s) {
    if (!grepl("%[0-9A-Fa-f]{2}", s)) return(s)
    bytes <- charToRaw(s)
    out <- raw(0L)
    i <- 1L
    n <- length(bytes)
    while (i <= n) {
      if (bytes[i] == charToRaw("%") && i + 2L <= n) {
        hex <- rawToChar(bytes[(i + 1L):(i + 2L)])
        if (grepl("^[0-9A-Fa-f]{2}$", hex)) {
          out <- c(out, as.raw(strtoi(hex, 16L)))
          i <- i + 3L
          next
        }
      }
      out <- c(out, bytes[i])
      i <- i + 1L
    }
    res <- rawToChar(out)
    Encoding(res) <- "UTF-8"
    res
  }, character(1L), USE.NAMES = FALSE)
}

#' First capture group of a perl regex, NA where it does not match.
#' @noRd
ofgem_capture <- function(x, pattern) {
  m <- regexec(pattern, x, perl = TRUE)
  vapply(regmatches(x, m), function(r) if (length(r) >= 2L) r[[2L]] else NA_character_,
         character(1L))
}

#' Coerce a character vector of numbers (handles "-", blanks, commas, %).
#' "12%" gives 12. Anything else that is not a number gives NA.
#' @noRd
ofgem_as_number <- function(x) {
  x <- trimws(as.character(x))
  x <- gsub(",", "", x, fixed = TRUE)
  x <- sub("%$", "", x)
  x[x %in% c("", "-", "NA", "n/a", "N/A", "null", "..", "x")] <- NA_character_
  suppressWarnings(as.numeric(x))
}

#' Bind a list of data frames with identical columns.
#' @noRd
ofgem_rbind <- function(lst) {
  lst <- Filter(function(d) !is.null(d) && nrow(d) > 0L, lst)
  if (length(lst) == 0L) return(NULL)
  out <- do.call(rbind, lst)
  rownames(out) <- NULL
  out
}

#' Lower-case snake names.
#' @noRd
ofgem_clean_names <- function(x) {
  x <- tolower(x)
  x <- gsub("[^a-z0-9]+", "_", x)
  x <- gsub("^_+|_+$", "", x)
  gsub("_+", "_", x)
}

#' Match user input against allowed values, case-insensitively.
#' @noRd
ofgem_match_arg <- function(x, choices, arg, aliases = NULL) {
  if (is.null(x)) return(NULL)
  if (length(x) == 0L) {
    cli::cli_abort(c("{.arg {arg}} is empty.", "i" = "Valid values: {.val {choices}}."),
                   call = NULL)
  }
  key <- tolower(trimws(as.character(x)))
  if (!is.null(aliases)) {
    hit <- key %in% names(aliases)
    key[hit] <- unname(aliases[key[hit]])
  }
  lc <- tolower(choices)
  bad <- !key %in% lc
  if (any(bad)) {
    cli::cli_abort(c(
      "Unknown {.arg {arg}}: {.val {x[bad]}}.",
      "i" = "Valid values: {.val {choices}}."
    ), call = NULL)
  }
  choices[match(key, lc)]
}

#' As ofgem_match_arg(), for an argument that takes exactly one value.
#' @noRd
ofgem_one_of <- function(x, choices, arg, aliases = NULL) {
  if (length(x) != 1L) {
    cli::cli_abort(c("{.arg {arg}} must be a single value.",
                     "i" = "Valid values: {.val {choices}}."), call = NULL)
  }
  ofgem_match_arg(x, choices, arg, aliases)
}

#' Abort unless an argument is TRUE or FALSE.
#' @noRd
ofgem_check_flag <- function(x, arg) {
  if (!is.logical(x) || length(x) != 1L || is.na(x)) {
    cli::cli_abort("{.arg {arg}} must be {.code TRUE} or {.code FALSE}.", call = NULL)
  }
  invisible(x)
}

#' Keep cli from reading braces in text that is not ours.
#' @noRd
ofgem_cli_escape <- function(x) {
  gsub("}", "}}", gsub("{", "{{", x, fixed = TRUE), fixed = TRUE)
}

#' Name a character vector for cli bullets.
#' @noRd
ofgem_bullets <- function(x, type = "*") {
  names(x) <- rep(type, length(x))
  x
}

#' Rows with no missing values (base R stand-in for stats::complete.cases).
#' @noRd
stats_complete <- function(d) {
  rowSums(is.na(as.matrix(d))) == 0L
}
