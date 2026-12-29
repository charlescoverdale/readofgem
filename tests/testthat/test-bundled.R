test_that("ofgem_rfpr() returns the latest report by default", {
  r <- ofgem_rfpr()
  expect_identical(unique(r$report), "2024-25")
  expect_true(all(c("rore", "rore_inputs", "totex", "rav_gearing") %in% r$table))
  expect_true(all(r$sector %in% c("GD", "GT", "ET", "ED")))
  expect_false(anyNA(r$value))
  expect_true(all(r$source_id %in% ofgem_sources()$source_id))
  expect_setequal(unique(ofgem_rfpr(report = "all")$report), c("2023-24", "2024-25"))
})

test_that("ofgem_rfpr() counts the repeated 2023-24 rows once", {
  # Ofgem's 2023-24 summary tab: Cadent and UKPN, notional gearing, 2023-24.
  r <- ofgem_rfpr(report = "2023-24", licensee = c("Cadent", "UKPN"),
                  table = "rore")
  r <- r[r$gearing == "notional" & r$period == "2023-24", ]
  v <- function(lic, m) r$value[r$licensee == lic & r$measure == m]
  expect_equal(v("Cadent", "RoRE - Operational performance"), 0.0379415, tolerance = 1e-6)
  expect_equal(v("Cadent", "RoRE - including financing and tax"), 0.0845513, tolerance = 1e-6)
  expect_equal(v("UKPN", "RoRE - Operational performance"), 0.08678, tolerance = 1e-4)
  expect_equal(v("UKPN", "RoRE - including financing and tax"), 0.15364, tolerance = 1e-4)
})

test_that("the components of every RoRE block add up to its totals", {
  d <- ofgem_rfpr(table = "rore", report = "all")
  blocks <- split(d, paste(d$report, d$sheet, d$gearing, d$period))
  expect_length(blocks, 476)
  gap <- vapply(blocks, function(b) {
    finance <- grepl("^(Debt|Tax) performance", b$measure)
    operational <- b$value[b$measure == "RoRE - Operational performance"]
    max(abs(sum(b$value[!finance & !startsWith(b$measure, "RoRE - ")]) - operational),
        abs(operational + sum(b$value[finance]) -
              b$value[b$measure == "RoRE - including financing and tax"]))
  }, numeric(1))
  expect_lt(max(gap), 1e-9)
})

test_that("SGN's two unlabelled components have their names", {
  # 2024-25 workbook, sheet SGN: rows 25 and 26 have figures and no label. They
  # are rows 83 and 84 (GBP m, labelled) over row 96, the equity RAV.
  r <- ofgem_rfpr("SGN")
  h <- r[r$measure == "H100 shareholder contribution" & r$period == "2021-22", ]
  equity <- r$value[r$cell == "D96"]
  expect_equal(h$value[h$cell == "D25"], -5.0687162359858812e-4)
  expect_equal(h$value[h$cell == "D25"], h$value[h$cell == "D83"] / equity)
  # The 2023-24 workbook has the labels, with the same values
  old <- ofgem_rfpr("SGN", report = "2023-24", table = "rore")
  for (m in paste(c("H100", "LTS"), "shareholder contribution")) {
    now <- r[r$measure == m & r$table == "rore" & r$period == "2022-23", ]
    then <- old[old$measure == m & old$period == "2022-23", ]
    expect_identical(now$gearing, c("notional", "actual"))
    expect_equal(now$value, then$value, tolerance = 0.01)
  }
})

test_that("ofgem_rfpr() reproduces Ofgem's presentation tab", {
  # RIIO-2 period total RoRE at notional gearing, as shown in the
  # 'RoRE by licensee 2024-25' tab of the 2024-25 file.
  r <- ofgem_rfpr(licensee = c("NGN", "wwu"), table = "rore")
  v <- r[r$gearing == "notional" & r$period == "RIIO-2 period" &
           r$measure == "RoRE - including financing and tax", ]
  expect_identical(v$licensee, c("NGN", "WWU"))
  expect_equal(round(v$value, 4), c(0.1148, 0.0360))
})

test_that("each row names the cell it came from", {
  # Read from the workbooks with openpyxl: report, sheet, cell, row label,
  # value.
  cells <- list(
    list("2024-25", "Cadent", "F12", "Totex outperformance", -0.01848350163307),
    list("2024-25", "UKPN", "K12", "Allowed Equity Return", 0.05466597611491642),
    list("2023-24", "GD", "D11", "Allowed Equity Return", 0.045181881),
    list("2023-24", "SHET", "D96", "Latest Totex actuals/forecast", 602.4218639899834),
    list("2024-25", "RAV-Gearing", "C7", "NPV-neutral equity element of RAV", 3893.6839342307812)
  )
  d <- ofgem_rfpr(report = "all")
  for (x in cells) {
    r <- d[d$report == x[[1]] & d$sheet == x[[2]] & d$cell == x[[3]], ]
    expect_identical(r$measure, x[[4]])
    expect_equal(r$value, x[[5]])
  }
  expect_false(anyDuplicated(d[c("report", "sheet", "cell")]) > 0L)
})

test_that("money values are in the price base of the price control", {
  # The 2023-24 workbook labels SHET's totex 2009-10 prices, but the 2024-25
  # one gives the same spending as 2018-19 prices.
  d <- ofgem_rfpr(report = "all")
  expect_setequal(unique(d$unit), c("ratio", "GBPm 2018-19 prices", "GBPm 2020-21 prices"))
  money <- d[d$unit != "ratio", ]
  expect_identical(money$unit == "GBPm 2020-21 prices", money$sector == "ED")
  s <- d[d$licensee == "SHET" & d$table == "totex" & d$period == "2021-22" &
           d$measure == "Latest Totex actuals/forecast", ]
  expect_equal(s$value[1], s$value[2], tolerance = 1e-5)
})

test_that("filters accept sector names and reject unknown values", {
  expect_identical(unique(ofgem_rfpr(sector = "electricity distribution")$sector), "ED")
  expect_error(ofgem_rfpr(licensee = "Nobody"), "Unknown")
  expect_error(ofgem_rfpr(report = "1999-00"), "Unknown")
  expect_error(ofgem_rfpr(report = NA), "Unknown")
  expect_error(ofgem_rfpr(licensee = character(0)), "empty")
  expect_identical(ofgem_rfpr(report = NULL), ofgem_rfpr(report = "all"))
  expect_identical(ofgem_rfpr(report = c("latest", "2023-24")), ofgem_rfpr(report = "all"))
  # A valid pair with nothing in common is an empty table, not an unknown value.
  expect_identical(nrow(ofgem_rfpr(sector = "GD", licensee = "UKPN")), 0L)
})

test_that("ofgem_riio() covers every price control with sources", {
  w <- ofgem_riio()
  expect_true(all(c("RIIO-T1", "RIIO-GD1", "RIIO-ED1", "RIIO-T2", "RIIO-GD2", "RIIO-ED2",
                    "RIIO-ET3", "RIIO-GT3", "RIIO-GD3") %in% w$price_control))
  expect_true(all(w$value > 0 | w$parameter == "outperformance_adjustment"))
  expect_true(all(w$value < 1))
  expect_true(all(w$source_id %in% ofgem_sources("riio")$source_id))
  coe <- ofgem_riio("RIIO-GD3", parameter = "cost_of_equity", appeals = FALSE)
  expect_equal(coe$value, 0.0612)
  expect_false(any(ofgem_riio(appeals = FALSE)$appeal))
  expect_true(any(w$appeal))
  expect_error(ofgem_riio(appeals = "yes"), "TRUE")
})

test_that("ofgem_riio() credits the CMA only with what it decided", {
  cma <- ofgem_riio()
  cma <- cma[cma$appeal, ]
  # The 2026 appeals on RIIO-GD3 were not about the cost of capital.
  expect_setequal(unique(cma$price_control), c("RIIO-T2", "RIIO-GD2"))
  expect_identical(unique(cma$decision_date), as.Date("2021-10-28"))
  wacc <- cma[cma$parameter == "wacc_vanilla", ]
  expect_identical(unique(wacc$source_id), "ukrn_2024")
  expect_equal(wacc$value, c(0.0291, 0.0291))
})

test_that("ofgem_riio() states the basis of the RIIO-3 values", {
  r3 <- ofgem_riio(c("RIIO-ET3", "RIIO-GT3", "RIIO-GD3"))
  expect_identical(unique(r3$basis[r3$parameter == "cost_of_debt"]), "semi_nominal")
  expect_identical(unique(r3$basis[r3$parameter == "cost_of_equity"]), "real_cpih")
  expect_setequal(r3$basis[r3$parameter == "wacc_vanilla"], c("semi_nominal", "real_cpih", "nominal"))
})

test_that("ofgem_companies() lists every RFPR licensee group", {
  co <- ofgem_companies()
  groups <- setdiff(unique(ofgem_rfpr()$licensee), "Sector")
  expect_true(all(groups %in% co$group))
  expect_false(anyDuplicated(co$licensee) > 0)
  expect_true(all(nchar(co$company_number) %in% c(8L)))
  expect_identical(unique(ofgem_companies("GT")$group), "NGGT")
  expect_true(all(co$source_id %in% ofgem_sources("companies")$source_id))
  # Every row rests on a document published in 2026.
  expect_true(all(format(co$source_date, "%Y") == "2026"))
  # The four owners' shares in note 26 of the accounts to March 2026.
  wwu <- co$owner_detail[co$group == "WWU"]
  for (x in c("39%", "36%", "22%", "3%")) expect_match(wwu, x, fixed = TRUE)
})

test_that("ofgem_sources() describes every source once", {
  s <- ofgem_sources()
  expect_false(anyDuplicated(s$source_id) > 0)
  expect_setequal(unique(s$dataset), c("rfpr", "riio", "companies"))
  expect_true(all(grepl("^https://", s$url)))
  expect_s3_class(s$retrieved, "Date")
})
