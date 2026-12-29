# Annual bill under the price cap

#' Annual energy bill under the price cap
#'
#' Computes the annual bill a household would pay at the default tariff cap
#' for given consumption, region and payment method, in any cap period.
#' Each fuel's bill is the annual standing charge (the cap at nil
#' consumption) plus consumption times the unit rate, plus VAT at the rate
#' Ofgem applied in that period.
#'
#' The default consumption is Ofgem's typical domestic consumption values
#' from July 2026 (2,500 kWh electricity, 9,500 kWh gas). Ofgem's headline
#' figures from 2024 to June 2026 used 2,700 kWh and 11,500 kWh, and
#' earlier headlines used other values, so pass those to reproduce a
#' headline from that time. For multi-register (for example
#' Economy 7) electricity the unit rate is the average rate implied at the
#' multi-register benchmark consumption (4,200 kWh until December 2025), not
#' a day and night split.
#'
#' The result is the cap, which is a maximum on standard variable and other
#' default tariffs. It is not what households paid from October 2022 to June
#' 2023, when the government's Energy Price Guarantee held most bills below
#' it, nor for prepayment customers up to March 2024. A prepayment bill for
#' January to September 2019 comes with a warning: a different cap applied
#' to most prepayment customers then (see [ofgem_price_cap()]).
#'
#' @param elec_kwh Annual electricity use in kWh, or `NULL` for no
#'   electricity supply.
#' @param gas_kwh Annual gas use in kWh, or `NULL` for no gas supply (no
#'   gas standing charge).
#' @param region One or more charge restriction regions, or
#'   `"GB average"` (default). Case-insensitive; see the `region` column of
#'   [ofgem_price_cap()].
#' @param payment_method `"direct_debit"` (default; Ofgem's "Other Payment
#'   Method"), `"standard_credit"` or `"prepayment"`.
#' @param period `"latest"` (default), `"all"`, or a vector of period
#'   labels as in [ofgem_price_cap()], dates (each matched to the period
#'   containing it) and `"latest"`, in any mix. The latest period is the
#'   last one announced, which may not have begun.
#' @param metering `"single_rate"` (default) or `"multi_register"`.
#' @param vat If `TRUE` (default), include VAT.
#' @param data Optional levels table from `ofgem_price_cap()`, to avoid
#'   downloading again.
#' @return A data frame with one row per period and region: `period`,
#'   `start`, `end`, `indicative`, `region`, `payment_method`, `metering`,
#'   `elec_kwh`, `gas_kwh`, `electricity_gbp`, `gas_gbp`, `total_gbp` and
#'   `vat`.
#' @family price cap
#' @export
#' @examples
#' \donttest{
#' op <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem"))
#' if (requireNamespace("readxl", quietly = TRUE)) {
#'   bill <- try(ofgem_bill())
#'   if (!inherits(bill, "try-error")) print(bill)
#' }
#' options(op)
#' }
ofgem_bill <- function(elec_kwh = 2500, gas_kwh = 9500, region = "GB average",
                       payment_method = "direct_debit", period = "latest",
                       metering = "single_rate", vat = TRUE, data = NULL) {
  chk_kwh <- function(x, arg) {
    if (is.null(x)) return(invisible(NULL))
    if (!is.numeric(x) || length(x) != 1L || !is.finite(x) || x < 0) {
      cli::cli_abort("{.arg {arg}} must be a single non-negative number or {.code NULL}.",
                     call = NULL)
    }
  }
  chk_kwh(elec_kwh, "elec_kwh")
  chk_kwh(gas_kwh, "gas_kwh")
  if (is.null(elec_kwh) && is.null(gas_kwh)) {
    cli::cli_abort("At least one of {.arg elec_kwh} and {.arg gas_kwh} must be supplied.",
                   call = NULL)
  }
  ofgem_check_flag(vat, "vat")
  payment_method <- ofgem_one_of(
    payment_method, c("direct_debit", "standard_credit", "prepayment"), "payment_method",
    aliases = c("direct debit" = "direct_debit", dd = "direct_debit",
                other = "direct_debit", "other payment method" = "direct_debit",
                sc = "standard_credit", "standard credit" = "standard_credit",
                ppm = "prepayment")
  )
  metering <- ofgem_one_of(metering, c("single_rate", "multi_register"), "metering",
                              aliases = c("single rate" = "single_rate",
                                          "multi register" = "multi_register",
                                          economy7 = "multi_register",
                                          "economy 7" = "multi_register",
                                          e7 = "multi_register"))

  lev <- data %||% ofgem_price_cap("levels")
  need <- c("period", "start", "end", "indicative", "payment_method", "fuel",
            "metering", "region",
            "nil_gbp", "benchmark_gbp", "benchmark_kwh", "vat_rate")
  if (!is.data.frame(lev) || !all(need %in% names(lev))) {
    cli::cli_abort("{.arg data} must be the levels table from {.fn ofgem_price_cap}.",
                   call = NULL)
  }
  if (length(region) == 0L || length(period) == 0L) {
    cli::cli_abort("{.arg region} and {.arg period} must not be empty.", call = NULL)
  }
  region <- unique(ofgem_match_arg(region, unique(lev$region), "region",
                                   aliases = OFGEM_REGION_ALIASES))
  lev <- lev[lev$payment_method == payment_method & lev$region %in% region, , drop = FALSE]

  periods <- unique(lev[, c("period", "start", "end", "indicative")])
  periods <- periods[order(periods$start), , drop = FALSE]
  if (!(is.character(period) && length(period) == 1L && tolower(period) %in% "all")) {
    periods <- periods[ofgem_period_index(period, periods), , drop = FALSE]
  }
  if (any(periods$indicative)) {
    cli::cli_warn(c(
      "Nobody was charged under the prepayment level for {.val {periods$period[periods$indicative]}}.",
      "i" = "Most prepayment customers had a separate cap until 31 December 2020. The two agree from October 2019. See {.code ?ofgem_price_cap}."
    ), class = "readofgem_indicative")
  }

  fuel_bill <- function(rows, kwh) {
    if (is.null(kwh) || nrow(rows) == 0L) return(rep(0, nrow(rows)))
    unit <- (rows$benchmark_gbp - rows$nil_gbp) / rows$benchmark_kwh
    ex <- rows$nil_gbp + unit * kwh
    if (vat) ex * (1 + rows$vat_rate) else ex
  }

  grid <- merge(periods, data.frame(region = region, stringsAsFactors = FALSE), by = NULL)
  key <- function(d) paste(d$start, d$region)
  el <- lev[lev$fuel == "electricity" & lev$metering %in% metering, , drop = FALSE]
  gs <- lev[lev$fuel == "gas", , drop = FALSE]
  e <- el[match(key(grid), key(el)), , drop = FALSE]
  g <- gs[match(key(grid), key(gs)), , drop = FALSE]

  out <- grid
  out$payment_method <- payment_method
  out$metering <- metering
  out$elec_kwh <- elec_kwh %||% 0
  out$gas_kwh <- gas_kwh %||% 0
  out$electricity_gbp <- if (is.null(elec_kwh)) 0 else fuel_bill(e, elec_kwh)
  out$gas_gbp <- if (is.null(gas_kwh)) 0 else fuel_bill(g, gas_kwh)
  out$total_gbp <- out$electricity_gbp + out$gas_gbp
  out$vat <- vat
  out <- out[order(out$start, match(out$region, region)), c(
    "period", "start", "end", "indicative", "region", "payment_method", "metering", "elec_kwh",
    "gas_kwh", "electricity_gbp", "gas_gbp", "total_gbp", "vat")]
  rownames(out) <- NULL
  out
}

#' Map period inputs (labels or dates, mixed) to rows of a period table.
#' @noRd
ofgem_period_index <- function(period, periods) {
  if (inherits(period, c("Date", "POSIXt"))) period <- format(period, "%Y-%m-%d")
  period <- trimws(as.character(period))
  is_date <- grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", period)
  is_latest <- tolower(period) %in% "latest"
  idx <- rep(NA_integer_, length(period))
  idx[is_latest] <- nrow(periods)
  if (any(is_date)) {
    d <- as.Date(period[is_date], format = "%Y-%m-%d")
    idx[is_date] <- vapply(seq_along(d), function(j) {
      i <- which(periods$start <= d[j] & periods$end >= d[j])
      if (length(i)) i[1L] else NA_integer_
    }, integer(1L))
  }
  lab <- !is_date & !is_latest
  if (any(lab)) {
    p <- ofgem_parse_period(period[lab])
    idx[lab] <- match(paste(p$start, p$end), paste(periods$start, periods$end))
    # Cap periods were six months long until September 2022 and three since, so a
    # label of the wrong length is an easy mistake
    spans <- function(j) which(periods$start <= p$end[j] & periods$end >= p$start[j])
    wrong <- which(is.na(idx[lab]) & !is.na(p$start))
    wrong <- wrong[lengths(lapply(wrong, spans)) > 0]
    if (length(wrong)) {
      covers <- periods$period[unique(unlist(lapply(wrong, spans)))]
      cli::cli_abort(c(
        "{.val {period[lab][wrong]}} is not a cap period.",
        "i" = "{cli::qty(covers)}The cap period{?s} in that time: {.val {covers}}."
      ), call = NULL)
    }
  }
  if (anyNA(idx)) {
    cli::cli_abort(c(
      "No cap period matches {.val {period[is.na(idx)]}}.",
      "i" = "Use {.val latest}, a date between {.val {format(min(periods$start))}} and {.val {format(max(periods$end))}}, or a label such as {.val {periods$period[nrow(periods)]}}. For every period use {.val all} on its own."
    ), call = NULL)
  }
  unique(idx)
}
