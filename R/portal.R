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

#' Parse JSON text, or NULL if it is not JSON.
#' @noRd
ofgem_json <- function(txt) {
  if (length(txt) != 1L || is.na(txt)) return(NULL)
  tryCatch(jsonlite::fromJSON(txt, simplifyVector = FALSE), error = function(e) NULL)
}

#' A field of a parsed JSON object as one string, NA if absent.
#' @noRd
ofgem_field <- function(x, ...) {
  for (k in c(...)) {
    if (!is.list(x)) return(NA_character_)
    x <- x[[k]]
  }
  if (is.atomic(x) && length(x) == 1L) as.character(x) else NA_character_
}

#' Parse one listing page (raw JSON text) into items, count and facets.
#' @noRd
ofgem_parse_listing <- function(txt) {
  js <- ofgem_json(txt)
  # Each item is a piece of HTML that carries the chart's details as JSON.
  items <- ofgem_rbind(lapply(js$items, function(it) {
    chart <- ofgem_json(ofgem_html_unescape(ofgem_capture(
      ofgem_field(it, "markup"), "data-js-chart-modal-data='([^']*)'")))
    if (is.na(ofgem_field(chart, "chart"))) return(NULL)
    data.frame(
      id = ofgem_field(chart, "id"),
      chart_id = ofgem_field(chart, "chart"),
      title = trimws(ofgem_field(chart, "name")),
      description = ofgem_strip_html(ofgem_field(chart, "content")),
      stringsAsFactors = FALSE
    )
  }))
  if (is.null(items)) {
    items <- data.frame(id = character(0L), chart_id = character(0L),
                        title = character(0L), description = character(0L),
                        stringsAsFactors = FALSE)
  }
  facets <- ofgem_rbind(lapply(js$meta$facets, function(f) {
    if (length(f$terms) == 0L) return(NULL)
    data.frame(
      facet = ofgem_field(f, "id"),
      value = vapply(f$terms, ofgem_field, character(1L), "value"),
      label = vapply(f$terms, ofgem_field, character(1L), "label"),
      stringsAsFactors = FALSE
    )
  }))
  list(count = suppressWarnings(as.integer(ofgem_field(js, "meta", "count"))),
       items = items, facets = facets)
}

#' Fetch every page of the listing for a set of filters.
#' @noRd
ofgem_listing_all <- function(filters = list(), refresh = FALSE) {
  first <- ofgem_parse_listing(ofgem_read_text(
    ofgem_fetch(ofgem_listing_url(0L, filters), refresh = refresh, ext = "json",
                what = "the data portal listing")))
  if (is.na(first$count) || is.null(first$facets)) {
    cli::cli_abort(c(
      "Could not read the Ofgem data portal listing.",
      "i" = "The listing API may have changed: {.url {OFGEM_PORTAL_URL}}"
    ), class = "readofgem_error", call = NULL)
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
  # Two entries can point to the same chart, so an entry is known by `id`.
  out <- out[!duplicated(out$id), , drop = FALSE]
  if (nrow(out) < first$count) {
    cli::cli_warn(c(
      "Ofgem's data portal lists {first$count} chart{?s} but only {nrow(out)} could be read.",
      "i" = "The listing may have changed: {.url {OFGEM_PORTAL_URL}}"
    ), class = "readofgem_incomplete")
  }
  list(count = first$count, items = out, facets = first$facets)
}

#' Resolve user filter text to facet term values.
#' @noRd
ofgem_resolve_facet <- function(x, facet, facets, arg) {
  if (is.null(x)) return(NULL)
  terms <- facets[facets$facet == facet, , drop = FALSE]
  x <- trimws(as.character(x))
  if (length(x) == 0L || anyNA(x) || !all(nzchar(x))) {
    cli::cli_abort(c("{.arg {arg}} must be text, or {.code NULL} for no filter.",
                     "i" = "Available: {.val {terms$label}}."), call = NULL)
  }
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
#' facet labels case-insensitively. If no label is the same, every label that
#' contains the text is used (for example `sector = "retail"` matches "Supply
#' and Retail Market", and `sector = "network"` both network sectors). Several
#' values within one filter are combined with "or"; different filters are
#' combined with "and".
#'
#' With `tags = TRUE` (the default) the catalogue also records each chart's
#' sector, fuel, programme and scheme tags. That takes one listing query per
#' facet term (about 40 requests), so the first call takes some seconds;
#' results are cached. Use `tags = FALSE` for a quick listing. Many charts
#' have no tag of some kinds, so a filter leaves out charts that Ofgem has
#' not tagged as well as those that do not match.
#'
#' A few entries point to the wrong chart. At the time of writing "Customer
#' satisfaction: Six large electricity suppliers" and the same for gas share
#' one `chart_id`, which holds the gas figures. The chart's own title is in
#' `attr(x, "title")` of what [ofgem_indicator()] returns.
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
#' @return A data frame with one row per entry: `id` (Ofgem node id),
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
  ofgem_check_flag(tags, "tags")
  ofgem_check_flag(refresh, "refresh")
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

  if (tags && nrow(items) > 0L) {
    terms <- facets
    cli::cli_progress_bar("Reading chart tags", total = nrow(terms))
    tag_rows <- vector("list", nrow(terms))
    for (k in seq_len(nrow(terms))) {
      f <- list(terms$value[k])
      names(f) <- terms$facet[k]
      ids <- ofgem_listing_all(f, refresh)$items$id
      tag_rows[[k]] <- data.frame(id = ids, facet = rep(terms$facet[k], length(ids)),
                                  label = rep(terms$label[k], length(ids)),
                                  stringsAsFactors = FALSE)
      cli::cli_progress_update()
    }
    cli::cli_progress_done()
    tag_rows <- ofgem_rbind(tag_rows)
    for (i in seq_len(nrow(OFGEM_FACETS))) {
      tr <- tag_rows[tag_rows$facet == OFGEM_FACETS$facet[i], , drop = FALSE]
      items[[OFGEM_FACETS$arg[i]]] <- vapply(items$id, function(id) {
        z <- sort(unique(tr$label[tr$id == id]))
        if (length(z)) paste(z, collapse = "; ") else NA_character_
      }, character(1L), USE.NAMES = FALSE)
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

#' Parse the everviz inject script: its CSV, data options and labels. The
#' script assigns the chart's definition, one line of JSON, to `options`.
#' @noRd
ofgem_parse_everviz <- function(js) {
  line <- regmatches(js, regexpr("var options = [^\n]*", js))
  if (length(line) == 0L) return(NULL)
  o <- ofgem_json(sub(";[[:space:]]*$", "", sub("^var options = ", "", line)))
  if (is.na(ofgem_field(o, "data", "csv"))) return(NULL)
  label <- function(...) {
    x <- ofgem_strip_html(ofgem_field(o, ...))
    if (is.na(x) || !nzchar(x) || grepl("or leave blank$", x)) NA_character_ else x
  }
  # One axis is an object, several are a list of objects.
  axes <- o$yAxis
  if (!is.null(names(axes))) axes <- list(axes)
  axes <- vapply(axes, function(a) {
    x <- ofgem_strip_html(ofgem_field(a, "title", "text"))
    if (is.na(x) || grepl("or leave blank$", x)) "" else x
  }, character(1L))
  axes <- axes[nzchar(axes)]
  list(
    csv = ofgem_field(o, "data", "csv"),
    date_format = ofgem_field(o, "data", "dateFormat"),
    delimiter = ofgem_field(o, "data", "itemDelimiter"),
    decimal = ofgem_field(o, "data", "decimalPoint"),
    title = label("title", "text"),
    axis = if (length(axes)) paste(axes, collapse = "; ") else NA_character_,
    as_of = label("caption", "text")
  )
}

#' Month numbers of English month names, in full or shortened.
#' @noRd
ofgem_month <- function(x) {
  x <- tolower(x)
  x[x %in% "sept"] <- "sep"
  i <- match(x, tolower(month.abb))
  ifelse(is.na(i), match(x, tolower(month.name)), i)
}

#' Turn category labels into dates where the format is unambiguous.
#'
#' Declared formats (dd/mm/YYYY or mm/dd/YYYY) are honoured. Undeclared
#' slash dates are read day first unless the values show otherwise.
#' Quarter labels map to the first day of the quarter, and labels of a month
#' or a range of months to the first of the (first) month; other labels
#' (years, seasons, company names) give NA, and so do ranges such as
#' "Dec-Feb 2020", whose year is not certain.
#' @noRd
ofgem_parse_category_date <- function(x, date_format = NA_character_) {
  x <- trimws(sub("\\*+$", "", trimws(x)))
  out <- rep(as.Date(NA), length(x))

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
    out[is_sl] <- as.Date(d, format = "%Y-%m-%d")
  }

  # ISO dates.
  iso <- grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}", x) & is.na(out)
  out[iso] <- as.Date(substr(x[iso], 1L, 10L), format = "%Y-%m-%d")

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

  # Months: "Nov-25", "November 2025", "Apr-Jun 2010", "Oct - Dec 24".
  mm <- regmatches(x, regexec(
    "^([A-Za-z]{3,9})\\s*(?:-\\s*([A-Za-z]{3,9}))?[- ]*([0-9]{4}|[0-9]{2})$", x, perl = TRUE))
  for (i in which(is.na(out))) {
    if (length(mm[[i]]) != 4L) next
    m <- ofgem_month(mm[[i]][2L])
    last <- if (nzchar(mm[[i]][3L])) ofgem_month(mm[[i]][3L]) else m
    if (is.na(m) || is.na(last) || last < m) next
    y <- as.integer(mm[[i]][4L])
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
#' the quarter, months and ranges of months to the first of the month. Years,
#' financial years, seasons ("2019 summer") and other labels give `NA` in
#' `date`, and one chart can mix them with months.
#'
#' The unit is not part of the chart's data. It is usually in the label of
#' the chart's vertical axis, which `axis` gives as published ("p/therm
#' (GBp)", "GBP £ million (2017/18 price base)"). Otherwise look in the
#' chart's title or in `series`. A few charts have two axes: `axis` then
#' gives both labels, since the chart does not say reliably which series is
#' on which.
#'
#' Rows come in the order of the chart, which is not always the order of
#' time. Ofgem's own slips are left as they are: a label can appear twice,
#' and one chart holds yearly totals among its months. Check for repeated
#' `category` and `series` pairs before you add up or reshape. Blank cells
#' are left out. A cell with a dash has `NA` in `value`.
#'
#' In four charts of its customer satisfaction survey (`k5Xb3BNyg`, `HwsiUcYVX`,
#' `kEI44bOZy` and `V14P-9qfH`) Ofgem writes 0 for every answer in a quarter without a
#' survey, such as the second quarter of 2026. Those are `NA` here. Zeros in other charts
#' are given as they are.
#'
#' @param id A chart id, the `chart_id` column of [ofgem_indicators()]
#'   (for example `"sWt-9ss37"`).
#' @param refresh If `TRUE`, download again even if a cached copy is fresh.
#' @return A data frame with columns `chart_id`, `category`, `date`,
#'   `series`, `value` and `axis`. `attr(x, "title")` is the chart's title,
#'   `attr(x, "as_of")` Ofgem's note on how current the data are (for example
#'   "Information correct as of November 2026"; `NA` if there is none) and
#'   `attr(x, "source")` the address the data came from.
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
  ofgem_check_flag(refresh, "refresh")
  url <- sprintf(OFGEM_EVERVIZ_URL, id)
  js <- ofgem_read_text(ofgem_fetch(url, refresh = refresh, ext = "js",
                                    what = paste0("chart ", id)))
  ev <- ofgem_parse_everviz(js)
  if (is.null(ev)) {
    cli::cli_abort(c(
      "Chart {.val {id}} has no data table.",
      "i" = "The chart id may be wrong, or everviz changed its format: {.url {url}}"
    ), class = "readofgem_error", call = NULL)
  }
  out <- ofgem_everviz_table(ev)
  if (id %in% OFGEM_SURVEY_CHARTS) {
    none <- tapply(out$value, out$category, function(v) all(is.na(v) | v == 0))
    out$value[none[out$category]] <- NA
  }
  out <- cbind(chart_id = rep(id, nrow(out)), out, axis = rep(ev$axis, nrow(out)),
               stringsAsFactors = FALSE)
  rownames(out) <- NULL
  attr(out, "title") <- ev$title
  attr(out, "as_of") <- ev$as_of
  attr(out, "source") <- url
  out
}

# Charts of the customer satisfaction survey in which Ofgem writes 0 for every answer
# in a quarter without a survey. In other charts a 0 can be real, such as no
# disconnections.
OFGEM_SURVEY_CHARTS <- c("k5Xb3BNyg", "HwsiUcYVX", "kEI44bOZy", "V14P-9qfH")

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
  # Some charts carry a broken character (U+FFFD) in their labels. Restore
  # the pound sign where it can only be one, as in "(\ufffdbn)", and drop the
  # rest, which stand for a space at the end of a label.
  lines <- gsub("\ufffd(?=[0-9]|bn\\b|m\\b|k\\b|\\))", "\u00a3", lines, perl = TRUE)
  lines <- gsub("\ufffd", "", lines, fixed = TRUE)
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
  # One chart holds the same column twice, label and all: keep one.
  twice <- vapply(seq_len(ncol(vals)), function(j) {
    any(vapply(seq_len(j - 1L), function(i) {
      hdr[i + 1L] == hdr[j + 1L] && identical(vals[, i], vals[, j])
    }, logical(1L)))
  }, logical(1L))
  vals <- vals[, !twice, drop = FALSE]
  hdr <- c(hdr[1L], hdr[-1L][!twice])
  if (!is.na(ev$decimal) && ev$decimal == ",") vals[] <- sub(",", ".", vals, fixed = TRUE)
  n <- nrow(mat)
  k <- ncol(vals)
  cells <- trimws(as.vector(vals))
  value <- ofgem_as_number(cells)
  odd <- unique(cells[is.na(value) & !cells %in% c("", "null", "-", "..", "n/a", "N/A", "NA", "x")])
  if (length(odd) > 0L) {
    cli::cli_warn("The chart holds {length(odd)} value{?s} that {?is/are} not a number, given as {.code NA}: {.val {odd}}.",
                  class = "readofgem_not_numeric")
  }
  out <- data.frame(
    category = rep(trimws(category), times = k),
    date = rep(ofgem_parse_category_date(category, ev$date_format), times = k),
    series = rep(trimws(hdr[-1L]), each = n),
    value = value,
    stringsAsFactors = FALSE
  )
  out[!cells %in% c("", "null"), , drop = FALSE]
}
