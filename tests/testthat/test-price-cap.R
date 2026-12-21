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
  d$payment_method <- "other"
  d$consumption <- "benchmark"
  d$metering <- ifelse(d$fuel == "electricity", "single_rate", NA)
  ex <- c(975, 1140, 700, 830)
  d$value_gbp <- c(ex, ex * 1.05)
  d
}

test_that("period labels parse to start and end dates", {
  p <- readofgem:::ofgem_parse_period(c("Jan 2019 - Mar 2019", "October 2022 \u2013 December 2022", "junk"))
  expect_identical(p$period[1:2], c("January 2019 - March 2019", "October 2022 - December 2022"))
  expect_equal(p$end[1], as.Date("2019-03-31"))
  expect_true(is.na(p$start[3]))
})

test_that("cap levels parse from the key-and-period layout", {
  lev <- readofgem:::ofgem_parse_cap_levels(cap_sheet(), "other")
  expect_identical(nrow(lev), 8L)
  expect_setequal(lev$fuel_code, c("ElecSingle", "Gas"))
  expect_identical(unique(lev$region), "North West")
  expect_equal(lev$value[lev$fuel_code == "ElecSingle" & lev$consumption == "benchmark" &
                           lev$start == as.Date("2019-04-01")], 1140)
  expect_null(readofgem:::ofgem_parse_cap_levels(matrix("", 2, 2), "other"))
})

test_that("tidy levels give unit rates, standing charges and VAT", {
  lev <- readofgem:::ofgem_parse_cap_levels(cap_sheet(), "other")
  out <- readofgem:::ofgem_cap_levels_tidy(lev, cap_components())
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
})

test_that("ofgem_bill() adds standing charge, units and VAT", {
  lev <- readofgem:::ofgem_parse_cap_levels(cap_sheet(), "other")
  levels <- readofgem:::ofgem_cap_levels_tidy(lev, cap_components())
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
  mixed <- ofgem_bill(data = levels, period = c("2019-05-01", "Jan 2019 - Mar 2019"))
  expect_identical(nrow(mixed), 2L)
})

test_that("ofgem_bill() checks its inputs", {
  lev <- readofgem:::ofgem_parse_cap_levels(cap_sheet(), "other")
  levels <- readofgem:::ofgem_cap_levels_tidy(lev, cap_components())
  expect_error(ofgem_bill(-1, data = levels), "non-negative")
  expect_error(ofgem_bill(NULL, NULL, data = levels), "At least one")
  expect_error(ofgem_bill(data = levels, region = "Mars"), "Unknown")
  expect_error(ofgem_bill(data = levels, payment_method = "cash"), "Unknown")
  expect_error(ofgem_bill(data = levels, period = "2030-01-01"), "No cap period")
  expect_error(ofgem_bill(data = data.frame(x = 1)), "levels table")
})

test_that("period vectors can mix dates, labels and latest", {
  lev <- readofgem:::ofgem_parse_cap_levels(cap_sheet(), "other")
  levels <- readofgem:::ofgem_cap_levels_tidy(lev, cap_components())
  b <- ofgem_bill(data = levels, period = c("2019-02-01", "latest"))
  expect_identical(b$period, c("January 2019 - March 2019", "April 2019 - September 2019"))
})

test_that("region names are normalised and aliases accepted", {
  expect_identical(readofgem:::ofgem_fix_region(c("N Wales and Mersey ", "Southern Western", "South Wales", "London")),
                   c("Merseyside and Northern Wales", "South Western", "Southern Wales", "London"))
  m <- cap_sheet()
  m[2:5, 2] <- sub("North West", "N Wales and Mersey", m[2:5, 2])
  lev <- readofgem:::ofgem_parse_cap_levels(m, "other")
  levels <- readofgem:::ofgem_cap_levels_tidy(lev, cap_components())
  expect_true("Merseyside and Northern Wales" %in% levels$region)
  b <- ofgem_bill(data = levels, region = c("north wales", "N Wales and Mersey", "GB"))
  expect_identical(b$region, c("Merseyside and Northern Wales", "Merseyside and Northern Wales", "GB average"))
})
