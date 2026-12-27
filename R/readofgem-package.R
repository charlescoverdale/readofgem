#' readofgem: Download and Tidy Data from Ofgem, the GB Energy Regulator
#'
#' Functions to fetch and tidy public data published by Ofgem, the energy
#' regulator for Great Britain.
#'
#' Live functions download from Ofgem on each call and cache the files:
#'
#' * [ofgem_price_cap()]: default tariff cap levels by region, payment
#'   method and fuel, and the GB average cost stack.
#' * [ofgem_indicators()] and [ofgem_indicator()]: the catalogue of charts
#'   on the Ofgem data portal and the data behind any one chart.
#' * [ofgem_debt()]: the domestic debt and arrears indicators.
#'
#' Bundled functions return curated tables built from Ofgem publications,
#' with provenance in [ofgem_sources()]:
#'
#' * [ofgem_rfpr()]: RIIO-2 regulatory financial performance (RoRE, totex
#'   performance, RAV and gearing) by licensee.
#' * [ofgem_riio()]: allowed cost of equity, cost of debt, WACC and
#'   notional gearing from RIIO-1 to RIIO-3.
#' * [ofgem_companies()]: network licensees and their owners.
#'
#' [ofgem_bill()] computes an annual bill under any cap period from January
#' 2019.
#'
#' @section Licence and attribution:
#' Ofgem publishes its data under the Open Government Licence v3.0. Ofgem
#' states that its retail and wholesale market indicators "are not intended
#' for use or to be relied on for any commercial purposes", and that the
#' workbook behind [ofgem_price_cap()] is not intended for use as an index
#' in a financial instrument or contract, or as a benchmark. Attribute data
#' as "Contains Ofgem data licensed under the Open Government Licence v3.0".
#'
#' @section Options:
#' * `readofgem.cache_dir`: cache directory. Defaults to
#'   `tools::R_user_dir("readofgem", "cache")`.
#' * `readofgem.cache_max_age`: hours before a cached file is fetched
#'   again (default 24).
#' * `readofgem.delay`: minimum seconds between requests to Ofgem
#'   (default 0.5).
#'
#' @keywords internal
"_PACKAGE"
