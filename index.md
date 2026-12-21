# readofgem

[![CRAN
status](https://www.r-pkg.org/badges/version/readofgem)](https://CRAN.R-project.org/package=readofgem)
[![R-CMD-check](https://github.com/charlescoverdale/readofgem/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/charlescoverdale/readofgem/actions/workflows/R-CMD-check.yaml)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

Tidy data from [Ofgem](https://www.ofgem.gov.uk), the energy regulator
for Great Britain: the energy price cap and the costs behind it, the
charts on the Ofgem data portal, the domestic debt and arrears
indicators, and the financial performance and allowed returns of the gas
and electricity networks.

Ofgem has no data API. Its price cap is published as a workbook that is
renamed with every release, the data portal draws its charts from a
third-party service, and network company performance sits in
dropdown-driven spreadsheets that show one view at a time. This package
finds the current files, reads them, and returns plain data frames.

## Installation

``` r

install.packages("readofgem")

# Development version
# install.packages("remotes")
remotes::install_github("charlescoverdale/readofgem")
```

Reading the price cap workbook needs
[readxl](https://readxl.tidyverse.org) (`install.packages("readxl")`).

## Example

``` r

library(readofgem)

# Annual dual fuel bill under the cap, typical consumption, direct debit
ofgem_bill(period = c("2025-01-01", "latest"))[, c("period", "total_gbp")]
#>                      period total_gbp
#> 1 January 2025 - March 2025  1561.489
#> 2 January 2027 - March 2027  2166.359

# Unit rates and standing charges by region, payment method and fuel
cap <- ofgem_price_cap()

# Any chart on the data portal, for example monthly gas demand and supply
gas <- ofgem_indicator("sWt-9ss37")

# Return on regulatory equity over RIIO-2 at notional gearing
rore <- ofgem_rfpr(table = "rore")
rore[rore$gearing == "notional" & rore$period == "RIIO-2 period" &
       rore$measure == "RoRE - including financing and tax",
     c("sector", "licensee", "value")]

# Allowed cost of equity, RIIO-1 to RIIO-3
ofgem_riio(parameter = "cost_of_equity")
```

## Functions

| Function | What it returns | Source |
|----|----|----|
| [`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md) | Cap levels from January 2019 by region, payment method and fuel, with standing charges, unit rates and VAT; or the GB average cost stack (`table = "components"`) | Live: the latest Annex 9 workbook |
| [`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md) | Annual bill for any consumption, region, payment method and cap period | Computed from [`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md) |
| [`ofgem_indicators()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicators.md) | Catalogue of the data portal’s charts, filterable by sector, fuel, programme and scheme | Live: data portal listing |
| [`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md) | The data behind one portal chart, with dates parsed | Live: the chart’s everviz definition |
| [`ofgem_debt()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_debt.md) | Domestic debt and arrears indicators | Live: debt and arrears page |
| [`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md) | RIIO-2 RoRE, its components and inputs, totex performance, RAV and gearing by licensee, every view of the 2023-24 and 2024-25 reports | Bundled |
| [`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md) | Allowed cost of equity, cost of debt, WACC and notional gearing, RIIO-1 to RIIO-3, with CMA appeal outcomes | Bundled |
| [`ofgem_companies()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_companies.md) | Network licensees, Companies House numbers and owners | Bundled |
| [`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md) | Provenance for every bundled value: URL, file, location, retrieval date, checksum | Bundled |
| [`ofgem_cache_info()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_cache_info.md), [`ofgem_clear_cache()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_clear_cache.md) | Inspect or clear downloaded files |  |

## Notes on the data

**Price cap.** Levels are GBP per customer per year excluding VAT, at
nil consumption (the standing charge) and at Ofgem’s benchmark
consumption. Unit rates are derived from the two, using the benchmark
that applied in each period (it changed in January and July 2026). The
calculation reproduces Ofgem’s published unit rates and standing
charges, and
[`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md)
at benchmark consumption matches the dual fuel totals in Ofgem’s cost
stack for every period and payment method. The cap is a maximum: from
October 2022 to June 2023 most households paid the lower Energy Price
Guarantee.

**RIIO-2 financial performance.** Ofgem’s RFPR workbooks show one view
at a time.
[`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md)
is read from the licensee backup sheets behind those views, so it holds
every year, cumulative and full-period figure at notional and actual
gearing, each with its sheet and cell. The extracted values were checked
against the workbooks’ own presentation tabs: 109 of 112 checks agree
exactly. The three that do not are in the 2023-24 file, where Ofgem’s
summary tabs differ slightly from its backup sheets (UKPN RoRE by less
than 0.01 percentage points; NGED equity RAV by 0.5%); the backup sheet
values are kept.

**Allowed returns.** Each value in
[`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md)
was read from the Ofgem or CMA document named in its `source_ref`.
RIIO-1 values are real RPI; RIIO-2 and RIIO-3 are real CPIH, with RIIO-3
cost of debt and WACC also given on Ofgem’s semi-nominal and nominal
bases. RIIO-3 values are those of the corrected Finance Annex (February
2026).

**Ownership** changes.
[`ofgem_companies()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_companies.md)
records the date each owner was checked; UK Power Networks, for example,
passed to ENGIE in May 2026.

## Licence and attribution

The package code is MIT licensed. The data are Ofgem’s, published under
the [Open Government Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
Attribute them as “Contains Ofgem data licensed under the Open
Government Licence v3.0”. Ofgem states that its retail and wholesale
market indicators are not intended for commercial use. Ownership details
in
[`ofgem_companies()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_companies.md)
come from company accounts and filings, cited row by row. This package
is not affiliated with or endorsed by Ofgem.

## Related packages

[aemo](https://github.com/charlescoverdale/aemo) (Australian electricity
market data),
[carbondata](https://github.com/charlescoverdale/carbondata) (carbon
markets), [greenbook](https://github.com/charlescoverdale/greenbook) (HM
Treasury Green Book appraisal).
