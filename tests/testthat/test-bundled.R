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

test_that("ofgem_rfpr() reproduces Ofgem's presentation tab", {
  # RIIO-2 period total RoRE at notional gearing, as shown in the
  # 'RoRE by licensee 2024-25' tab of the 2024-25 file.
  r <- ofgem_rfpr(licensee = c("NGN", "wwu"), table = "rore")
  v <- r[r$gearing == "notional" & r$period == "RIIO-2 period" &
           r$measure == "RoRE - including financing and tax", ]
  expect_identical(v$licensee, c("NGN", "WWU"))
  expect_equal(round(v$value, 4), c(0.1148, 0.0360))
})

test_that("filters accept sector names and reject unknown values", {
  expect_identical(unique(ofgem_rfpr(sector = "electricity distribution")$sector), "ED")
  expect_error(ofgem_rfpr(licensee = "Nobody"), "Unknown")
  expect_error(ofgem_rfpr(report = "1999-00"), "Unknown")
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
})

test_that("ofgem_companies() lists every RFPR licensee group", {
  co <- ofgem_companies()
  groups <- setdiff(unique(ofgem_rfpr()$licensee), "Sector")
  expect_true(all(groups %in% co$group))
  expect_false(anyDuplicated(co$licensee) > 0)
  expect_true(all(nchar(co$company_number) %in% c(8L)))
  expect_identical(unique(ofgem_companies("GT")$group), "NGGT")
})

test_that("ofgem_sources() describes every source once", {
  s <- ofgem_sources()
  expect_false(anyDuplicated(s$source_id) > 0)
  expect_setequal(unique(s$dataset), c("rfpr", "riio", "companies"))
  expect_true(all(grepl("^https://", s$url)))
  expect_s3_class(s$retrieved, "Date")
})
