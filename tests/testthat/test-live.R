# These tests download from Ofgem and run only when LIVE_CHECKS is "true": weekly, on GitHub.

test_that("price cap levels download and match the cost stack", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  skip_if_offline("www.ofgem.gov.uk")
  skip_if_not_installed("readxl")
  cap <- ofgem_price_cap()
  expect_true(all(c("GB average", "London") %in% cap$region))
  expect_equal(min(cap$start), as.Date("2019-01-01"))
  expect_setequal(unique(cap$payment_method), c("direct_debit", "standard_credit", "prepayment"))
  # January to March 2025: 24.86p/kWh and 60.97p/day for direct debit
  # electricity, excluding VAT, as published.
  jan25 <- cap[cap$start == as.Date("2025-01-01") & cap$region == "GB average" &
                 cap$payment_method == "direct_debit" & cap$metering %in% "single_rate", ]
  expect_equal(round(jan25$unit_rate_p_kwh * 1.05, 2), 24.86)
  expect_equal(round(jan25$standing_charge_p_day * 1.05, 2), 60.97)

  comp <- ofgem_price_cap("components")
  expect_true(all(c("DF", "NC", "PC", "EBIT") %in% comp$component_code))
  # The bill at each period's benchmark consumption equals the dual fuel
  # total in the cost stack.
  last <- max(cap$start)
  bm <- cap[cap$start == last & cap$region == "GB average" & cap$payment_method == "direct_debit", ]
  b <- ofgem_bill(bm$benchmark_kwh[bm$metering %in% "single_rate"],
                  bm$benchmark_kwh[bm$fuel == "gas"], data = cap)
  tot <- comp$value_gbp[comp$start == last & comp$payment_method == "direct_debit" &
                          comp$fuel == "dual_fuel" & comp$consumption == "benchmark" &
                          comp$component_code == "Total_inc_VAT"]
  expect_equal(b$total_gbp, tot[1], tolerance = 1e-3)
})

test_that("data portal catalogue and a chart download", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  skip_if_offline("www.ofgem.gov.uk")
  ind <- ofgem_indicators(tags = FALSE)
  expect_gt(nrow(ind), 100)
  expect_true("sWt-9ss37" %in% ind$chart_id)
  retail <- ofgem_indicators(sector = "Supply and Retail Market", tags = FALSE)
  expect_lt(nrow(retail), nrow(ind))
  gas <- ofgem_indicator("sWt-9ss37")
  expect_gt(nrow(gas), 100)
  expect_s3_class(gas$date, "Date")
  expect_false(anyNA(gas$date))
  expect_match(attr(gas, "title"), "Gas demand and supply")
})

test_that("debt and arrears indicators download", {
  skip_if(Sys.getenv("LIVE_CHECKS") != "true")
  skip_if_offline("www.ofgem.gov.uk")
  debt <- ofgem_debt()
  expect_gt(length(unique(debt$chart_id)), 5)
  expect_false(anyNA(debt$indicator))
  # GBP 5.02bn at the end of June 2026.
  q2 <- debt[grepl("^Total financial value", debt$indicator) & debt$category == "Q2 2026" &
               grepl("Debt and Arrears", debt$series), ]
  expect_equal(q2$value, 5.02, tolerance = 0.05)
})
