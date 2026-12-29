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
file and come from inside Ofgem's workbook:

| Check | Licensee | Presentation tab | Bundled |
|---|---|---|---|
| Operational RoRE, RIIO-2 period | Cadent | 0.043188 | 0.042892 |
| Total RoRE, RIIO-2 period | Cadent | 0.075953 | 0.075656 |
| Equity RAV (RAV-Gearing tab vs mean of yearly values) | NGED | 3,642.46 | 3,659.19 |

In the 2023-24 file the Cadent sheet repeats the Collaborative streetworks
ODI in an unlabelled row, and the UKPN sheet repeats Penalties and fines in
a row labelled "0". Each sheet's totals count the repeated item twice.
`rfpr.R` finds rows with no label whose values equal a labelled row in the
same RoRE block and leaves them out of the operational and total RoRE.
Ofgem's presentation tab does the same for UKPN and for Cadent's 2023-24
column (3.79% operational, 8.46% total), but its RIIO-2 period column for
Cadent keeps the repeated item, hence the first two differences. The 2024-25
file has no repeated rows and agrees in full.

That file leaves out the labels of two RoRE rows, SGN's H100 and LTS shareholder
contributions, on the sheets SGN and GD. `label_rows()` in `rfpr.R` takes each
label from the row of "RoRE input values" that gives the same figures when divided
by equity. The build stops if a row holds figures and no label can be found, or
if the components of any RoRE block do not add up to its totals.

## Ownership

`source_date` in `companies.csv` records the date each row's owners were
checked against the cited accounts or filings.
