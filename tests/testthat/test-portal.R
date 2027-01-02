# The charts are Ofgem's own files, saved in December 2026. The expected
# values were read from them by hand or with Python, not with the package.

chart <- function(id) {
  local_cache()
  httr2::local_mocked_responses(fake_ofgem)
  ofgem_indicator(id)
}

test_that("a chart's title is its own, not the label of its axis", {
  d <- chart("-7wWeiqwF")
  expect_identical(attr(d, "title"), "Number of active domestic suppliers by fuel type (GB)")
  expect_identical(unique(d$axis), "Number of suppliers")
  expect_match(attr(d, "as_of"), "correct as of", ignore.case = TRUE)
  expect_identical(attr(d, "source"), "https://app.everviz.com/inject/-7wWeiqwF/")
  expect_named(d, c("chart_id", "category", "date", "series", "value", "axis"))
  expect_false(anyNA(d$date))
})

test_that("a column published twice is given once", {
  d <- chart("qVunmJEFF")
  expect_false(anyDuplicated(d[c("category", "series")]) > 0L)
  expect_identical(sum(d$series == "2018-19"), length(unique(d$category[d$series == "2018-19"])))
})

test_that("a dash is a missing value, not a missing row", {
  d <- chart("ZvwWoTl51")
  expect_identical(nrow(d), 48L)
  expect_identical(sum(is.na(d$value)), 12L)
})

test_that("a quarter without a survey is missing, not 0 per cent", {
  d <- chart("kEI44bOZy")
  none <- c("Q2 2022", "Q1 2023", "Q2 2023", "Q4 2023", "Q1 2024", "Q2 2024", "Q2 2025", "Q4 2025", "Q2 2026")
  expect_setequal(d$category[is.na(d$value)], none)
  expect_identical(nrow(d), 62L)
  expect_gt(min(d$value, na.rm = TRUE), 50)
  # Elsewhere a 0 is a 0
  expect_true(all(OFGEM_SURVEY_CHARTS != "GZOZpyFkv"))
})

test_that("broken characters are repaired or removed", {
  d <- chart("bePMY9qV_")
  expect_true("Solid Wall Minimum Requirement" %in% d$category)
  expect_equal(d$value[d$category == "ECO4 Flex" & d$series == "Approved %"], 68.13)
  p <- chart("E-nZ_3blQ")
  expect_true(all(c("Fines (\u00a3)", "Total payments (\u00a3)") %in% p$series))
  expect_false(any(grepl("\ufffd", c(d$category, p$series))))
})

test_that("a chart that mixes months and seasons dates only the months", {
  d <- chart("lVeuoASKI")
  one <- function(x) unique(d$date[d$category == x])
  expect_equal(one("Oct - Dec 2022"), as.Date("2022-10-01"))
  expect_equal(one("Jan - Mar 2024"), as.Date("2024-01-01"))
  expect_true(is.na(one("2019 summer")))
  expect_true(is.na(one("2018/19 winter")))
})

test_that("a chart that everviz does not have gives a clear error", {
  local_cache()
  httr2::local_mocked_responses(fake_ofgem)
  expect_error(ofgem_indicator("nosuchone"), class = "readofgem_not_found")
  httr2::local_mocked_responses(function(req) reply("console.log('changed')"))
  expect_error(ofgem_indicator("nosuchone"), "changed its format", class = "readofgem_error")
})

test_that("values that are not numbers are reported", {
  ev <- list(csv = "Q;A\nQ1 2026;1,234.5\nQ2 2026;about 5\nQ3 2026;-\nQ4 2026;",
             delimiter = ";", decimal = ".", date_format = NA_character_)
  expect_warning(d <- readofgem:::ofgem_everviz_table(ev), "about 5",
                 class = "readofgem_not_numeric")
  expect_equal(d$value, c(1234.5, NA, NA))
})

test_that("two axes give both labels, and placeholder labels give none", {
  js <- function(axes) {
    paste0("x\n  var options = {\"title\":{\"text\":\"<b>T</b>\"},\"yAxis\":", axes,
           ",\"data\":{\"csv\":\"A;B\\n1;2\",\"itemDelimiter\":\";\"}};\ny")
  }
  p <- readofgem:::ofgem_parse_everviz
  expect_identical(p(js("[{\"title\":{\"text\":\"GWh\"}},{\"title\":{\"text\":\"%\"}}]"))$axis, "GWh; %")
  expect_identical(p(js("{\"title\":{\"text\":\"Add descriptive text or leave blank\"}}"))$axis,
                   NA_character_)
  expect_identical(p(js("[]"))$axis, NA_character_)
  expect_identical(p(js("[]"))$title, "T")
  expect_null(p("no chart here"))
})

test_that("category labels become dates where unambiguous", {
  f <- readofgem:::ofgem_parse_category_date
  expect_equal(f(c("01/02/2024", "13/02/2024")), as.Date(c("2024-02-01", "2024-02-13")))
  expect_equal(f(c("01/02/2024", "02/02/2024"), "mm/dd/YYYY"), as.Date(c("2024-01-02", "2024-02-02")))
  expect_equal(f(c("Q1 1998", "2024 Q3", "Quarter 2 2024")),
               as.Date(c("1998-01-01", "2024-07-01", "2024-04-01")))
  expect_equal(f(c("Nov-25", "Apr 19*", "Jan-Mar2026", "November 2025")),
               as.Date(c("2025-11-01", "2019-04-01", "2026-01-01", "2025-11-01")))
  expect_equal(f(c("Oct - Dec 24", "July-Sept  2024", "Jan - Mar 2023*", "Apr - June 26")),
               as.Date(c("2024-10-01", "2024-07-01", "2023-01-01", "2026-04-01")))
  expect_equal(f("2024-06-30"), as.Date("2024-06-30"))
  expect_true(all(is.na(f(c("2021-22", "British Gas", "2019 summer", "Dec-Feb 2020",
                            "FIT Year 1 (Apr 2010- March 2011)", "31/02/2024", "Marks 2020")))))
})

test_that("the listing keeps both entries that point to one chart", {
  local_cache()
  httr2::local_mocked_responses(fake_ofgem)
  x <- ofgem_indicators()
  expect_identical(nrow(x), 6L)
  expect_false(anyDuplicated(x$id) > 0L)
  twice <- x[x$chart_id == "0UkDDFW8o", ]
  expect_setequal(sub("^.*: ", "", twice$title),
                  c("Six large electricity suppliers", "Six large gas suppliers"))
  expect_type(x$sector, "character")
  expect_null(dim(x$sector))
  expect_identical(sum(x$sector %in% "Supply and Retail Market"), 4L)
  expect_identical(nrow(ofgem_indicators(sector = "retail", tags = FALSE)), 4L)
})

test_that("filters that say nothing are rejected", {
  local_cache()
  httr2::local_mocked_responses(fake_ofgem)
  expect_error(ofgem_indicators(sector = "", tags = FALSE), "must be text")
  expect_error(ofgem_indicators(fuel = NA, tags = FALSE), "must be text")
  expect_error(ofgem_indicators(sector = "Mars", tags = FALSE), "Supply and Retail Market")
  expect_error(ofgem_indicators(tags = "yes"), "TRUE")
})

test_that("a listing that comes back short is reported", {
  local_cache()
  js <- jsonlite::fromJSON(fixture("listing.json"), simplifyVector = FALSE)
  js$meta$count <- 7L
  httr2::local_mocked_responses(function(req) {
    reply(as.character(jsonlite::toJSON(js, auto_unbox = TRUE, null = "null")))
  })
  expect_warning(x <- ofgem_indicators(tags = FALSE), "lists 7 charts but only 6",
                 class = "readofgem_incomplete")
  expect_identical(nrow(x), 6L)
  httr2::local_mocked_responses(function(req) reply("{\"items\":[]}"))
  expect_error(ofgem_indicators(tags = FALSE, refresh = TRUE), "Could not read",
               class = "readofgem_error")
})

test_that("listing URLs carry facet filters", {
  u <- readofgem:::ofgem_listing_url(2, list(facet_industry_sector = "1609"))
  expect_match(u, "page=2", fixed = TRUE)
  expect_match(u, "filter%5Bfacet_industry_sector%5D%5Bpath%5D=field_industry_sector", fixed = TRUE)
  expect_match(u, "%5Bvalue%5D%5B%5D=1609", fixed = TRUE)
})

test_that("ofgem_indicator() validates its id before going online", {
  expect_error(ofgem_indicator(c("a", "b")), "single chart id")
  expect_error(ofgem_indicator("bad id!"), "single chart id")
  expect_error(ofgem_indicator(NA_character_), "single chart id")
})

test_that("debt page charts are found with their titles", {
  ch <- readofgem:::ofgem_page_charts(fixture_text("debt.html"))
  expect_identical(nrow(ch), 12L)
  expect_true("Number of disconnections for non-payment of debt" %in% ch$indicator)
  expect_false(anyNA(ch$chart_id))
  expect_false(any(grepl("&", ch$indicator, fixed = TRUE)))
})

test_that("ofgem_debt() gives the unit and checks what it is asked for", {
  local_cache()
  httr2::local_mocked_responses(fake_ofgem)
  d <- ofgem_debt("total financial value")
  expect_named(d, c("indicator", "chart_id", "category", "date", "series", "value", "axis"))
  expect_identical(unique(d$chart_id), "0IwJatYrR")
  # Ofgem's page: GBP 5.08bn at the end of the third quarter of 2026.
  last <- d[d$category == "Q3 2026", ]
  expect_equal(last$value[grepl("Debt and Arrears", last$series)], 5.08)
  expect_equal(sum(last$value[!grepl("Debt and Arrears", last$series)]), 5.08)
  expect_equal(unique(last$date), as.Date("2026-07-01"))
  expect_error(ofgem_debt("zzz"), "No debt indicator")
  expect_error(ofgem_debt(""), "must be text")
  expect_error(ofgem_debt(NA), "must be text")
})

test_that("a date that cannot exist does not take the others with it", {
  expect_equal(ofgem_parse_category_date(c("31/02/2020", "01/03/2020"), "dd/mm/YYYY"),
               as.Date(c(NA, "2020-03-01")))
  expect_equal(ofgem_parse_category_date(c("2020-13-01", "2020-03-01")),
               as.Date(c(NA, "2020-03-01")))
})
