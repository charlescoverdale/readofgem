# Debt and arrears indicators

#' @noRd
OFGEM_DEBT_URL <- "https://www.ofgem.gov.uk/data/debt-and-arrears-indicators"

#' Find the charts embedded on an Ofgem page: title and everviz id.
#' @noRd
ofgem_page_charts <- function(html) {
  h <- gsub("[[:space:]]+", " ", html)
  rx <- paste0("<span>([^<]+)</span> </div> <div class=\"[^\"]*\" ",
               "id=\"chart-content-([0-9]+)\">.*?id=\"highcharts-([A-Za-z0-9_-]+)\"")
  m <- regmatches(h, gregexpr(rx, h, perl = TRUE))[[1L]]
  if (length(m) == 0L) {
    ids <- unique(ofgem_capture(
      regmatches(h, gregexpr("id=\"highcharts-[A-Za-z0-9_-]+\"", h))[[1L]],
      "highcharts-([A-Za-z0-9_-]+)"))
    return(data.frame(indicator = rep(NA_character_, length(ids)), chart_id = ids,
                      stringsAsFactors = FALSE))
  }
  out <- data.frame(
    indicator = trimws(ofgem_html_unescape(ofgem_capture(m, rx))),
    chart_id = ofgem_capture(m, "id=\"highcharts-([A-Za-z0-9_-]+)\""),
    stringsAsFactors = FALSE
  )
  out[!duplicated(out$chart_id), , drop = FALSE]
}

#' Domestic debt and arrears indicators
#'
#' Downloads the charts on Ofgem's debt and arrears indicators page:
#' average debt with and without a repayment arrangement, the number of
#' accounts repaying a debt, prepayment repayment rates and plan lengths,
#' disconnections for debt, smart prepayment self-disconnections and the
#' total value of domestic debt and arrears. Eight charts are quarterly, and
#' begin between Q1 2006 and Q2 2022. The four on repayment rates and plan
#' lengths give one figure for each supplier, for the latest calendar year.
#'
#' Ofgem uses "arrears" for what is owed by customers who have not paid a
#' bill for more than 91 days and have no arrangement to repay it, and "debt"
#' for what is owed by customers who are repaying it under one. Amounts owed
#' are those on the last day of the quarter.
#'
#' The page's charts are found afresh on each call, so new indicators are
#' picked up when Ofgem adds them. Each chart is read with
#' [ofgem_indicator()].
#'
#' @param indicator Optional text to keep only indicators whose title
#'   contains it (case-insensitive), for example `"disconnection"`.
#' @param refresh If `TRUE`, download again even if cached copies are fresh.
#' @return A data frame with columns `indicator` (chart title), `chart_id`,
#'   `category`, `date`, `series`, `value` and `axis` (the label of the
#'   chart's vertical axis, which usually gives the unit). `category` keeps
#'   the original first column (for example `"Q3 2012"` or a supplier name);
#'   `date` is the first day of the quarter or month where there is one.
#' @family data portal
#' @export
#' @examples
#' \donttest{
#' op <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem"))
#' debt <- try(ofgem_debt("arrangement"))
#' if (!inherits(debt, "try-error")) head(debt)
#' options(op)
#' }
ofgem_debt <- function(indicator = NULL, refresh = FALSE) {
  ofgem_check_flag(refresh, "refresh")
  if (!is.null(indicator) &&
        (!is.character(indicator) || length(indicator) == 0L || anyNA(indicator) ||
           !all(nzchar(trimws(indicator))))) {
    cli::cli_abort("{.arg indicator} must be text, or {.code NULL} for every indicator.",
                   call = NULL)
  }
  html <- ofgem_read_text(ofgem_fetch(OFGEM_DEBT_URL, refresh = refresh, ext = "html",
                                      what = "the debt and arrears page"))
  charts <- ofgem_page_charts(html)
  if (nrow(charts) == 0L) {
    cli::cli_abort(c(
      "Found no charts on Ofgem's debt and arrears page.",
      "i" = "The page layout may have changed: {.url {OFGEM_DEBT_URL}}"
    ), class = "readofgem_error", call = NULL)
  }
  if (!is.null(indicator)) {
    keep <- Reduce(`|`, lapply(indicator, function(s) {
      grepl(tolower(s), tolower(charts$indicator), fixed = TRUE)
    }))
    if (!any(keep)) {
      cli::cli_abort(c("No debt indicator matches {.val {indicator}}.",
                       "i" = "Available: {.val {charts$indicator}}."), call = NULL)
    }
    charts <- charts[keep, , drop = FALSE]
  }
  out <- lapply(seq_len(nrow(charts)), function(i) {
    d <- ofgem_indicator(charts$chart_id[i], refresh = refresh)
    title <- charts$indicator[i]
    if (is.na(title)) title <- attr(d, "title") %||% NA_character_
    cbind(indicator = rep(title, nrow(d)), as.data.frame(d), stringsAsFactors = FALSE)
  })
  out <- ofgem_rbind(out)
  out <- out[, c("indicator", "chart_id", "category", "date", "series", "value", "axis")]
  attr(out, "source") <- OFGEM_DEBT_URL
  out
}
