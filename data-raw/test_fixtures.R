# Build tests/testthat/fixtures/: small extracts of Ofgem's real files, for
# tests that need no connection.
#
# Run from the package root: source("data-raw/test_fixtures.R"). Needs
# devtools, readxl, openxlsx, jsonlite and an internet connection. The last
# part checks that each cut-down file gives the same answers as the whole one.

devtools::load_all(quiet = TRUE)
out <- "tests/testthat/fixtures"
unlink(out, recursive = TRUE)
dir.create(out, recursive = TRUE)

# Charts, whole ----------------------------------------------------------
charts <- c(
  "-7wWeiqwF", # the axis title comes before the chart's own title
  "qVunmJEFF", # one column given twice
  "kEI44bOZy", # 0 for quarters without a survey
  "ZvwWoTl51", # cells with a dash
  "bePMY9qV_", # broken characters at the end of labels
  "E-nZ_3blQ", # broken pound signs
  "lVeuoASKI", # months, quarters and seasons in one chart
  "0UkDDFW8o", # two entries in the listing
  "0IwJatYrR"  # one of the charts on the debt page
)
for (id in charts) {
  file.copy(ofgem_fetch(sprintf(OFGEM_EVERVIZ_URL, id), ext = "js"),
            file.path(out, paste0("chart_", id, ".js")))
}

# Listing: six of the entries of the first page and of the retail filter --
cut_listing <- function(filters, keep, name) {
  first <- NULL
  items <- list()
  for (p in 0:7) {
    js <- jsonlite::fromJSON(ofgem_read_text(ofgem_fetch(ofgem_listing_url(p, filters), ext = "json")),
                             simplifyVector = FALSE)
    if (is.null(first)) first <- js
    if (length(js$items) == 0L) break
    items <- c(items, js$items)
  }
  hit <- vapply(items, function(i) any(vapply(keep, grepl, NA, x = i$markup, fixed = TRUE)), NA)
  first$items <- items[hit]
  first$meta$count <- length(first$items)
  writeLines(jsonlite::toJSON(first, auto_unbox = TRUE, null = "null", digits = NA), file.path(out, name),
             useBytes = TRUE)
  length(first$items)
}
keep <- c("sWt-9ss37", "-7wWeiqwF", "0UkDDFW8o", "bePMY9qV_", "lVeuoASKI")
print(cut_listing(NULL, keep, "listing.json"))
facets <- ofgem_parse_listing(ofgem_read_text(ofgem_fetch(ofgem_listing_url(0), ext = "json")))$facets
retail <- facets$value[facets$label == "Supply and Retail Market"]
print(cut_listing(list(facet_industry_sector = retail), keep, "listing_retail.json"))

# Pages: only the parts that are read ------------------------------------
debt <- ofgem_read_text(ofgem_fetch(OFGEM_DEBT_URL, ext = "html"))
h <- gsub("[[:space:]]+", " ", debt)
rx <- paste0("<span>[^<]+</span> </div> <div class=\"[^\"]*\" ",
             "id=\"chart-content-[0-9]+\">.*?id=\"highcharts-[A-Za-z0-9_-]+\"")
bits <- regmatches(h, gregexpr(rx, h, perl = TRUE))[[1L]]
writeLines(c("<!DOCTYPE html>", "<html>", bits, "</html>"), file.path(out, "debt.html"), useBytes = TRUE)

cap_page <- ofgem_read_text(ofgem_fetch(OFGEM_PRICE_CAP_PAGE, ext = "html"))
links <- regmatches(cap_page, gregexpr("<a [^>]*href=\"[^\"]+\\.xls[xm]?\"[^>]*>", cap_page))[[1L]]
writeLines(c("<!DOCTYPE html>", "<html>", links, "</html>"), file.path(out, "price_cap.html"), useBytes = TRUE)

# Workbook: the five sheets that are read, with eight of the cap periods ---
book <- ofgem_fetch(ofgem_annex9_candidates(ofgem_price_cap_files())$url[1L])
periods <- as.Date(c("2018-10-01", "2019-01-01", "2019-04-01", "2019-10-01", "2022-04-01",
                     "2025-01-01", "2026-01-01", "2026-10-01", "2027-01-01"))
sheets <- c("1b Historical level tables", "1c Consumption adjusted levels",
            "2a Historical_Other", "2b Historical_SC", "2c Historical_PPM")
wb <- openxlsx::createWorkbook()
for (s in sheets) {
  m <- as.matrix(suppressMessages(readxl::read_excel(
    book, sheet = s, col_names = FALSE, col_types = "text", .name_repair = "minimal",
    range = cellranger::cell_limits(c(1L, 1L), c(NA, NA)))))
  dimnames(m) <- NULL
  if (startsWith(s, "1c")) {
    m <- m[1:10, 1:6]
  } else {
    # Empty the columns of the other periods below each period heading.
    is_per <- matrix(grepl(OFGEM_PERIOD_RX, ifelse(is.na(m), "", m), perl = TRUE), nrow(m))
    for (j in which(colSums(is_per) > 0L)) {
      per <- ofgem_parse_period(m[which(is_per[, j])[1L], j])
      if (!per$start %in% periods) m[, j] <- NA
    }
  }
  openxlsx::addWorksheet(wb, s)
  num <- suppressWarnings(matrix(as.numeric(m), nrow(m)))
  for (j in seq_len(ncol(m))) {
    for (r in which(!is.na(m[, j]))) {
      openxlsx::writeData(wb, s, if (is.na(num[r, j])) m[r, j] else num[r, j],
                          startCol = j, startRow = r, colNames = FALSE)
    }
  }
}
openxlsx::saveWorkbook(wb, file.path(out, "annex9.xlsx"), overwrite = TRUE)

# The cut-down files give the same answers as the whole ones -------------
stopifnot(identical(ofgem_page_charts(debt),
                    ofgem_page_charts(ofgem_read_text(file.path(out, "debt.html")))))
full <- ofgem_price_cap_parse(book)
part <- ofgem_price_cap_parse(file.path(out, "annex9.xlsx"))
for (k in c("levels", "components")) {
  a <- full[[k]][full[[k]]$start %in% part[[k]]$start, ]
  rownames(a) <- NULL
  b <- part[[k]]
  rownames(b) <- NULL
  stopifnot(isTRUE(all.equal(a, b)), nrow(b) > 0L)
  cat(k, nrow(b), "rows,", length(unique(b$start)), "periods\n")
}
stopifnot(identical(full$benchmark_kwh, part$benchmark_kwh))
print(file.info(list.files(out, full.names = TRUE))["size"])
