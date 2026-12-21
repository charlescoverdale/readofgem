# Ofgem data portal: chart catalogue and chart data

#' @noRd
OFGEM_LISTING_URL <- "https://www.ofgem.gov.uk/api/listing/2156"

#' @noRd
OFGEM_PORTAL_URL <- "https://www.ofgem.gov.uk/news-and-insight/data/data-portal/all-available-charts"

#' @noRd
OFGEM_EVERVIZ_URL <- "https://app.everviz.com/inject/%s/"

#' Facets on the data portal listing: argument name, facet id and the
#' Drupal field the API filters on.
#' @noRd
OFGEM_FACETS <- data.frame(
  arg = c("sector", "fuel", "programme", "scheme"),
  facet = c("facet_industry_sector", "facet_fuel_type", "facet_programmes",
            "facet_scheme_name"),
  field = c("field_industry_sector", "field_fuel", "field_ofgem_programme",
            "field_scheme_name"),
  stringsAsFactors = FALSE
)

#' Regex for a JSON string value of a given key.
#' @noRd
ofgem_json_rx <- function(key) {
  paste0("\"", key, "\":\"((?:[^\"\\\\]|\\\\.)*)\"")
}

#' Build a listing URL for one page and a set of facet filters
#' (named list: facet id -> term values).
#' @noRd
ofgem_listing_url <- function(page, filters = list()) {
  q <- paste0("page=", page)
  for (f in names(filters)) {
    field <- OFGEM_FACETS$field[OFGEM_FACETS$facet == f]
    q <- c(q, paste0("filter%5B", f, "%5D%5Bpath%5D=", field),
           paste0("filter%5B", f, "%5D%5Bvalue%5D%5B%5D=", filters[[f]]))
  }
  paste0(OFGEM_LISTING_URL, "?", paste(q, collapse = "&"))
}

#' Parse one listing page (raw JSON text) into items, count and facets.
#' @noRd
ofgem_parse_listing <- function(txt) {
  count <- as.integer(ofgem_capture(txt, "\"count\":([0-9]+)"))
  markup <- regmatches(txt, gregexpr(ofgem_json_rx("markup"), txt, perl = TRUE))[[1L]]
  markup <- ofgem_json_unescape(sub("^\"markup\":\"", "", sub("\"$", "", markup)))
  attr_rx <- "data-js-chart-modal-data='([^']*)'"
  obj <- ofgem_html_unescape(ofgem_capture(markup, attr_rx))
  get <- function(key) ofgem_json_unescape(ofgem_capture(obj, ofgem_json_rx(key)))
  items <- data.frame(
    id = get("id"),
    chart_id = get("chart"),
    title = trimws(get("name")),
    description = ofgem_strip_html(get("content")),
    stringsAsFactors = FALSE
  )
  items <- items[!is.na(items$chart_id), , drop = FALSE]

  # Facet terms from the meta block.
  meta <- sub("^.*?\"meta\":", "", txt, perl = TRUE)
  blocks <- strsplit(meta, "\\{\"id\":\"(?=facet_)", perl = TRUE)[[1L]][-1L]
  facets <- ofgem_rbind(lapply(blocks, function(b) {
    fid <- ofgem_capture(b, "^(facet_[a-z_]+)\"")
    terms <- regmatches(b, gregexpr(
      "\"value\":\"([^\"]*)\",\"label\":\"((?:[^\"\\\\]|\\\\.)*)\"", b, perl = TRUE))[[1L]]
    if (length(terms) == 0L) return(NULL)
    data.frame(
      facet = fid,
      value = ofgem_capture(terms, "\"value\":\"([^\"]*)\""),
      label = ofgem_json_unescape(ofgem_capture(terms, "\"label\":\"((?:[^\"\\\\]|\\\\.)*)\"")),
      stringsAsFactors = FALSE
    )
  }))
  list(count = count, items = items, facets = facets)
}

#' Fetch every page of the listing for a set of filters.
#' @noRd
ofgem_listing_all <- function(filters = list(), refresh = FALSE) {
  first <- ofgem_parse_listing(ofgem_read_text(
    ofgem_fetch(ofgem_listing_url(0L, filters), refresh = refresh, ext = "json",
                what = "the data portal listing")))
  if (is.na(first$count)) {
    cli::cli_abort(c(
      "Could not read the Ofgem data portal listing.",
      "i" = "The listing API may have changed: {.url {OFGEM_PORTAL_URL}}"
    ), call = NULL)
  }
  items <- list(first$items)
  per_page <- max(nrow(first$items), 1L)
  n_pages <- ceiling(first$count / per_page)
  if (n_pages > 1L) {
    for (p in seq_len(n_pages - 1L)) {
      pg <- ofgem_parse_listing(ofgem_read_text(
        ofgem_fetch(ofgem_listing_url(p, filters), refresh = refresh, ext = "json",
                    what = "the data portal listing")))
      if (nrow(pg$items) == 0L) break
      items[[length(items) + 1L]] <- pg$items
    }
  }
  out <- ofgem_rbind(items)
  if (is.null(out)) out <- first$items
  out <- out[!duplicated(out$chart_id), , drop = FALSE]
  list(count = first$count, items = out, facets = first$facets)
}

#' Resolve user filter text to facet term values.
#' @noRd
ofgem_resolve_facet <- function(x, facet, facets, arg) {
  if (is.null(x)) return(NULL)
  terms <- facets[facets$facet == facet, , drop = FALSE]
  vals <- character(0L)
  for (s in x) {
    hit <- terms$value == s | tolower(terms$label) == tolower(s)
    if (!any(hit)) hit <- grepl(tolower(s), tolower(terms$label), fixed = TRUE)
    if (!any(hit)) {
      cli::cli_abort(c(
        "No {.arg {arg}} matches {.val {s}}.",
        "i" = "Available: {.val {terms$label}}."
      ), call = NULL)
    }
    vals <- c(vals, terms$value[hit])
  }
  unique(vals)
}

#' Catalogue of Ofgem data portal charts
#'
#' Lists the charts on the Ofgem data portal (retail and wholesale market
#' indicators, network performance and scheme statistics), from the
#' listing API behind the portal's search page. Each chart's data can be
#' read with [ofgem_indicator()].
#'
#' Filters are applied by Ofgem's API. Text is matched to the portal's
#' facet labels case-insensitively, and a partial match is accepted (for
#' example `sector = "retail"` matches "Supply and Retail Market"). Several
#' values within one filter are combined with "or"; different filters are
#' combined with "and".
#'
#' With `tags = TRUE` (the default) the catalogue also records each chart's
#' sector, fuel, programme and scheme tags. That takes one listing query per
#' facet term (about 40 requests), so the first call takes some seconds;
#' results are cached. Use `tags = FALSE` for a quick listing.
#'
#' Ofgem states that its retail and wholesale market indicators are not
#' intended for commercial use. The data are published under the Open
#' Government Licence v3.0.
#'
#' @param sector,fuel,programme,scheme Optional filters: industry sector
#'   (for example `"Supply and Retail Market"`), fuel type
#'   (`"Electricity"`, `"Gas"`), programme (for example
#'   `"Default Tariff Cap"`) and scheme (for example `"FIT"`, `"ECO"`).
#' @param tags If `TRUE`, add columns with each chart's facet tags.
#' @param refresh If `TRUE`, query Ofgem again even if cached results are
#'   fresh.
#' @return A data frame with one row per chart: `id` (Ofgem node id),
#'   `chart_id` (pass to [ofgem_indicator()]), `title`, `description` and,
#'   with `tags = TRUE`, `sector`, `fuel`, `programme` and `scheme`
#'   (semicolon-separated where a chart has several tags).
#' @family data portal
#' @export
#' @examples
#' \donttest{
#' op <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem"))
#' charts <- try(ofgem_indicators(sector = "retail", tags = FALSE))
#' if (!inherits(charts, "try-error")) head(charts[, c("chart_id", "title")])
#' options(op)
#' }
ofgem_indicators <- function(sector = NULL, fuel = NULL, programme = NULL,
                             scheme = NULL, tags = TRUE, refresh = FALSE) {
  base <- ofgem_listing_all(refresh = refresh)
  facets <- base$facets
  args <- list(sector = sector, fuel = fuel, programme = programme, scheme = scheme)
  filters <- list()
  for (i in seq_len(nrow(OFGEM_FACETS))) {
    v <- ofgem_resolve_facet(args[[OFGEM_FACETS$arg[i]]], OFGEM_FACETS$facet[i],
                             facets, OFGEM_FACETS$arg[i])
    if (!is.null(v)) filters[[OFGEM_FACETS$facet[i]]] <- v
  }
  items <- if (length(filters)) ofgem_listing_all(filters, refresh)$items else base$items

  if (isTRUE(tags) && nrow(items) > 0L) {
    terms <- facets
    cli::cli_progress_bar("Reading chart tags", total = nrow(terms))
    tag_rows <- vector("list", nrow(terms))
    for (k in seq_len(nrow(terms))) {
      f <- list(terms$value[k])
      names(f) <- terms$facet[k]
      ids <- ofgem_listing_all(f, refresh)$items$chart_id
      tag_rows[[k]] <- data.frame(chart_id = ids, facet = rep(terms$facet[k], length(ids)),
                                  label = rep(terms$label[k], length(ids)),
                                  stringsAsFactors = FALSE)
      cli::cli_progress_update()
    }
    cli::cli_progress_done()
    tag_rows <- ofgem_rbind(tag_rows)
    for (i in seq_len(nrow(OFGEM_FACETS))) {
      tr <- tag_rows[tag_rows$facet == OFGEM_FACETS$facet[i], , drop = FALSE]
      lab <- tapply(tr$label, tr$chart_id, function(z) paste(sort(unique(z)), collapse = "; "))
      items[[OFGEM_FACETS$arg[i]]] <- unname(lab[items$chart_id])
    }
  }
  rownames(items) <- NULL
  items
}

#' Split one delimited line, honouring double quotes.
#' @noRd
ofgem_split_line <- function(line, sep) {
  if (!nzchar(line)) return(character(0L))
  scan(text = line, what = "character", sep = sep, quote = "\"",
       quiet = TRUE, na.strings = character(0L), strip.white = TRUE,
       blank.lines.skip = FALSE, allowEscapes = FALSE)
}

#' Parse the everviz inject script into its CSV and data options.
#' @noRd
ofgem_parse_everviz <- function(js) {
  data_blk <- sub("^.*?\"data\":\\{", "", js, perl = TRUE)
  csv <- ofgem_capture(data_blk, ofgem_json_rx("csv"))
  if (is.na(csv)) csv <- ofgem_capture(js, ofgem_json_rx("csv"))
  if (is.na(csv)) return(NULL)
  list(
    csv = ofgem_json_unescape(csv),
    date_format = ofgem_json_unescape(ofgem_capture(data_blk, ofgem_json_rx("dateFormat"))),
    delimiter = ofgem_json_unescape(ofgem_capture(data_blk, ofgem_json_rx("itemDelimiter"))),
    decimal = ofgem_json_unescape(ofgem_capture(data_blk, ofgem_json_rx("decimalPoint"))),
    title = ofgem_strip_html(ofgem_json_unescape(ofgem_capture(
      js, paste0("\"title\":\\{(?:[^{}]|\\{[^{}]*\\})*?", ofgem_json_rx("text")))))
  )
}

#' Turn category labels into dates where the format is unambiguous.
#'
#' Declared formats (dd/mm/YYYY or mm/dd/YYYY) are honoured. Undeclared
#' slash dates are read day first unless the values show otherwise.
#' Quarter labels map to the first day of the quarter and month labels to
#' the first of the month; other labels (financial years, company names)
#' give NA.
#' @noRd
ofgem_parse_category_date <- function(x, date_format = NA_character_) {
  x <- trimws(sub("\\*+$", "", trimws(x)))
  out <- rep(as.Date(NA), length(x))
  mon <- function(s) match(tolower(substr(s, 1L, 3L)), tolower(month.abb))

  # Slash dates, optionally with a time.
  sl <- regmatches(x, regexec("^([0-9]{1,2})/([0-9]{1,2})/([0-9]{4})( [0-9:]+)?$", x))
  is_sl <- lengths(sl) > 0L
  if (any(is_sl)) {
    a <- as.integer(vapply(sl[is_sl], `[`, "", 2L))
    b <- as.integer(vapply(sl[is_sl], `[`, "", 3L))
    y <- as.integer(vapply(sl[is_sl], `[`, "", 4L))
    fmt <- tolower(date_format %||% NA_character_)
    us <- if (!is.na(fmt) && startsWith(fmt, "mm")) TRUE
          else if (!is.na(fmt) && startsWith(fmt, "dd")) FALSE
          else if (any(a > 12L)) FALSE
          else if (any(b > 12L)) TRUE
          else if (length(unique(a)) == 1L && length(unique(b)) > 1L) FALSE
          else if (length(unique(b)) == 1L && length(unique(a)) > 1L) TRUE
          else FALSE
    d <- if (us) sprintf("%04d-%02d-%02d", y, a, b) else sprintf("%04d-%02d-%02d", y, b, a)
    out[is_sl] <- suppressWarnings(as.Date(d, optional = TRUE))
  }

  # ISO dates.
  iso <- grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}", x) & is.na(out)
  out[iso] <- suppressWarnings(as.Date(substr(x[iso], 1L, 10L), optional = TRUE))

  # Quarters: "Q1 1998", "1998 Q1", "Quarter 2 2024".
  q1 <- regmatches(x, regexec("^(?:Q|Quarter )([1-4])[ -]*([0-9]{4})$", x, perl = TRUE))
  q2 <- regmatches(x, regexec("^([0-9]{4})[ -]*Q([1-4])$", x, perl = TRUE))
  for (i in which(is.na(out))) {
    q <- NULL
    if (length(q1[[i]]) == 3L) q <- c(q1[[i]][3L], q1[[i]][2L])
    if (length(q2[[i]]) == 3L) q <- c(q2[[i]][2L], q2[[i]][3L])
    if (!is.null(q)) {
      out[i] <- as.Date(sprintf("%s-%02d-01", q[1L], (as.integer(q[2L]) - 1L) * 3L + 1L))
    }
  }

  # Months: "Nov-25", "Nov 2025", "November 2025", "Apr-Jun 2010".
  mm <- regmatches(x, regexec(
    "^([A-Za-z]{3,9})(?:-[A-Za-z]{3,9})?[- ]?([0-9]{2}|[0-9]{4})$", x, perl = TRUE))
  for (i in which(is.na(out))) {
    if (length(mm[[i]]) != 3L) next
    m <- mon(mm[[i]][2L])
    if (is.na(m)) next
    y <- as.integer(mm[[i]][3L])
    if (y < 100L) y <- y + 2000L
    out[i] <- as.Date(sprintf("%04d-%02d-01", y, m))
  }
  out
}

#' Read the data behind one data portal chart
#'
#' Downloads the chart's definition from everviz, the service Ofgem uses to
#' draw portal charts, and returns its data table in long form.
#'
#' The first column of each chart is kept as `category`. Where it holds
#' dates, `date` gives them as a `Date`: charts that declare a day-first
#' (`dd/mm/YYYY`) or US month-first (`mm/dd/YYYY`) format are read as
#' declared (both occur on the portal); undeclared slash dates are read day
#' first unless the values show otherwise; quarters map to the first day of
#' the quarter and months to the first of the month. Financial years and
#' other labels give `NA` in `date`.
#'
#' @param id A chart id, the `chart_id` column of [ofgem_indicators()]
#'   (for example `"sWt-9ss37"`).
#' @param refresh If `TRUE`, download again even if a cached copy is fresh.
#' @return A data frame with columns `chart_id`, `category`, `date`,
#'   `series` and `value`, with the chart title in `attr(x, "title")`.
#' @family data portal
#' @export
#' @examples
#' \donttest{
#' op <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem"))
#' gas <- try(ofgem_indicator("sWt-9ss37"))
#' if (!inherits(gas, "try-error")) head(gas)
#' options(op)
#' }
ofgem_indicator <- function(id, refresh = FALSE) {
  if (!is.character(id) || length(id) != 1L || !grepl("^[A-Za-z0-9_-]+$", id)) {
    cli::cli_abort("{.arg id} must be a single chart id such as {.val sWt-9ss37}.",
                   call = NULL)
  }
  url <- sprintf(OFGEM_EVERVIZ_URL, id)
  js <- ofgem_read_text(ofgem_fetch(url, refresh = refresh, ext = "js",
                                    what = paste0("chart ", id)))
  ev <- ofgem_parse_everviz(js)
  if (is.null(ev)) {
    cli::cli_abort(c(
      "Chart {.val {id}} has no data table.",
      "i" = "The chart id may be wrong, or everviz changed its format: {.url {url}}"
    ), call = NULL)
  }
  out <- ofgem_everviz_table(ev)
  out <- cbind(chart_id = rep(id, nrow(out)), out, stringsAsFactors = FALSE)
  attr(out, "title") <- ev$title
  attr(out, "source") <- url
  out
}

#' Long table from a parsed everviz definition.
#' @noRd
ofgem_everviz_table <- function(ev) {
  lines <- strsplit(gsub("\r", "", ev$csv, fixed = TRUE), "\n", fixed = TRUE)[[1L]]
  lines <- lines[nzchar(trimws(lines))]
  if (length(lines) < 2L) {
    return(data.frame(category = character(0L), date = as.Date(character(0L)),
                      series = character(0L), value = numeric(0L),
                      stringsAsFactors = FALSE))
  }
  sep <- ev$delimiter
  if (is.na(sep) || !nzchar(sep)) {
    cnt <- vapply(c(",", ";", "\t"), function(s) {
      lengths(regmatches(lines[1L], gregexpr(s, lines[1L], fixed = TRUE)))
    }, numeric(1L))
    sep <- names(cnt)[which.max(cnt)]
  }
  # Some charts carry a broken pound sign (U+FFFD) in their labels, as in
  # "(\ufffdbn)". Restore it where it can only be a currency sign.
  lines <- gsub("\ufffd(?=[0-9]|bn\\b|m\\b|k\\b|\\))", "\u00a3", lines, perl = TRUE)
  rows <- lapply(lines, ofgem_split_line, sep = sep)
  hdr <- rows[[1L]]
  body <- rows[-1L]
  width <- max(length(hdr), lengths(body))
  hdr <- c(hdr, rep("", width - length(hdr)))
  hdr[!nzchar(hdr) | hdr == "null"] <- paste0("V", which(!nzchar(hdr) | hdr == "null"))
  if (hdr[1L] == "V1") hdr[1L] <- "category"
  mat <- t(vapply(body, function(r) c(r, rep("", width - length(r)))[seq_len(width)],
                  character(width)))
  if (width == 1L) mat <- matrix(mat, ncol = 1L)
  category <- mat[, 1L]
  vals <- mat[, -1L, drop = FALSE]
  if (!is.na(ev$decimal) && ev$decimal == ",") vals[] <- sub(",", ".", vals, fixed = TRUE)
  n <- nrow(mat)
  k <- ncol(vals)
  out <- data.frame(
    category = rep(category, times = k),
    date = rep(ofgem_parse_category_date(category, ev$date_format), times = k),
    series = rep(hdr[-1L], each = n),
    value = ofgem_as_number(as.vector(vals)),
    stringsAsFactors = FALSE
  )
  out[!is.na(out$value), , drop = FALSE]
}
