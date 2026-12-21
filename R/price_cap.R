# Energy price cap (default tariff cap)

#' @noRd
OFGEM_PRICE_CAP_PAGE <- paste0(
  "https://www.ofgem.gov.uk/energy-regulation/domestic-and-non-domestic/",
  "energy-pricing-rules/energy-price-cap/energy-price-cap-default-tariff-levels"
)

#' Benchmark annual consumption levels (kWh) in standard licence
#' condition 28AD, at which Ofgem states the benchmark maximum charge, by
#' the first cap period they apply to. Ofgem revised them from January 2026
#' and again from July 2026 to match typical domestic consumption. Sheet 1c
#' of Annex 9 records revisions; these values are the fallback.
#' @noRd
OFGEM_BENCHMARK_KWH <- data.frame(
  from = as.Date(c("2019-01-01", "2026-01-01", "2026-07-01")),
  ElecSingle = c(3100, 2700, 2500),
  ElecMulti = c(4200, 3900, 3400),
  Gas = c(12000, 11500, 9500)
)

#' @noRd
OFGEM_REGIONS <- c("North West", "Northern", "Yorkshire", "Northern Scotland",
                   "Southern", "Southern Scotland",
                   "Merseyside and Northern Wales", "London", "South East",
                   "Eastern", "East Midlands", "Midlands", "South Western",
                   "Southern Wales")

#' Annex 9 abbreviates three region names. Use the names on Ofgem's
#' "standing charges and unit rates by region" page instead, and accept the
#' workbook's spellings and common variants as input (see ofgem_bill()).
#' @noRd
OFGEM_REGION_FIX <- c("N Wales and Mersey" = "Merseyside and Northern Wales",
                      "Southern Western" = "South Western",
                      "South Wales" = "Southern Wales")
OFGEM_REGION_ALIASES <- c("n wales and mersey" = "merseyside and northern wales",
                          "north wales and mersey" = "merseyside and northern wales",
                          "north wales" = "merseyside and northern wales",
                          "merseyside" = "merseyside and northern wales",
                          "southern western" = "south western",
                          "south west" = "south western",
                          "south wales" = "southern wales",
                          "gb" = "gb average", "great britain" = "gb average")

#' @noRd
ofgem_fix_region <- function(x) {
  x <- trimws(x)
  hit <- x %in% names(OFGEM_REGION_FIX)
  x[hit] <- unname(OFGEM_REGION_FIX[x[hit]])
  x
}

#' Cost stack codes used in Annex 9, with labels and groups.
#' @noRd
OFGEM_CAP_COMPONENTS <- data.frame(
  code = c("DF", "CM", "AA", "PC", "NC", "OC", "SMNCC", "IC", "PAAC", "PAP",
           "CO", "DRC", "EBIT", "HAP", "Levelisation", "Total",
           "Total_inc_VAT"),
  component = c("Direct fuel (wholesale energy)", "Capacity market",
                "Adjustment allowance", "Policy costs", "Network costs",
                "Operating costs", "Smart metering net cost change",
                "Industry charges",
                "Payment method adjustment: additional cost",
                "Payment method adjustment: percentage",
                "Core operating costs", "Debt-related costs",
                "Earnings before interest and tax (EBIT)",
                "Headroom allowance", "Levelisation allowance",
                "Total excluding VAT", "Total including VAT"),
  group = c("wholesale", "wholesale", "adjustment", "policy", "network",
            "operating", "smart", "operating", "payment", "payment",
            "operating", "operating", "ebit", "headroom", "levelisation",
            "total", "total"),
  stringsAsFactors = FALSE
)

#' Regex for a cap period label such as "January 2019 - March 2019" or
#' "Jul 2023 - Sept 2023".
#' @noRd
OFGEM_PERIOD_RX <- paste0(
  "^\\s*([A-Za-z]{3,9})\\.?\\s*([0-9]{4})\\s*[-\u2013\u2014]+\\s*",
  "([A-Za-z]{3,9})\\.?\\s*([0-9]{4})\\s*$"
)

#' Parse cap period labels into start and end dates.
#' @noRd
ofgem_parse_period <- function(x) {
  m <- regmatches(x, regexec(OFGEM_PERIOD_RX, x, perl = TRUE))
  mon <- function(s) match(tolower(substr(s, 1L, 3L)), tolower(month.abb))
  out <- lapply(m, function(r) {
    if (length(r) < 5L) return(c(NA_real_, NA_real_))
    m1 <- mon(r[2L]); y1 <- as.integer(r[3L])
    m2 <- mon(r[4L]); y2 <- as.integer(r[5L])
    if (is.na(m1) || is.na(m2)) return(c(NA_real_, NA_real_))
    start <- as.Date(sprintf("%04d-%02d-01", y1, m1))
    end_first <- as.Date(sprintf("%04d-%02d-01", y2, m2))
    end <- seq(end_first, by = "month", length.out = 2L)[2L] - 1L
    c(as.numeric(start), as.numeric(end))
  })
  start <- as.Date(vapply(out, `[`, numeric(1L), 1L), origin = "1970-01-01")
  end <- as.Date(vapply(out, `[`, numeric(1L), 2L), origin = "1970-01-01")
  label <- ifelse(is.na(start), NA_character_,
                  paste(format(start, "%B %Y"), "-", format(end, "%B %Y")))
  data.frame(period = label, start = start, end = end, stringsAsFactors = FALSE)
}

#' List spreadsheet links on the price cap page.
#' @noRd
ofgem_price_cap_files <- function(refresh = FALSE) {
  page <- ofgem_fetch(OFGEM_PRICE_CAP_PAGE, refresh = refresh, ext = "html",
                      what = "the price cap page")
  html <- ofgem_read_text(page)
  hrefs <- regmatches(html, gregexpr("href=\"[^\"]+\\.(xlsx|xlsm|xls)\"", html,
                                     perl = TRUE, ignore.case = TRUE))[[1L]]
  hrefs <- unique(ofgem_html_unescape(gsub("^href=\"|\"$", "", hrefs)))
  if (length(hrefs) == 0L) {
    cli::cli_abort(c(
      "Found no spreadsheet links on Ofgem's price cap page.",
      "i" = "The page layout may have changed: {.url {OFGEM_PRICE_CAP_PAGE}}"
    ), call = NULL)
  }
  decoded <- ofgem_url_decode(hrefs)
  data.frame(
    url = ofgem_abs_url(hrefs),
    file = basename(decoded),
    folder = ofgem_capture(decoded, "/files/([0-9]{4}-[0-9]{2})/"),
    stringsAsFactors = FALSE
  )
}

#' Rank Annex 9 workbooks, newest first. File names drift (version
#' suffixes, case, spaces, "(Annex 9)" at the end), so match on patterns.
#' @noRd
ofgem_annex9_candidates <- function(files) {
  lc <- tolower(files$file)
  is9 <- grepl("annex[^a-z0-9]*9([^0-9]|$)", lc) |
    (grepl("levelis", lc) & grepl("cap", lc) & !grepl("annex[^a-z0-9]*[0-8]([^0-9]|$)", lc))
  cand <- files[is9, , drop = FALSE]
  if (nrow(cand) == 0L) {
    cli::cli_abort(c(
      "Found no Annex 9 workbook on Ofgem's price cap page.",
      "i" = "The file naming may have changed: {.url {OFGEM_PRICE_CAP_PAGE}}"
    ), call = NULL)
  }
  ver <- regmatches(tolower(cand$file), regexec("v([0-9]+)\\.([0-9]+)", tolower(cand$file)))
  cand$version <- vapply(ver, function(v) {
    if (length(v) == 3L) as.numeric(v[2L]) * 1000 + as.numeric(v[3L]) else -1
  }, numeric(1L))
  folder <- ifelse(is.na(cand$folder), "0000-00", cand$folder)
  cand[order(folder, cand$version, decreasing = TRUE), , drop = FALSE]
}

#' Read one sheet as a character matrix.
#' @noRd
ofgem_read_sheet <- function(path, sheet) {
  x <- suppressMessages(readxl::read_excel(path, sheet = sheet, col_names = FALSE,
                                           col_types = "text",
                                           .name_repair = "minimal"))
  m <- as.matrix(as.data.frame(x, stringsAsFactors = FALSE))
  dimnames(m) <- NULL
  m
}

#' Parse a "2a/2b/2c Historical" sheet: levels by region and period.
#' @noRd
ofgem_parse_cap_levels <- function(m, payment_method) {
  m[is.na(m)] <- ""
  is_per <- matrix(grepl(OFGEM_PERIOD_RX, m, perl = TRUE), nrow(m))
  key_rx <- "^(ElecSingle|ElecMulti|Gas)_[A-Za-z]+_(Nil|Benchmark)_.+$"
  is_key <- matrix(grepl(key_rx, m), nrow(m))
  if (!any(is_per) || !any(is_key)) return(NULL)
  hdr <- which.max(rowSums(is_per))
  kc <- which.max(colSums(is_key))
  rows <- which(is_key[, kc])
  pcols <- which(is_per[hdr, ])
  per <- ofgem_parse_period(m[hdr, pcols])
  keys <- m[rows, kc]
  parts <- strsplit(keys, "_", fixed = TRUE)
  fuel_code <- vapply(parts, `[`, character(1L), 1L)
  cons <- vapply(parts, `[`, character(1L), 3L)
  region <- vapply(parts, function(p) paste(p[-(1:3)], collapse = "_"), character(1L))
  vals <- m[rows, pcols, drop = FALSE]
  out <- data.frame(
    period = rep(per$period, each = length(rows)),
    start = rep(per$start, each = length(rows)),
    end = rep(per$end, each = length(rows)),
    fuel_code = rep(fuel_code, times = length(pcols)),
    consumption = rep(tolower(cons), times = length(pcols)),
    region = ofgem_fix_region(rep(region, times = length(pcols))),
    value = ofgem_as_number(as.vector(vals)),
    stringsAsFactors = FALSE
  )
  out <- out[!is.na(out$value) & !is.na(out$start), , drop = FALSE]
  out$payment_method <- rep(payment_method, nrow(out))
  out
}

#' Parse "1b Historical level tables": GB average cost stack.
#' @noRd
ofgem_parse_cap_components <- function(m) {
  m[is.na(m)] <- ""
  m <- trimws(m)
  pay_lab <- c("other payment method" = "other", "standard credit" = "standard_credit",
               "ppm" = "prepayment", "prepayment" = "prepayment")
  fuel_rx <- "^(Electricity: Single-Rate|Electricity: Multi-Register|Gas$|Dual fuel)"
  cons_rx <- "^(Nil|Typical|Benchmark) consumption"
  out <- list()
  pay <- NA_character_
  starts <- integer(0L)
  for (r in seq_len(nrow(m))) {
    lab <- tolower(m[r, 1L])
    if (lab %in% names(pay_lab)) {
      pay <- pay_lab[[lab]]
      next
    }
    fcells <- grepl(fuel_rx, m[r, ], ignore.case = TRUE)
    if (any(fcells)) {
      starts <- which(fcells)
      fuels <- m[r, starts]
      next
    }
    if (!grepl(cons_rx, m[r, 1L], ignore.case = TRUE) || length(starts) == 0L) next
    cons <- if (grepl("^nil", lab)) "nil" else "benchmark"
    ends <- c(starts[-1L] - 1L, ncol(m))
    # Component rows run until the first blank code in column 1.
    rr <- r + 1L
    while (rr <= nrow(m) && nzchar(m[rr, 1L]) &&
           !grepl(cons_rx, m[rr, 1L], ignore.case = TRUE) &&
           !tolower(m[rr, 1L]) %in% names(pay_lab)) {
      rr <- rr + 1L
    }
    crow <- seq.int(r + 1L, length.out = rr - r - 1L)
    if (length(crow) == 0L) next
    for (b in seq_along(starts)) {
      cols <- seq.int(starts[b] + 1L, ends[b])
      cols <- cols[grepl(OFGEM_PERIOD_RX, m[r, cols], perl = TRUE)]
      if (length(cols) == 0L) next
      per <- ofgem_parse_period(m[r, cols])
      codes <- m[crow, starts[b]]
      codes <- ifelse(grepl("^Total.*inc.*VAT", codes, ignore.case = TRUE), "Total_inc_VAT",
                      ifelse(grepl("^Total", codes, ignore.case = TRUE), "Total", codes))
      vals <- m[crow, cols, drop = FALSE]
      f <- fuels[b]
      out[[length(out) + 1L]] <- data.frame(
        period = rep(per$period, each = length(crow)),
        start = rep(per$start, each = length(crow)),
        end = rep(per$end, each = length(crow)),
        payment_method = pay,
        fuel = if (grepl("^Electricity", f, ignore.case = TRUE)) "electricity"
               else if (grepl("^Gas", f, ignore.case = TRUE)) "gas" else "dual_fuel",
        metering = if (grepl("Single-Rate", f, ignore.case = TRUE)) "single_rate"
                   else if (grepl("Multi-Register", f, ignore.case = TRUE)) "multi_register"
                   else NA_character_,
        consumption = cons,
        component_code = rep(codes, times = length(cols)),
        value_gbp = ofgem_as_number(as.vector(vals)),
        stringsAsFactors = FALSE
      )
    }
  }
  out <- ofgem_rbind(out)
  if (is.null(out)) return(NULL)
  out <- out[!is.na(out$value_gbp) & !is.na(out$start), , drop = FALSE]
  idx <- match(out$component_code, OFGEM_CAP_COMPONENTS$code)
  out$component <- ifelse(is.na(idx), out$component_code, OFGEM_CAP_COMPONENTS$component[idx])
  out$group <- ifelse(is.na(idx), "other", OFGEM_CAP_COMPONENTS$group[idx])
  out$indicative <- out$start < as.Date("2019-01-01")
  out[, c("period", "start", "end", "indicative", "payment_method", "fuel",
          "metering", "consumption", "component_code", "component", "group",
          "value_gbp")]
}

#' VAT rate by fuel and period, from the ratio of the totals in 1b.
#' @noRd
ofgem_cap_vat <- function(components) {
  x <- components[components$payment_method == "other" &
                    components$consumption == "benchmark" &
                    components$fuel %in% c("electricity", "gas") &
                    (is.na(components$metering) | components$metering == "single_rate") &
                    components$component_code %in% c("Total", "Total_inc_VAT"), ]
  ex <- x[x$component_code == "Total", c("start", "end", "fuel", "value_gbp")]
  inc <- x[x$component_code == "Total_inc_VAT", c("start", "fuel", "value_gbp")]
  v <- merge(ex, inc, by = c("start", "fuel"), suffixes = c("_ex", "_inc"))
  v$vat_rate <- round(v$value_gbp_inc / v$value_gbp_ex - 1, 4)
  v[, c("start", "end", "fuel", "vat_rate")]
}

#' Download and parse the latest Annex 9 workbook.
#' @noRd
ofgem_price_cap_read <- function(refresh = FALSE) {
  ofgem_need_readxl("ofgem_price_cap()")
  cand <- ofgem_annex9_candidates(ofgem_price_cap_files(refresh))
  errors <- character(0L)
  for (i in seq_len(min(3L, nrow(cand)))) {
    url <- cand$url[i]
    res <- tryCatch({
      path <- ofgem_fetch(url, refresh = refresh, what = "the Annex 9 workbook")
      ofgem_price_cap_parse(path)
    }, error = function(e) e)
    if (!inherits(res, "error")) {
      res$source <- url
      return(res)
    }
    errors <- c(errors, paste0(cand$file[i], ": ", conditionMessage(res)))
  }
  cli::cli_abort(c(
    "Could not read the price cap levels from Ofgem's Annex 9 workbook.",
    ofgem_bullets(errors, "x"),
    "i" = "The workbook layout may have changed: {.url {OFGEM_PRICE_CAP_PAGE}}"
  ), call = NULL)
}

#' Parse a downloaded Annex 9 workbook into levels and components.
#' @noRd
ofgem_price_cap_parse <- function(path) {
  sheets <- readxl::excel_sheets(path)
  lc <- tolower(sheets)
  s1b <- sheets[grepl("^1b|historical level tables", lc)][1L]
  pick <- function(rx) sheets[grepl(rx, lc)][1L]
  s_other <- pick("^2a|historical.*other")
  s_sc <- pick("^2b|historical.*_sc|historical.*standard")
  s_ppm <- pick("^2c|historical.*ppm|historical.*prepay")
  if (anyNA(c(s1b, s_other, s_sc, s_ppm))) {
    stop("expected sheets 1b, 2a, 2b and 2c were not found", call. = FALSE)
  }
  components <- ofgem_parse_cap_components(ofgem_read_sheet(path, s1b))
  lev <- ofgem_rbind(list(
    ofgem_parse_cap_levels(ofgem_read_sheet(path, s_other), "other"),
    ofgem_parse_cap_levels(ofgem_read_sheet(path, s_sc), "standard_credit"),
    ofgem_parse_cap_levels(ofgem_read_sheet(path, s_ppm), "prepayment")
  ))
  if (is.null(components) || is.null(lev)) {
    stop("no values found in the level tables", call. = FALSE)
  }
  s1c <- sheets[grepl("^1c|consumption adjusted", lc)][1L]
  bench <- if (is.na(s1c)) NULL else ofgem_parse_benchmark_kwh(ofgem_read_sheet(path, s1c))
  bench <- ofgem_merge_benchmark(bench)
  list(levels = ofgem_cap_levels_tidy(lev, components, bench), components = components,
       benchmark_kwh = bench)
}

#' Read revised benchmark consumption from sheet 1c. Headers look like
#' "Revised benchmark consumption (MWh) Jan 2026 - Jun 2026" and rows are
#' labelled by fuel; values are in MWh.
#' @noRd
ofgem_parse_benchmark_kwh <- function(m) {
  m[is.na(m)] <- ""
  is_hit <- matrix(grepl("revised benchmark consumption", m, ignore.case = TRUE), nrow(m))
  hit <- which(is_hit, arr.ind = TRUE)
  if (nrow(hit) == 0L) return(NULL)
  mon_rx <- "(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\\.?\\s+([0-9]{4})"
  out <- list()
  for (k in seq_len(nrow(hit))) {
    r <- hit[k, 1L]
    cc <- hit[k, 2L]
    mm <- regmatches(m[r, cc], regexec(mon_rx, m[r, cc], ignore.case = TRUE))[[1L]]
    if (length(mm) < 3L) next
    from <- as.Date(sprintf("%s-%02d-01", mm[3L],
                            match(tolower(substr(mm[2L], 1L, 3L)), tolower(month.abb))))
    lab <- tolower(m[, 1L])
    val <- function(rx) {
      i <- which(grepl(rx, lab))
      i <- i[i > r][1L]
      if (is.na(i)) NA_real_ else ofgem_as_number(m[i, cc]) * 1000
    }
    out[[length(out) + 1L]] <- data.frame(
      from = from, ElecSingle = val("single"), ElecMulti = val("multi"),
      Gas = val("^gas"))
  }
  out <- ofgem_rbind(out)
  if (is.null(out)) return(NULL)
  out[stats_complete(out), , drop = FALSE]
}

#' Combine parsed benchmark revisions with the fallback schedule.
#' @noRd
ofgem_merge_benchmark <- function(parsed) {
  base <- OFGEM_BENCHMARK_KWH
  if (!is.null(parsed) && nrow(parsed) > 0L) {
    base <- base[!base$from %in% parsed$from, , drop = FALSE]
    base <- rbind(base, parsed[, names(base)])
  }
  base <- base[order(base$from), , drop = FALSE]
  rownames(base) <- NULL
  base
}

#' Benchmark kWh for each row, by fuel code and period start.
#' @noRd
ofgem_benchmark_for <- function(fuel_code, start, bench) {
  i <- findInterval(as.numeric(start), as.numeric(bench$from))
  i[i == 0L] <- 1L
  vapply(seq_along(fuel_code), function(j) bench[[fuel_code[j]]][i[j]], numeric(1L))
}

#' Reshape long levels to one row per period, payment method, fuel and
#' region; add GB averages, standing charges, unit rates and VAT.
#' @noRd
ofgem_cap_levels_tidy <- function(lev, components, bench = OFGEM_BENCHMARK_KWH) {
  lev <- lev[lev$start >= as.Date("2019-01-01"), , drop = FALSE]
  key <- c("period", "start", "end", "payment_method", "fuel_code", "region")
  nil <- lev[lev$consumption == "nil", c(key, "value")]
  ben <- lev[lev$consumption == "benchmark", c(key, "value")]
  names(nil)[names(nil) == "value"] <- "nil_gbp"
  names(ben)[names(ben) == "value"] <- "benchmark_gbp"
  w <- merge(nil, ben, by = key)
  grp <- interaction(w$start, w$payment_method, w$fuel_code, drop = TRUE)
  first <- w[!duplicated(grp), , drop = FALSE]
  g1 <- grp[!duplicated(grp)]
  gb <- first
  gb$nil_gbp <- as.vector(tapply(w$nil_gbp, grp, mean)[as.character(g1)])
  gb$benchmark_gbp <- as.vector(tapply(w$benchmark_gbp, grp, mean)[as.character(g1)])
  gb$region <- "GB average"
  w <- rbind(w, gb[, names(w)])
  w$fuel <- ifelse(w$fuel_code == "Gas", "gas", "electricity")
  w$metering <- ifelse(w$fuel_code == "ElecSingle", "single_rate",
                       ifelse(w$fuel_code == "ElecMulti", "multi_register", NA_character_))
  w$benchmark_kwh <- ofgem_benchmark_for(w$fuel_code, w$start, bench)
  w$standing_charge_p_day <- w$nil_gbp / 365 * 100
  w$unit_rate_p_kwh <- (w$benchmark_gbp - w$nil_gbp) / w$benchmark_kwh * 100
  vat <- ofgem_cap_vat(components)
  w$vat_rate <- NA_real_
  for (f in c("electricity", "gas")) {
    v <- vat[vat$fuel == f, , drop = FALSE]
    i <- which(w$fuel == f)
    j <- vapply(w$start[i], function(s) {
      k <- which(v$start <= s & v$end >= s)
      if (length(k)) k[1L] else NA_integer_
    }, integer(1L))
    w$vat_rate[i] <- v$vat_rate[j]
  }
  w$region <- factor(w$region, levels = c(OFGEM_REGIONS, "GB average",
                                          setdiff(unique(w$region), c(OFGEM_REGIONS, "GB average"))))
  w$payment_method <- factor(w$payment_method,
                             levels = c("other", "standard_credit", "prepayment"))
  w <- w[order(w$start, w$payment_method, w$fuel_code, w$region), , drop = FALSE]
  w$region <- as.character(w$region)
  w$payment_method <- as.character(w$payment_method)
  out <- w[, c("period", "start", "end", "payment_method", "fuel", "metering",
               "region", "nil_gbp", "benchmark_gbp", "benchmark_kwh",
               "standing_charge_p_day", "unit_rate_p_kwh", "vat_rate")]
  rownames(out) <- NULL
  out
}

#' Energy price cap levels and cost stack
#'
#' Downloads the latest Annex 9 workbook ("Levelisation allowance
#' methodology and levelised cap levels") from Ofgem's price cap page and
#' returns the default tariff cap from January 2019 to the latest announced
#' period.
#'
#' Ofgem renames the workbook between releases, so the link is found by
#' pattern on the price cap page and the newest version is used. The
#' workbook is cached; see [ofgem_cache_info()].
#'
#' @section Levels:
#' `table = "levels"` reads sheets 2a to 2c, which give the cap for each
#' of the 14 charge restriction regions at nil consumption and at the
#' benchmark annual consumption in standard licence condition 28AD. The
#' benchmark was 3,100 kWh for single-rate electricity, 4,200 kWh for
#' multi-register electricity and 12,000 kWh for gas until December 2025;
#' Ofgem then aligned it with typical consumption (2,700, 3,900 and 11,500
#' kWh from January 2026; 2,500, 3,400 and 9,500 kWh from July 2026). The
#' revisions are read from sheet 1c of the workbook, so later changes are
#' picked up. The nil level is the annual standing charge; the unit rate is
#' the difference divided by the benchmark consumption. A "GB average" row is the simple mean of the 14 regions,
#' as Ofgem computes it. Levels exclude VAT; `vat_rate` gives the rate
#' Ofgem applied in each period (zero for electricity from October 2026 to
#' March 2027).
#'
#' From October 2022 to June 2023 most households paid the lower Energy
#' Price Guarantee rather than the cap.
#'
#' @section Components:
#' `table = "components"` reads sheet 1b, the GB average cost stack by
#' payment method and fuel at nil and benchmark consumption (Ofgem's
#' "typical consumption" rows in that sheet are at the benchmark
#' consumption of each period). Components are Ofgem's allowance codes: direct fuel and
#' capacity market (wholesale), policy, network, operating costs (from
#' July 2025 split into core operating costs, debt-related costs and
#' industry charges), smart metering, payment method adjustments, EBIT,
#' headroom and levelisation. The `group` column is a convenience grouping
#' added by this package. Periods before January 2019 are Ofgem's
#' indicative levels for dates before the cap applied and are flagged in
#' `indicative`.
#'
#' @param table `"levels"` (default) or `"components"`.
#' @param refresh If `TRUE`, download again even if a cached copy is fresh.
#' @return A data frame. For `"levels"`: `period`, `start`, `end`,
#'   `payment_method` (`"other"`, Ofgem's "Other Payment Method", mainly
#'   direct debit and the headline cap; `"standard_credit"`;
#'   `"prepayment"`), `fuel`, `metering`, `region`, `nil_gbp` and
#'   `benchmark_gbp` (GBP per customer per year, excluding VAT),
#'   `benchmark_kwh`, `standing_charge_p_day` and `unit_rate_p_kwh`
#'   (pence, excluding VAT) and `vat_rate`. For `"components"`: `period`,
#'   `start`, `end`, `indicative`, `payment_method`, `fuel` (including
#'   `"dual_fuel"`), `metering`, `consumption` (`"nil"` or `"benchmark"`),
#'   `component_code`, `component`, `group` and `value_gbp`. The source
#'   URL is stored in `attr(x, "source")`.
#' @family price cap
#' @export
#' @examples
#' \donttest{
#' op <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem"))
#' if (requireNamespace("readxl", quietly = TRUE)) {
#'   cap <- try(ofgem_price_cap())
#'   if (!inherits(cap, "try-error")) {
#'     head(cap[cap$region == "GB average" & cap$payment_method == "other", ])
#'   }
#' }
#' options(op)
#' }
ofgem_price_cap <- function(table = c("levels", "components"), refresh = FALSE) {
  table <- match.arg(table)
  res <- ofgem_price_cap_read(refresh = refresh)
  out <- res[[table]]
  attr(out, "source") <- res$source
  out
}
