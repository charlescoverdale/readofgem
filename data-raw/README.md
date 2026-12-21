# Bundled data

`R/sysdata.rda` holds the four bundled tables. Rebuild it from the package
root with:

```r
source("data-raw/build_sysdata.R")
```

The script downloads the two RIIO-2 RFPR workbooks (it needs readxl and an
internet connection), parses them with `rfpr.R`, reads the curated CSVs in
this folder, and checks that every value has a source.

| File | Contents |
|---|---|
| `rfpr.R` | Parser for Ofgem's RFPR supporting data files |
| `riio.csv` | Allowed cost of capital, one row per value, with the document, table and page it was read from |
| `companies.csv` | Network licensees, Companies House numbers and owners |
| `sources_riio.csv`, `sources_companies.csv` | The documents behind the two CSVs, with SHA-256 checksums where a file was downloaded |
| `rfpr_checks.csv` | Extracted RFPR values checked against the workbooks' presentation tabs |

## RFPR checks

The workbooks' presentation tabs show one view (notional gearing, RIIO-2
period). Each value in that view is compared with the value extracted from
the backup sheets, as is the totex tab and the RAV-Gearing summary. 109 of
112 checks agree exactly. The three differences are all in the 2023-24
file and are differences inside Ofgem's workbook:

| Check | Licensee | Presentation tab | Backup sheet |
|---|---|---|---|
| Operational RoRE, RIIO-2 period | UKPN | 0.078744 | 0.078675 |
| Total RoRE, RIIO-2 period | UKPN | 0.099045 | 0.098977 |
| Equity RAV (RAV-Gearing tab vs mean of yearly values) | NGED | 3,642.46 | 3,659.19 |

Both UKPN figures round to the same one-decimal percentage. The bundled
table keeps the backup sheet values. The 2024-25 file agrees in full.

## Ownership

Owners change. Re-check `companies.csv` against the cited accounts before
each release; `source_date` records when each row was last checked.
