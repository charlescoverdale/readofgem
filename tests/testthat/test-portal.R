test_that("listing pages parse into items and facets", {
  txt <- paste(readLines(test_path("fixtures", "listing.json"), warn = FALSE), collapse = "\n")
  p <- readofgem:::ofgem_parse_listing(txt)
  expect_identical(p$count, 30L)
  expect_identical(p$items$chart_id, c("sWt-9ss37", "abC_12-x"))
  expect_identical(p$items$title[1], "Gas demand & supply source by month")
  expect_identical(p$items$description[1], "Monthly gas demand")
  expect_identical(p$facets$facet, c("facet_industry_sector", "facet_industry_sector",
                                     "facet_fuel_type"))
  expect_identical(p$facets$label[2], "Transmission Network")
})

test_that("listing URLs carry facet filters", {
  u <- readofgem:::ofgem_listing_url(2, list(facet_industry_sector = "1609"))
  expect_match(u, "page=2", fixed = TRUE)
  expect_match(u, "filter%5Bfacet_industry_sector%5D%5Bpath%5D=field_industry_sector", fixed = TRUE)
  expect_match(u, "%5Bvalue%5D%5B%5D=1609", fixed = TRUE)
})

test_that("everviz scripts parse into a long table with US dates", {
  js <- paste(readLines(test_path("fixtures", "everviz.js"), warn = FALSE), collapse = "\n")
  ev <- readofgem:::ofgem_parse_everviz(js)
  expect_identical(ev$title, "Test chart")
  expect_identical(ev$delimiter, ";")
  tab <- readofgem:::ofgem_everviz_table(ev)
  expect_identical(nrow(tab), 3L)
  expect_identical(unique(tab$series), c("Series A", "Series B"))
  expect_equal(tab$date[1:2], as.Date(c("2024-01-02", "2024-03-15")))
  expect_equal(tab$value, c(1.5, 2, 2))
})

test_that("category labels become dates where unambiguous", {
  f <- readofgem:::ofgem_parse_category_date
  expect_equal(f(c("01/02/2024", "13/02/2024")), as.Date(c("2024-02-01", "2024-02-13")))
  expect_equal(f(c("01/02/2024", "02/02/2024"), "mm/dd/YYYY"), as.Date(c("2024-01-02", "2024-02-02")))
  expect_equal(f(c("Q1 1998", "2024 Q3", "Quarter 2 2024")),
               as.Date(c("1998-01-01", "2024-07-01", "2024-04-01")))
  expect_equal(f(c("Nov-25", "Apr 19*", "Jan-Mar2026", "November 2025")),
               as.Date(c("2025-11-01", "2019-04-01", "2026-01-01", "2025-11-01")))
  expect_equal(f("2024-06-30"), as.Date("2024-06-30"))
  expect_true(all(is.na(f(c("2021-22", "British Gas")))))
})

test_that("debt page charts are found with their titles", {
  html <- paste(readLines(test_path("fixtures", "debt.html"), warn = FALSE), collapse = "\n")
  ch <- readofgem:::ofgem_page_charts(html)
  expect_identical(ch$chart_id, c("oJdJwK0mD", "GZOZpyFkv"))
  expect_identical(ch$indicator[1], "Average debt & arrears with no arrangement")
})

test_that("ofgem_indicator() validates its id before going online", {
  expect_error(ofgem_indicator(c("a", "b")), "single chart id")
  expect_error(ofgem_indicator("bad id!"), "single chart id")
})

test_that("broken pound signs in chart labels are restored", {
  ev <- list(csv = "Q;\"Debt (\ufffdbn)\";\"Rate (\ufffd)\"\nQ1 2026;4.79;3",
             delimiter = ";", decimal = ".", date_format = NA_character_)
  tab <- readofgem:::ofgem_everviz_table(ev)
  expect_identical(unique(tab$series), c("Debt (\u00a3bn)", "Rate (\u00a3)"))
  expect_equal(tab$date[1], as.Date("2026-01-01"))
})
