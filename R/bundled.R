# Bundled tables. These are built by the scripts in data-raw/ (not shipped
# in the package tarball) and stored in R/sysdata.rda.

OFGEM_SECTORS <- c("GD", "GT", "ET", "ED")

OFGEM_SECTOR_ALIASES <- c(
  "gas distribution" = "gd", "gas_distribution" = "gd",
  "gas transmission" = "gt", "gas_transmission" = "gt",
  "electricity transmission" = "et", "electricity_transmission" = "et",
  "electricity distribution" = "ed", "electricity_distribution" = "ed"
)

ofgem_filter <- function(d, col, x, arg, aliases = NULL, data = d) {
  if (is.null(x)) return(d)
  # The choices are those of the whole table, not of the rows that earlier
  # filters have left.
  choices <- sort(unique(data[[col]][!is.na(data[[col]])]))
  keep <- ofgem_match_arg(x, choices, arg, aliases)
  d[d[[col]] %in% keep, , drop = FALSE]
}

ofgem_finish <- function(d, dataset) {
  rownames(d) <- NULL
  attr(d, "source") <- "Ofgem, Open Government Licence v3.0"
  attr(d, "dataset") <- dataset
  d
}

#' RIIO-2 regulatory financial performance by licensee
#'
#' Return on regulatory equity (RoRE), its components and inputs, totex
#' performance, and RAV and gearing for every RIIO-2 network licensee, from
#' Ofgem's Regulatory Financial Performance Reporting (RFPR) supporting data
#' files.
#'
#' The summary sheets of the published workbooks show one view at a time,
#' chosen from dropdowns (notional or actual gearing; cumulative to date or
#' the full RIIO-2 period). This table is read from the licensee backup sheets
#' behind those views, so it holds every view: each year (actual or forecast),
#' cumulative to the reporting year, and the whole RIIO-2 period, at notional
#' and at actual gearing. Each row names the sheet and cell it came from; see
#' [ofgem_sources()] for the files.
#'
#' Money values are in the price base each sector reports in: 2018-19
#' prices for gas distribution and both transmission sectors, 2020-21 prices
#' for electricity distribution. RoRE rows are ratios (0.07 is 7%). The
#' 2023-24 workbook labels five SHET totex rows as 2009-10 prices. The next
#' workbook gives the same spending as 2018-19 prices, so they are given as
#' 2018-19 prices here.
#'
#' RIIO-2 runs from April 2021 to March 2026 for gas distribution and
#' transmission, and from April 2023 to March 2028 for electricity
#' distribution, so the electricity distribution rows start in 2023-24.
#'
#' "Allowed Equity Return" excludes the Business Plan Incentive, which is a
#' component of operational performance here; Ofgem's summary tables show
#' "Allowed Equity Return + BPI". Each report restates earlier years, so
#' compare figures within one `report`.
#'
#' Every value is that of its cell, with one exception. In the 2023-24
#' report the Cadent and UKPN sheets repeat one component (an output
#' delivery incentive and a penalty) in an unlabelled row that their totals
#' count twice. The operational and total RoRE here count it once, so 14
#' Cadent values (by up to 0.034 percentage points) and 12 UKPN values (by up
#' to 0.036) differ from the cell they name. Ofgem's summary for that year
#' counts UKPN's once but Cadent's twice, and so shows a total RoRE of 7.60%
#' for Cadent over the RIIO-2 period, where this table has 7.57%.
#'
#' The 2024-25 report has no label on two of SGN's RoRE components, its
#' shareholder contributions to the H100 and LTS projects, on its own sheet and on
#' that of the gas distribution sector. Their labels here are those of the rows in
#' GBP m that they are worked out from. In every block the components add up to the
#' operational and total RoRE.
#'
#' @param licensee Optional licensee code(s), for example `"Cadent"`,
#'   `"NGET"` or `"UKPN"`. `"Sector"` gives the sector aggregate. Case is
#'   ignored.
#' @param sector Optional sector(s): `"GD"` (gas distribution), `"GT"`
#'   (gas transmission), `"ET"` (electricity transmission) or `"ED"`
#'   (electricity distribution). Full names are also accepted.
#' @param table Optional table(s): `"rore"` (RoRE and its components, as
#'   ratios), `"rore_inputs"` (the same in GBP m, with equity RAV),
#'   `"totex"` (totex allowance, actuals and out- or underperformance, by
#'   licence area where reported) or `"rav_gearing"` (RAV and gearing
#'   summary).
#' @param report Reporting year(s): `"latest"` (the default, currently
#'   `"2024-25"`), `"2023-24"`, `"2024-25"` or `"all"`.
#'
#' @return A data frame with columns `report`, `sector`, `licensee`,
#'   `area` (licence area for totex rows that report one, otherwise `NA`),
#'   `table`, `gearing` (`"notional"` or `"actual"` for RoRE rows),
#'   `measure`, `period` (a financial year such as `"2024-25"`,
#'   `"Cumulative to 2024-25"` or `"RIIO-2 period"`), `status` (`"actual"`,
#'   `"forecast"` or `"actual and forecast"`), `unit`, `value`,
#'   `source_id`, `sheet` and `cell`.
#'
#' @family bundled
#' @export
#' @examples
#' # Total RoRE over the RIIO-2 period at notional gearing
#' r <- ofgem_rfpr(table = "rore")
#' r[r$gearing == "notional" & r$period == "RIIO-2 period" &
#'     r$measure == "RoRE - including financing and tax",
#'   c("sector", "licensee", "value")]
ofgem_rfpr <- function(licensee = NULL, sector = NULL, table = NULL,
                       report = "latest") {
  d <- ofgem_rfpr_data
  reports <- sort(unique(d$report))
  if (is.null(report)) report <- "all"
  report <- ofgem_match_arg(report, c(reports, "latest", "all"), "report")
  if (!"all" %in% report) {
    report[report == "latest"] <- reports[length(reports)]
    d <- d[d$report %in% report, , drop = FALSE]
  }
  all <- ofgem_rfpr_data
  d <- ofgem_filter(d, "sector", sector, "sector", OFGEM_SECTOR_ALIASES, all)
  d <- ofgem_filter(d, "licensee", licensee, "licensee", data = all)
  d <- ofgem_filter(d, "table", table, "table", data = all)
  ofgem_finish(d, "rfpr")
}

#' RIIO allowed cost of capital
#'
#' Ofgem's allowed cost of equity, cost of debt, WACC and notional gearing
#' for each RIIO price control: RIIO-1 (T1, GD1, ED1), RIIO-2 (T2, GD2,
#' ED2) and RIIO-3 (ET3, GT3, GD3; final determinations of 4 December 2025),
#' with the outcomes of appeals to the Competition and Markets Authority
#' (CMA) as separate, tagged rows.
#'
#' Values are as published, on the basis stated in `basis`, so compare like
#' with like. RIIO-1 values are real, deflated by RPI. RIIO-2 values and the
#' RIIO-3 cost of equity are real, deflated by CPIH. In RIIO-3 the cost of
#' debt, and with it the WACC, is semi-nominal: the part of the debt that is
#' not index-linked is allowed a nominal return. Ofgem also gives the RIIO-3
#' WACC in real (CPIH) and in nominal terms, as rows of their own.
#'
#' The cost of debt is indexed and moves each year, so the single value here
#' is the one Ofgem quoted at the decision; `estimate_type` and `note` say
#' which. Cost of equity is post-tax at the notional gearing. Each row
#' carries the URL and the table or page of its source.
#'
#' In October 2021 the CMA removed the outperformance deduction from the
#' RIIO-2 return on equity for transmission and gas distribution. It did not
#' publish a WACC. The one in the table for gas transmission, Cadent and SGN
#' Southern (2.91%) is that of the UK Regulators Network's annual cost of
#' capital report. For the other licensees the WACC of December 2020 is the
#' only one in the table, and its `note` gives the arithmetic without the
#' deduction. The appeals on RIIO-GD3, decided in October 2026, were not
#' about the cost of capital, so they have no rows.
#'
#' @param price_control Optional price control(s), for example `"RIIO-ED2"`
#'   or `"RIIO-GD3"`.
#' @param sector Optional sector(s): `"GD"`, `"GT"`, `"ET"` or `"ED"`.
#'   Full names are also accepted.
#' @param parameter Optional parameter(s): `"cost_of_equity"`,
#'   `"outperformance_adjustment"` (the RIIO-2 deduction from the cost of
#'   equity), `"allowed_return_on_equity"` (the cost of equity less the
#'   deduction), `"cost_of_debt"`, `"wacc_vanilla"` or `"notional_gearing"`.
#' @param appeals If `TRUE` (the default), include rows from CMA appeal
#'   decisions. Their `decision` column names the appeal.
#'
#' @return A data frame with columns `price_control`, `sector`, `licensee`
#'   (`NA` where a value applies to the whole sector, otherwise the
#'   licensees or licence areas it applies to, as named in the decision and
#'   separated by `"; "`; WPD is now NGED), `parameter`, `value`
#'   (a ratio: 0.05 is 5%), `basis`, `estimate_type`, `decision`,
#'   `decision_date`, `appeal` (`TRUE` for CMA rows), `source_id`,
#'   `source_url`, `source_ref` and `note`.
#'
#' @family bundled
#' @export
#' @examples
#' w <- ofgem_riio(parameter = "cost_of_equity")
#' w[, c("price_control", "sector", "value", "basis", "decision")]
ofgem_riio <- function(price_control = NULL, sector = NULL, parameter = NULL,
                       appeals = TRUE) {
  ofgem_check_flag(appeals, "appeals")
  d <- all <- ofgem_riio_data
  d <- ofgem_filter(d, "price_control", price_control, "price_control")
  d <- ofgem_filter(d, "sector", sector, "sector", OFGEM_SECTOR_ALIASES, all)
  d <- ofgem_filter(d, "parameter", parameter, "parameter", data = all)
  if (!appeals) d <- d[!d$appeal, , drop = FALSE]
  ofgem_finish(d, "riio")
}

#' Network licensees and their owners
#'
#' Gas and electricity network licensees in Great Britain, with the group
#' each belongs to, the licence areas it covers and its ultimate owners.
#'
#' Ownership is that stated in each licensee's latest accounts when the
#' table was built (December 2026), or in its group's annual report. It
#' changes: `source_date` is the date of the source.
#'
#' Independent network operators and offshore transmission owners, which
#' also hold licences, are not in the table.
#'
#' @param sector Optional sector(s): `"GD"`, `"GT"`, `"ET"` or `"ED"`.
#'   Full names are also accepted.
#'
#' @return A data frame with one row per licensee and columns `sector`,
#'   `group` (the short code used by [ofgem_rfpr()] and [ofgem_riio()]),
#'   `licensee` (the licensed company), `company_number` (Companies
#'   House), `licence_area`, `area_codes` (the licence area codes used in
#'   the `area` column of [ofgem_rfpr()], where a group reports by area),
#'   `owner_group`, `owner_detail`, `source_id`, `source_url`,
#'   `source_date` and `note`.
#'
#' @family bundled
#' @export
#' @examples
#' ofgem_companies(sector = "ED")[, c("group", "licensee", "owner_group")]
ofgem_companies <- function(sector = NULL) {
  d <- ofgem_companies_data
  d <- ofgem_filter(d, "sector", sector, "sector", OFGEM_SECTOR_ALIASES)
  ofgem_finish(d, "companies")
}

#' Sources for the bundled tables
#'
#' The documents behind [ofgem_rfpr()], [ofgem_riio()] and
#' [ofgem_companies()]: the publisher's URL, where in the document the values
#' sit, the date it was retrieved and, for the two workbooks behind
#' [ofgem_rfpr()], the file name and a SHA-256 checksum. Join on `source_id`.
#'
#' @param dataset Optional dataset(s): `"rfpr"`, `"riio"` or
#'   `"companies"`.
#'
#' @return A data frame with columns `source_id`, `dataset`, `title`,
#'   `publisher`, `url`, `page_url`, `file`, `location`, `published`,
#'   `retrieved` and `sha256`.
#'
#' @family bundled
#' @export
#' @examples
#' ofgem_sources("rfpr")[, c("source_id", "file", "retrieved")]
ofgem_sources <- function(dataset = NULL) {
  d <- ofgem_sources_data
  d <- ofgem_filter(d, "dataset", dataset, "dataset")
  ofgem_finish(d, "sources")
}
