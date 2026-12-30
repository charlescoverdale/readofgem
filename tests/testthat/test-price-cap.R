# fixtures/annex9.xlsx holds eight cap periods of the workbook Ofgem published
# in November 2026. Expected values are those Ofgem announced.

real_cap <- local({
  x <- NULL
  function() {
    skip_if_not_installed("readxl")
    if (is.null(x)) x <<- readofgem:::ofgem_price_cap_parse(fixture("annex9.xlsx"))
    x
  }
})

gb <- function(start, fuel, payment_method = "direct_debit") {
  l <- real_cap()$levels
  l[l$start == as.Date(start) & l$region == "GB average" & l$fuel == fuel &
      l$payment_method == payment_method & !l$metering %in% "multi_register", ]
}

# Synthetic Annex 9 sheet: two periods, one region, both fuels.
cap_sheet <- function() {
  m <- matrix("", 6, 4)
  m[1, 3:4] <- c("Jan 2019 - Mar 2019", "Apr 2019 - Sep 2019")
  m[2:5, 2] <- c("ElecSingle_Other_Nil_North West", "ElecSingle_Other_Benchmark_North West",
                 "Gas_Other_Nil_North West", "Gas_Other_Benchmark_North West")
  m[2:5, 3] <- c("200", "975", "100", "700")
  m[2:5, 4] <- c("210", "1,140", "110", "830")
  m
}

cap_components <- function() {
  d <- expand.grid(start = as.Date(c("2019-01-01", "2019-04-01")),
                   fuel = c("electricity", "gas"),
                   component_code = c("Total", "Total_inc_VAT"),
                   stringsAsFactors = FALSE)
  d$end <- as.Date(ifelse(d$start == as.Date("2019-01-01"), "2019-03-31", "2019-09-30"))
  d$payment_method <- "direct_debit"
  d$consumption <- "benchmark"
  d$metering <- ifelse(d$fuel == "electricity", "single_rate", NA)
  ex <- c(975, 1140, 700, 830)
  d$value_gbp <- c(ex, ex * 1.05)
  d
}

cap_levels <- function() {
  lev <- readofgem:::ofgem_parse_cap_levels(cap_sheet(), "direct_debit")
  readofgem:::ofgem_cap_levels_tidy(lev, cap_components())
}

test_that("rates are those Ofgem announced", {
  p <- function(x, rate) round(x[[rate]] * (1 + x$vat_rate), 2)
  # January to March 2025: 24.86p and 60.97p for electricity, 6.34p and
  # 31.65p for gas.
  expect_equal(p(gb("2025-01-01", "electricity"), "unit_rate_p_kwh"), 24.86)
  expect_equal(p(gb("2025-01-01", "electricity"), "standing_charge_p_day"), 60.97)
  expect_equal(p(gb("2025-01-01", "gas"), "unit_rate_p_kwh"), 6.34)
  expect_equal(p(gb("2025-01-01", "gas"), "standing_charge_p_day"), 31.65)
  # October to December 2026, without VAT on electricity: 26.32p and 54.83p,
  # 7.97p and 29.68p.
  expect_equal(p(gb("2026-10-01", "electricity"), "unit_rate_p_kwh"), 26.32)
  expect_equal(p(gb("2026-10-01", "electricity"), "standing_charge_p_day"), 54.83)
  expect_equal(p(gb("2026-10-01", "gas"), "unit_rate_p_kwh"), 7.97)
  expect_equal(p(gb("2026-10-01", "gas"), "standing_charge_p_day"), 29.68)
})

test_that("a typical bill is the headline cap", {
  l <- real_cap()$levels
  # GBP 1,738 in January 2025, at 2,700 and 11,500 kWh; GBP 2,166 in January
  # 2027, at 2,500 and 9,500 kWh.
  expect_equal(round(ofgem_bill(2700, 11500, period = "2025-01-01", data = l)$total_gbp), 1738)
  expect_equal(round(ofgem_bill(2500, 9500, period = "2027-01-01", data = l)$total_gbp), 2166)
})

test_that("prepayment levels before October 2019 are marked as not applied", {
  l <- real_cap()$levels
  ppm <- l[l$payment_method == "prepayment", ]
  expect_equal(sort(unique(ppm$start[ppm$indicative])), as.Date(c("2019-01-01", "2019-04-01")))
  expect_false(any(l$indicative[l$payment_method != "prepayment"]))
  bill <- function(...) ofgem_bill(3100, 12000, payment_method = "prepayment", data = l, ...)
  # Announced for October 2019 to March 2020: GBP 1,217.
  expect_silent(b <- bill(period = "2019-10-01"))
  expect_equal(round(b$total_gbp), 1217)
  expect_false(b$indicative)
  expect_warning(b <- bill(period = "2019-04-01"), "Nobody was charged",
                 class = "readofgem_indicative")
  expect_true(b$indicative)
})

test_that("the cost stack adds up and joins to the levels in every period", {
  x <- real_cap()
  k <- function(d, use) {
    paste(d$start, d$payment_method, d$fuel, d$metering, use)
  }
  cs <- x$components
  parts <- cs[!cs$component_code %in% c("Total", "Total_inc_VAT"), ]
  total <- cs[cs$component_code == "Total", ]
  s <- tapply(parts$value_gbp, k(parts, parts$consumption), sum)
  expect_equal(as.vector(s[k(total, total$consumption)]), total$value_gbp)
  # The same totals as in the table of levels, the first period included.
  t <- stats::setNames(total$value_gbp, k(total, total$consumption))
  g <- x$levels[x$levels$region == "GB average", ]
  expect_equal(unname(t[k(g, "benchmark")]), g$benchmark_gbp, tolerance = 1e-4)
  expect_equal(unname(t[k(g, "nil")]), g$nil_gbp, tolerance = 1e-4)
  expect_true(as.Date("2019-01-01") %in% cs$start)
  expect_false(as.Date("2018-10-01") %in% cs$start)
  expect_false(any(duplicated(cs[c("start", "payment_method", "fuel", "metering",
                                   "consumption", "component_code")])))
})

test_that("ofgem_price_cap() finds the newest workbook and says when it cannot use it", {
  skip_if_not_installed("readxl")
  local_cache()
  httr2::local_mocked_responses(fake_ofgem)
  expect_silent(l <- ofgem_price_cap())
  expect_identical(l$start, real_cap()$levels$start)
  expect_match(attr(l, "source"), "2026-11/", fixed = TRUE)

  # The newest file is cut short: an older one is used, with a warning.
  local_cache()
  whole <- fixture_raw("annex9.xlsx")
  httr2::local_mocked_responses(function(req) {
    if (grepl("2026-11/.*\\.xlsx$", req$url)) reply(whole[1:20000]) else fake_ofgem(req)
  })
  expect_warning(l <- ofgem_price_cap(), "older one", class = "readofgem_older_workbook")
  expect_false(grepl("2026-11/", attr(l, "source"), fixed = TRUE))

  local_cache()
  httr2::local_mocked_responses(function(req) reply("<html>nothing here</html>"))
  expect_error(ofgem_price_cap(), "no spreadsheet links", class = "readofgem_error")
  expect_error(ofgem_price_cap("everything"), "Unknown")
  expect_error(ofgem_price_cap(refresh = "yes"), "TRUE")
})

test_that("period labels parse to start and end dates", {
  p <- readofgem:::ofgem_parse_period(c("Jan 2019 - Mar 2019", "October 2022 \u2013 December 2022", "junk"))
  expect_identical(p$period[1:2], c("January 2019 - March 2019", "October 2022 - December 2022"))
  expect_equal(p$end[1], as.Date("2019-03-31"))
  expect_true(is.na(p$start[3]))
})

test_that("period labels are in English whatever the session's language", {
  old <- Sys.getlocale("LC_TIME")
  withr::defer(Sys.setlocale("LC_TIME", old))
  new <- suppressWarnings(Sys.setlocale("LC_TIME", "de_DE.UTF-8"))
  skip_if(new == "", "no German locale")
  p <- readofgem:::ofgem_parse_period("Jan 2019 - Mar 2019")
  expect_identical(p$period, "January 2019 - March 2019")
  expect_equal(readofgem:::ofgem_parse_category_date("May 2020"), as.Date("2020-05-01"))
})

test_that("cap levels parse from the key-and-period layout", {
  lev <- readofgem:::ofgem_parse_cap_levels(cap_sheet(), "direct_debit")
  expect_identical(nrow(lev), 8L)
  expect_setequal(lev$fuel_code, c("ElecSingle", "Gas"))
  expect_identical(unique(lev$region), "North West")
  expect_equal(lev$value[lev$fuel_code == "ElecSingle" & lev$consumption == "benchmark" &
                           lev$start == as.Date("2019-04-01")], 1140)
  expect_null(readofgem:::ofgem_parse_cap_levels(matrix("", 2, 2), "direct_debit"))
})

test_that("tidy levels give unit rates, standing charges and VAT", {
  out <- cap_levels()
  expect_setequal(unique(out$region), c("North West", "GB average"))
  e <- out[out$fuel == "electricity" & out$region == "North West" &
             out$start == as.Date("2019-01-01"), ]
  expect_equal(e$benchmark_kwh, 3100)
  expect_equal(e$unit_rate_p_kwh, 25)
  expect_equal(e$standing_charge_p_day, 200 / 365 * 100)
  expect_equal(e$vat_rate, 0.05)
})

test_that("benchmark consumption follows the revisions", {
  b <- readofgem:::OFGEM_BENCHMARK_KWH
  f <- readofgem:::ofgem_benchmark_for
  expect_equal(f(c("ElecSingle", "Gas", "ElecSingle"),
                 as.Date(c("2025-10-01", "2026-01-01", "2026-07-01")), b),
               c(3100, 11500, 2500))
  # The schedule in the package is that of the workbook.
  expect_equal(real_cap()$benchmark_kwh, b, ignore_attr = TRUE)
})

test_that("ofgem_bill() adds standing charge, units and VAT", {
  levels <- cap_levels()
  b <- ofgem_bill(2000, 10000, region = "north west", period = "all", data = levels)
  expect_identical(nrow(b), 2L)
  expect_equal(b$electricity_gbp[1], (200 + 0.25 * 2000) * 1.05)
  expect_equal(b$gas_gbp[1], (100 + 0.05 * 10000) * 1.05)
  expect_equal(b$total_gbp, b$electricity_gbp + b$gas_gbp)

  latest <- ofgem_bill(2000, NULL, data = levels, vat = FALSE)
  expect_identical(latest$period, "April 2019 - September 2019")
  expect_identical(latest$gas_gbp, 0)
  expect_equal(latest$electricity_gbp, 210 + (1140 - 210) / 3100 * 2000)

  by_date <- ofgem_bill(data = levels, period = as.Date("2019-02-14"))
  expect_identical(by_date$period, "January 2019 - March 2019")
  by_time <- ofgem_bill(data = levels, period = as.POSIXct("2019-02-14 12:00", tz = "UTC"))
  expect_identical(by_time, by_date)
  mixed <- ofgem_bill(data = levels, period = c("2019-05-01", "Jan 2019 - Mar 2019"))
  expect_identical(nrow(mixed), 2L)
})

test_that("ofgem_bill() checks its inputs", {
  levels <- cap_levels()
  expect_error(ofgem_bill(-1, data = levels), "non-negative")
  expect_error(ofgem_bill(Inf, data = levels), "non-negative")
  expect_error(ofgem_bill(NULL, NULL, data = levels), "At least one")
  expect_error(ofgem_bill(data = levels, region = "Mars"), "Unknown")
  expect_error(ofgem_bill(data = levels, region = NULL), "must not be empty")
  expect_error(ofgem_bill(data = levels, period = NULL), "must not be empty")
  expect_error(ofgem_bill(data = levels, payment_method = "cash"), "Unknown")
  expect_error(ofgem_bill(data = levels, payment_method = c("direct_debit", "prepayment")), "single")
  expect_error(ofgem_bill(data = levels, metering = c("single_rate", "multi_register")), "single")
  expect_error(ofgem_bill(data = levels, period = "2030-01-01"), "No cap period")
  expect_error(ofgem_bill(data = levels, period = "2019-13-45"), "No cap period")
  # Ofgem's six-month periods became three-month ones in October 2022, so half of a
  # period, or two at once, is not one
  expect_error(ofgem_bill(data = levels, period = "January 2019 - June 2019"),
               "is not a cap period.*January 2019 - March 2019.*April 2019")
  expect_error(ofgem_bill(data = levels, period = "January 2019 - February 2019"),
               "The cap period in that time.*January 2019 - March 2019")
  expect_error(ofgem_bill(data = data.frame(x = 1)), "levels table")
})

test_that("period vectors can mix dates, labels and latest", {
  b <- ofgem_bill(data = cap_levels(), period = c("2019-02-01", "latest"))
  expect_identical(b$period, c("January 2019 - March 2019", "April 2019 - September 2019"))
})

test_that("region names are normalised and aliases accepted", {
  expect_identical(readofgem:::ofgem_fix_region(c("N Wales and Mersey ", "Southern Western", "South Wales", "London")),
                   c("Merseyside and Northern Wales", "South Western", "Southern Wales", "London"))
  m <- cap_sheet()
  m[2:5, 2] <- sub("North West", "N Wales and Mersey", m[2:5, 2])
  lev <- readofgem:::ofgem_parse_cap_levels(m, "direct_debit")
  levels <- readofgem:::ofgem_cap_levels_tidy(lev, cap_components())
  expect_true("Merseyside and Northern Wales" %in% levels$region)
  b <- ofgem_bill(data = levels, region = c("north wales", "GB"))
  expect_identical(b$region, c("Merseyside and Northern Wales", "GB average"))
  one <- ofgem_bill(data = levels, region = c("north wales", "N Wales and Mersey"))
  expect_identical(nrow(one), 1L)
})

test_that("the region names of Ofgem's 2026 cap tables are accepted", {
  # Benchmark Maximum Charges for Charge Restriction Period 17a, in its order,
  # which is that of the workbook
  now <- c("North Western England", "North Eastern England", "Yorkshire", "Northern Scotland",
           "Southern England", "Southern Scotland", "Merseyside and Northern Wales", "London",
           "South Eastern England", "Eastern England", "East Midlands", "West Midlands",
           "South Western England", "Southern Wales")
  regions <- readofgem:::OFGEM_REGIONS
  expect_identical(
    readofgem:::ofgem_match_arg(now, regions, "region", readofgem:::OFGEM_REGION_ALIASES), regions
  )
})

test_that("the workbook of the cap before levelisation is not taken for Annex 9", {
  files <- data.frame(
    file = c("Energy-price-cap-levels-pre-levelised-rates-model-v1.30.xlsx",
             "Annex-9-Levelisation-allowance-methodology-and-levelised-cap-levels-v1.10.xlsx"),
    folder = "2026-05", url = c("a", "b")
  )
  expect_identical(readofgem:::ofgem_annex9_candidates(files)$url, "b")
})
