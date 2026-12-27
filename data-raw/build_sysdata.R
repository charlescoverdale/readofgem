# Build R/sysdata.rda: the bundled tables behind ofgem_rfpr(), ofgem_riio(),
# ofgem_companies() and ofgem_sources().
#
# Run from the package root: source("data-raw/build_sysdata.R"). Needs
# readxl and an internet connection: it downloads the RFPR workbooks, unless
# the environment variable READOFGEM_RFPR_DIR names a folder that holds them.
#
# Inputs:
#   data-raw/rfpr.R               parser for the RFPR supporting data files
#   data-raw/riio.csv             allowed cost of capital, one row per value,
#                                 each with its source document and table
#   data-raw/sources_riio.csv     the documents behind riio.csv
#   data-raw/companies.csv        licensees and owners
#   data-raw/sources_companies.csv  the pages behind companies.csv
#
# Outputs:
#   R/sysdata.rda
#   data-raw/rfpr_checks.csv      extracted values checked against the
#                                 workbooks' own presentation tabs

source("data-raw/rfpr.R")

read_csv <- function(path) {
  # All columns as text: company numbers keep their leading zeros.
  d <- utils::read.csv(path, stringsAsFactors = FALSE, na.strings = "",
                       encoding = "UTF-8", colClasses = "character")
  for (j in names(d)) if (is.character(d[[j]])) d[[j]] <- enc2utf8(d[[j]])
  d
}

# RFPR -------------------------------------------------------------------

b <- build_rfpr(Sys.getenv("READOFGEM_RFPR_DIR", file.path(tempdir(), "readofgem-rfpr")))
ofgem_rfpr_data <- b$rfpr
utils::write.csv(b$checks, "data-raw/rfpr_checks.csv", row.names = FALSE)
# Three checks fail, and each has been looked into: the two Cadent totals for
# 2023-24, because the summary tab counts one component twice (see
# rore_copies()), and NGED's equity RAV for 2023-24, where Ofgem's summary
# sheet (3,642) differs from the mean of its own yearly figures (3,659).
cat("RFPR checks passed:", sum(b$checks$ok, na.rm = TRUE), "of", nrow(b$checks), "\n")

rfpr_sources <- data.frame(
  source_id = b$files$source_id,
  dataset = "rfpr",
  title = paste("RIIO-2 Regulatory Financial Performance Reporting: supporting data file",
                b$files$report),
  publisher = "Ofgem",
  url = b$files$url,
  page_url = b$files$page,
  file = b$files$file,
  location = paste("Licensee and sector backup sheets and RAV-Gearing;",
                   "each row of ofgem_rfpr() gives its sheet and cell"),
  published = c("2025-02-14", "2026-02-13")[match(b$files$report, c("2023-24", "2024-25"))],
  retrieved = b$files$retrieved,
  sha256 = b$files$sha256,
  stringsAsFactors = FALSE
)

# RIIO cost of capital ---------------------------------------------------

ofgem_riio_data <- read_csv("data-raw/riio.csv")
ofgem_riio_data$appeal <- as.logical(ofgem_riio_data$appeal)
ofgem_riio_data$value <- as.numeric(ofgem_riio_data$value)
ofgem_riio_data$decision_date <- as.Date(ofgem_riio_data$decision_date)
riio_sources <- read_csv("data-raw/sources_riio.csv")
stopifnot(all(ofgem_riio_data$source_id %in% riio_sources$source_id))

# Companies --------------------------------------------------------------

ofgem_companies_data <- read_csv("data-raw/companies.csv")
ofgem_companies_data$source_date <- as.Date(ofgem_companies_data$source_date)
companies_sources <- read_csv("data-raw/sources_companies.csv")
stopifnot(all(ofgem_companies_data$source_id %in% companies_sources$source_id))

# Sources ----------------------------------------------------------------

ofgem_sources_data <- rbind(rfpr_sources, riio_sources, companies_sources)
stopifnot(!anyDuplicated(ofgem_sources_data$source_id))
ofgem_sources_data$published <- as.Date(ofgem_sources_data$published)
ofgem_sources_data$retrieved <- as.Date(ofgem_sources_data$retrieved)
for (d in list(ofgem_rfpr_data, ofgem_riio_data, ofgem_companies_data)) {
  stopifnot(all(d$source_id %in% ofgem_sources_data$source_id))
}

save(ofgem_rfpr_data, ofgem_riio_data, ofgem_companies_data, ofgem_sources_data,
     file = "R/sysdata.rda", compress = "xz", version = 2)
cat("R/sysdata.rda:", file.size("R/sysdata.rda"), "bytes\n")
