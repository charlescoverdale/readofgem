# Build the RIIO-2 regulatory financial performance (RFPR) table.
#
# Source: Ofgem's RIIO-2 RFPR supporting data files, one per reporting
# year. The presentation tabs ("RoRE by licensee", "RoRE by sector") are
# driven by dropdowns (notional or actual gearing; cumulative to date or the
# full RIIO-2 period), so readxl sees only the cached view. The licensee
# backup sheets (Cadent, NGN, ..., UKPN, plus sector sheets GD, ET, ED and
# the NGGT sheet GT) hold every view in full: each year, cumulative to date
# and the RIIO-2 period, at notional and at actual gearing. This script
# reads those sheets, records the cell of every value, and checks the
# result against the cached presentation view.
#
# Run from the package root: source("data-raw/rfpr.R"). Needs readxl.

RFPR_FILES <- data.frame(
  source_id = c("rfpr_2023_24", "rfpr_2024_25"),
  report = c("2023-24", "2024-25"),
  url = c(
    "https://www.ofgem.gov.uk/sites/default/files/2025-02/RIIO-2-Regulatory-financial-performance-data-file-2023-24.xlsx",
    "https://www.ofgem.gov.uk/sites/default/files/2026-02/RIIO-2-Supporting-Data-File-RFPR-2024-25.xlsx"
  ),
  page = c(
    "https://www.ofgem.gov.uk/data/riio-2-regulatory-performance-data-2024",
    "https://www.ofgem.gov.uk/data/riio-2-regulatory-performance-data-2025"
  ),
  stringsAsFactors = FALSE
)

RFPR_SHEETS <- data.frame(
  sheet = c("GD", "Cadent", "NGN", "SGN", "WWU", "GT", "ET", "NGET", "SPT",
            "SHET", "ED", "ENWL", "NGED", "NPg", "SPEN", "SSE", "UKPN"),
  sector = c(rep("GD", 5), "GT", rep("ET", 4), rep("ED", 7)),
  licensee = c("Sector", "Cadent", "NGN", "SGN", "WWU", "NGGT", "Sector",
               "NGET", "SPT", "SHET", "Sector", "ENWL", "NGED", "NPg", "SPEN",
               "SSE", "UKPN"),
  stringsAsFactors = FALSE
)

col_letter <- function(j) {
  out <- character(length(j))
  for (k in seq_along(j)) {
    n <- j[k]
    s <- ""
    while (n > 0) {
      r <- (n - 1) %% 26
      s <- paste0(LETTERS[r + 1], s)
      n <- (n - 1) %/% 26
    }
    out[k] <- s
  }
  out
}

# The range starts at A1 because readxl otherwise starts at the first cell in
# use, and the row and column numbers would not be those of the workbook.
read_mat <- function(path, sheet) {
  x <- suppressMessages(readxl::read_excel(path, sheet = sheet, col_names = FALSE,
                                           range = cellranger::cell_limits(c(1L, 1L), c(NA, NA)),
                                           col_types = "text", .name_repair = "minimal"))
  m <- as.matrix(as.data.frame(x, stringsAsFactors = FALSE))
  dimnames(m) <- NULL
  m[is.na(m)] <- ""
  trimws(m)
}

squash <- function(x) trimws(gsub("[[:space:]]+", " ", x))

fy <- function(y) {
  y <- suppressWarnings(as.integer(y))
  sprintf("%d-%02d", y - 1L, y %% 100L)
}

unit_label <- function(u) {
  u <- squash(u)
  ifelse(u == "%", "ratio",
         ifelse(grepl("^\u00a3m", u),
                paste0("GBPm 20", sub("^\u00a3m\\s*([0-9]{2})/([0-9]{2}).*$", "\\1-\\2", u), " prices"),
                u))
}

# Give RoRE rows that hold figures but have no label the label of the row they
# are worked out from. In the 2024-25 file SGN's H100 and LTS shareholder
# contributions have none, there and in the gas distribution sector's sheet, and
# the totals include them. Each RoRE figure is a row of "RoRE input values" over
# the year's equity RAV, so the source row is the one whose yearly figures, over
# that RAV, are the same. A row that repeats a labelled one stays as it is: see
# rore_copies(). Any other row with figures and no label stops the build.
label_rows <- function(m, sheet) {
  lab <- squash(m[, 2])
  none <- lab %in% c("", "0")
  num <- function(i, cols) suppressWarnings(as.numeric(m[i, cols]))
  heads <- which(apply(m, 1, function(x) any(x == "RIIO-2 period") && any(grepl("^Cumulative to", x))))
  inputs <- which(startsWith(lab, "RoRE input values"))
  totex <- which(startsWith(lab, "Totex - "))[1]
  stopifnot(length(inputs) == 1)
  blocks <- c("^RoRE based on Notional Gearing" = "^NPV-neutral equity RAV based on notional",
              "^RoRE based on Actual Gearing" = "^Equity RAV based on actual")
  years <- which(grepl("^[0-9]{4}$", m[heads[1], ]))
  for (b in names(blocks)) {
    from <- grep(b, lab)[1]
    to <- which(lab == "RoRE - including financing and tax")
    to <- min(to[to > from])
    equity <- num(grep(blocks[[b]], lab)[1], years)
    named <- setdiff(seq.int(from + 1L, to), which(none))
    for (r in intersect(seq.int(from + 1L, to), which(none))) {
      v <- num(r, years)
      if (all(is.na(v) | v == 0)) next
      if (any(vapply(named, function(i) isTRUE(all.equal(num(i, years), v)), logical(1)))) next
      from_row <- Filter(function(i) isTRUE(all.equal(num(i, years) / equity, v, tolerance = 1e-9)),
                         setdiff(seq.int(inputs + 1L, totex - 1L), which(none)))
      if (length(from_row) != 1) stop("No label for ", sheet, " row ", r)
      m[r, 2] <- m[from_row, 2]
      message(sheet, " row ", r, " has no label: ", lab[from_row])
    }
  }
  other <- setdiff(seq.int(inputs, nrow(m)), heads)
  for (r in intersect(other, which(none))) {
    v <- num(r, years)
    if (any(!is.na(v) & v != 0)) stop("Figures without a label: ", sheet, " row ", r)
  }
  m
}

# Parse one licensee or sector backup sheet.
parse_backup <- function(m, sheet, report, source_id) {
  meta <- RFPR_SHEETS[RFPR_SHEETS$sheet == sheet, ]
  m <- label_rows(m, sheet)
  out <- list()
  table <- NA_character_
  gearing <- NA_character_
  area <- NA_character_
  ycols <- NULL
  last_unit <- ""
  block_start <- NA_integer_
  copies <- 0
  for (r in seq_len(nrow(m))) {
    lab <- squash(m[r, 2])
    # Year header rows hold "RIIO-2 period" and "Cumulative to YYYY".
    if (any(m[r, ] == "RIIO-2 period") && any(grepl("^Cumulative to", m[r, ]))) {
      yc <- which(grepl("^[0-9]{4}$", m[r, ]) | m[r, ] == "RIIO-2 period" |
                    grepl("^Cumulative to", m[r, ]))
      status <- tolower(m[r - 1, yc])
      lab_y <- m[r, yc]
      period <- ifelse(grepl("^[0-9]{4}$", lab_y), fy(lab_y),
                       ifelse(lab_y == "RIIO-2 period", "RIIO-2 period",
                              paste("Cumulative to", fy(sub("^Cumulative to ", "", lab_y)))))
      status <- ifelse(grepl("^[0-9]{4}$", lab_y), sub("s$", "", status),
                       ifelse(lab_y == "RIIO-2 period", "actual and forecast", "actual"))
      # Some totex tables head years to come with "Actuals": 2024-25 and 2025-26 for
      # transmission in the 2023-24 file, and 2025-26 for National Gas in the 2024-25
      # one. A year after the report's own is a forecast, as the other tables say.
      status[grepl("^[0-9]{4}-", period) & period > report] <- "forecast"
      ycols <- data.frame(col = yc, period = period, status = status,
                          stringsAsFactors = FALSE)
      next
    }
    if (grepl("^RoRE based on Notional Gearing", lab)) {
      table <- "rore"; gearing <- "notional"; area <- NA_character_; last_unit <- ""
      block_start <- r; copies <- 0; next
    }
    if (grepl("^RoRE based on Actual Gearing", lab)) {
      table <- "rore"; gearing <- "actual"; area <- NA_character_; last_unit <- ""
      block_start <- r; copies <- 0; next
    }
    if (grepl("^RoRE input values", lab)) {
      table <- "rore_inputs"; gearing <- NA_character_; area <- NA_character_; last_unit <- ""; next
    }
    if (grepl("^Totex - ", lab)) {
      table <- "totex"; gearing <- NA_character_
      a <- sub("^Totex - ", "", lab)
      area <- if (meta$licensee == "Sector" || a %in% c(sheet, meta$licensee, "NGGT TO")) NA_character_ else a
      last_unit <- ""
      next
    }
    unit <- m[r, 3]
    if (is.na(table) || is.null(ycols) || !nzchar(lab)) next
    vals <- suppressWarnings(as.numeric(m[r, ycols$col]))
    if (all(is.na(vals))) next
    # In the 2023-24 file, the Cadent and UKPN sheets repeat one component
    # (an ODI, a penalty) in a row with no label or the label "0", and the
    # sheet's totals count it twice. The formula in the unlabelled row is that
    # of the labelled one, so it is a copy, and the totals here leave it out.
    # Ofgem's summary tab leaves out UKPN's copy but not Cadent's.
    if (identical(table, "rore") && lab %in% c("RoRE - Operational performance",
                                               "RoRE - including financing and tax")) {
      if (lab == "RoRE - Operational performance") {
        copies <- rore_copies(m, block_start, r, ycols$col)
      }
      vals <- vals - copies
    }
    # A few rows (for example total RoRE on some ED sheets) leave the unit
    # cell blank: they share the unit of the rows above them.
    if (nzchar(unit)) last_unit <- unit else unit <- last_unit
    if (!nzchar(unit)) next
    # The 2023-24 file labels SHET's totex rows "m 09/10". The label is a slip:
    # the 2024-25 file gives the same spending (602.4 in 2021-22, 531.6 in
    # 2022-23) as "m 18/19", the price base of every other RIIO-T2 row.
    if (sheet == "SHET" && report == "2023-24") unit <- sub("09/10", "18/19", unit, fixed = TRUE)
    out[[length(out) + 1]] <- data.frame(
      report = report, sector = meta$sector, licensee = meta$licensee,
      area = area, table = table, gearing = gearing, measure = lab,
      period = ycols$period, status = ycols$status, unit = unit_label(unit),
      value = vals, source_id = source_id, sheet = sheet,
      cell = paste0(col_letter(ycols$col), r), stringsAsFactors = FALSE)
  }
  do.call(rbind, out)
}

# Sum of the rows between `from` and `to` that have no label (or "0") and
# repeat the values of a labelled row in the same block.
rore_copies <- function(m, from, to, cols) {
  rows <- seq.int(from + 1L, to - 1L)
  labs <- vapply(rows, function(i) squash(m[i, 2]), character(1))
  vals <- lapply(rows, function(i) suppressWarnings(as.numeric(m[i, cols])))
  blank <- labs %in% c("", "0", NA)
  live <- vapply(vals, function(v) any(!is.na(v) & v != 0), logical(1))
  out <- 0
  for (i in which(blank & live)) {
    twin <- vapply(which(!blank), function(j) isTRUE(all.equal(vals[[i]], vals[[j]])),
                   logical(1))
    if (any(twin)) {
      v <- vals[[i]]
      v[is.na(v)] <- 0
      out <- out + v
      message("RoRE copy row ", i + from, " left out of the totals")
    }
  }
  out
}

# Parse the "RAV-Gearing" summary sheet.
parse_rav <- function(m, report, source_id, cum_label) {
  out <- list()
  hdr <- NULL
  for (r in seq_len(nrow(m))) {
    a <- squash(m[r, 2])
    if (a == "Industry") {
      hdr <- data.frame(col = which(nzchar(m[r, ]))[-1], name = m[r, which(nzchar(m[r, ]))[-1]],
                        stringsAsFactors = FALSE)
      next
    }
    if (is.null(hdr) || !nzchar(a) || grepl("^[0-9]\\.", a) || a %in% c("RAV1", "Gearing")) next
    vals <- suppressWarnings(as.numeric(m[r, hdr$col]))
    if (all(is.na(vals))) next
    lic <- sub(" \\(TO\\)$", "", hdr$name)
    lic[lic == "NGGT"] <- "NGGT"
    sector <- RFPR_SHEETS$sector[match(lic, RFPR_SHEETS$licensee)]
    is_sector_avg <- grepl("^Sector Average", a)
    period <- if (grepl("^Cumulative", a)) cum_label else "RIIO-2 period"
    unit <- if (grepl("gearing|Variance", a, ignore.case = TRUE)) "ratio" else NA_character_
    d <- data.frame(
      report = report, sector = sector, licensee = lic, area = NA_character_,
      table = "rav_gearing", gearing = NA_character_, measure = a, period = period,
      status = if (period == "RIIO-2 period") "actual and forecast" else "actual",
      unit = unit, value = vals, source_id = source_id, sheet = "RAV-Gearing",
      cell = paste0(col_letter(hdr$col), r), stringsAsFactors = FALSE)
    if (is_sector_avg) {
      # Sector averages sit under the first licensee column of each sector.
      d$sector <- c(GD = "GD", ET = "ET", GT = "GT", ED = "ED")[sector]
      d$licensee <- "Sector"
    }
    out[[length(out) + 1]] <- d[!is.na(d$value), ]
  }
  do.call(rbind, out)
}

build_rfpr <- function(dir = tempfile("rfpr_")) {
  dir.create(dir, showWarnings = FALSE, recursive = TRUE)
  all <- list()
  checks <- list()
  files <- RFPR_FILES
  files$sha256 <- NA_character_
  files$retrieved <- as.character(Sys.Date())
  for (i in seq_len(nrow(files))) {
    path <- file.path(dir, basename(files$url[i]))
    if (!file.exists(path)) utils::download.file(files$url[i], path, mode = "wb", quiet = TRUE)
    files$sha256[i] <- unname(tools::sha256sum(path))
    files$file[i] <- basename(files$url[i])
    sheets <- readxl::excel_sheets(path)
    rows <- lapply(RFPR_SHEETS$sheet, function(s) {
      parse_backup(read_mat(path, s), s, files$report[i], files$source_id[i])
    })
    d <- do.call(rbind, rows)
    yr <- as.integer(substr(files$report[i], 1, 4)) + 1L
    cum <- paste("Cumulative to", fy(yr))
    rav <- parse_rav(read_mat(path, "RAV-Gearing"), files$report[i], files$source_id[i], cum)
    # RAV values are in each sector's RFPR price base.
    rav$unit[is.na(rav$unit)] <- ifelse(rav$sector[is.na(rav$unit)] == "ED",
                                        "GBPm 2020-21 prices", "GBPm 2018-19 prices")
    all[[i]] <- rbind(d, rav)

    # Check: cached presentation view (notional gearing, RIIO-2 period).
    pres <- sheets[grepl("^RoRE (by licensee|position)", sheets)][1]
    pm <- read_mat(path, pres)
    hr <- which(pm[, 2] == "RoRE based on Notional Gearing")[1]
    lic_cols <- which(nzchar(pm[hr, ]))[-1]
    lic_cols <- lic_cols[lic_cols < 20]
    lic <- sub(" \\(TO\\)$", "", pm[hr, lic_cols])
    want <- c("Operational RoRE" = "RoRE - Operational performance",
              "Total RoRE" = "RoRE - including financing and tax")
    for (k in names(want)) {
      pr <- which(startsWith(squash(pm[, 2]), k))[1]
      shown <- suppressWarnings(as.numeric(pm[pr, lic_cols]))
      ours <- vapply(lic, function(l) {
        v <- d$value[d$licensee == l & d$table == "rore" & d$gearing == "notional" &
                       d$period == "RIIO-2 period" & d$measure == want[[k]]]
        if (length(v)) v[1] else NA_real_
      }, numeric(1))
      checks[[length(checks) + 1]] <- data.frame(
        report = files$report[i], check = paste(pres, k, "vs backup", want[[k]]),
        licensee = lic, shown = shown, extracted = ours,
        ok = abs(shown - ours) < 1e-9, stringsAsFactors = FALSE)
    }
    # Check: % totex out(under)performance on the totex tab vs backup.
    tm <- read_mat(path, sheets[grepl("totex performance", sheets, ignore.case = TRUE)][1])
    for (r in which(grepl("^% Totex", tm[, 2]))) {
      hrow <- max(which(tm[seq_len(r), 2] == "RIIO-2 period"))
      cols <- which(nzchar(tm[hrow, ]))[-1]
      nm <- sub(" \\(TO\\)$", "", tm[hrow, cols])
      keep <- !grepl("^Total", nm)
      shown <- suppressWarnings(as.numeric(tm[r, cols[keep]]))
      ours <- vapply(nm[keep], function(l) {
        v <- d$value[d$licensee == l & d$table == "totex" & is.na(d$area) &
                       d$period == "RIIO-2 period" & grepl("^% Totex", d$measure)]
        if (length(v)) v[1] else NA_real_
      }, numeric(1))
      checks[[length(checks) + 1]] <- data.frame(
        report = files$report[i], check = "Totex tab % out(under)performance vs backup",
        licensee = nm[keep], shown = shown, extracted = ours,
        ok = abs(shown - ours) < 1e-9, stringsAsFactors = FALSE)
    }
    # Check: RAV-Gearing equity element = mean of yearly notional equity RAV.
    eq <- d[d$table == "rore_inputs" & grepl("^NPV-neutral equity (RAV based on notional|element of RAV)", d$measure) &
              grepl("^[0-9]{4}-", d$period), ]
    m_eq <- tapply(eq$value, eq$licensee, mean)
    rv <- rav[rav$measure == "NPV-neutral equity element of RAV", ]
    # Check: the components of each RoRE block add up to its totals. A figure
    # that was left out would show here.
    rore <- d[d$table == "rore" & d$measure != "0" & !is.na(d$value), ]
    sums <- vapply(split(rore, paste(rore$sheet, rore$gearing, rore$period)), rore_gap, numeric(1))
    if (max(sums) > 1e-9) stop("RoRE components do not add up: ", names(which.max(sums)))
    checks[[length(checks) + 1]] <- data.frame(
      report = files$report[i], check = "RAV-Gearing equity element vs mean yearly notional equity RAV",
      licensee = rv$licensee, shown = rv$value, extracted = as.numeric(m_eq[rv$licensee]),
      ok = abs(rv$value - as.numeric(m_eq[rv$licensee])) < 1e-6, stringsAsFactors = FALSE)
  }
  rfpr <- tidy_measures(do.call(rbind, all))
  rownames(rfpr) <- NULL
  list(rfpr = rfpr, checks = do.call(rbind, checks), files = files)
}

# How far the components of one RoRE block are from its two totals
rore_gap <- function(d) {
  value <- function(x) sum(d$value[x])
  total <- startsWith(d$measure, "RoRE - ")
  finance <- grepl("^(Debt|Tax) performance", d$measure)
  operational <- value(d$measure == "RoRE - Operational performance")
  max(abs(value(!total & !finance) - operational),
      abs(operational + value(finance) - value(d$measure == "RoRE - including financing and tax")))
}

# Harmonise measure labels across sheets and years: the 2024-25 file adds
# licence condition references ("- (SpC 4.2)") to ODI rows, and gas and
# electricity sheets capitalise the same ODI differently. Rows labelled "0"
# are empty template lines. Blank cells (for example cumulative equity RAV)
# are dropped.
tidy_measures <- function(d) {
  d <- d[d$measure != "0" & !is.na(d$value), ]
  d$measure <- squash(sub("\\s*-?\\s*\\(SpC [0-9.]+\\)$", "", d$measure))
  key <- tolower(d$measure)
  first <- d$measure[!duplicated(key)]
  names(first) <- key[!duplicated(key)]
  d$measure <- unname(first[key])
  d
}
