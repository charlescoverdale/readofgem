# readofgem

[![CRAN
status](https://www.r-pkg.org/badges/version/readofgem)](https://CRAN.R-project.org/package=readofgem)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/readofgem)](https://cran.r-project.org/package=readofgem)
[![Total
Downloads](https://cranlogs.r-pkg.org/badges/grand-total/readofgem)](https://CRAN.R-project.org/package=readofgem)
[![R-CMD-check](https://github.com/charlescoverdale/readofgem/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/charlescoverdale/readofgem/actions/workflows/R-CMD-check.yaml)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

An R package for public data from [Ofgem](https://www.ofgem.gov.uk), the
energy regulator for Great Britain: the energy price cap and the costs
behind it, the charts on the Ofgem data portal, the domestic debt and
arrears indicators, and the financial performance, allowed returns and
ownership of the gas and electricity networks.

## What is Ofgem?

Ofgem (the Office of Gas and Electricity Markets) regulates the gas and
electricity markets in Great Britain. Two of its jobs generate most of
the numbers people ask about.

- **The energy price cap.** Since January 2019 Ofgem has capped the
  standing charges and unit rates that suppliers can charge households
  on standard variable tariffs. It sets the cap every quarter (every six
  months until October 2022) for each of 14 regions and three payment
  methods, and publishes the cost stack behind it: wholesale energy,
  network charges, policy costs, operating costs, margin and headroom.
- **Network price controls (RIIO).** The companies that own the gas and
  electricity networks are monopolies, so Ofgem sets their allowed
  revenue in multi-year price controls: RIIO-1 (2013 to 2021, 2015 to
  2023 for electricity distribution), RIIO-2 (2021 to 2026; 2023 to 2028
  for electricity distribution) and RIIO-3 (from April 2026 for
  transmission and gas distribution). Each control fixes an allowed
  return on capital. Each year Ofgem reports the return on regulatory
  equity (RoRE) that each company actually earned.

Ofgem also runs a data portal of around 190 charts on the retail and
wholesale markets, networks and social schemes, and publishes quarterly
indicators of household energy debt.

## Why does this package exist?

Ofgem publishes no data API. Every one of these datasets lives in a
different place:

- The price cap is a workbook (“Annex 9”) that is renamed and
  re-versioned with every quarterly announcement.
- The data portal’s charts are drawn by a third-party service (everviz)
  and the data sit inside each chart’s JavaScript.
- Network performance comes in spreadsheets driven by dropdowns, so a
  spreadsheet reader sees only whichever view was selected when the file
  was saved.

``` r

# Without this package
page <- readLines("https://www.ofgem.gov.uk/energy-regulation/domestic-and-non-domestic/...")
# ... find this quarter's Annex 9 link among dozens of files, download it,
#     find the sheets for each payment method, split keys like
#     "ElecSingle_Other_Benchmark_London", work out which benchmark
#     consumption applied in each period, derive unit rates, add VAT ...

# With this package
library(readofgem)
ofgem_bill(region = "London", period = "latest")
```

The package finds the current files, reads them, caches them and returns
plain data frames. Network performance is read from the sheets behind
the dropdowns, so every view is available at once, and every bundled
value carries its source.

## Installation

``` r

install.packages("readofgem")

# Or install the development version from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/readofgem")
```

Reading the price cap workbook needs
[readxl](https://readxl.tidyverse.org): `install.packages("readxl")`.

## Quick start

``` r

library(readofgem)

# Annual dual fuel bill under the cap: typical consumption (2,500 kWh
# electricity, 9,500 kWh gas), direct debit, GB average
ofgem_bill(period = c("2022-10-01", "2025-01-01", "latest"))[
  , c("period", "electricity_gbp", "gas_gbp", "total_gbp")]
#>                         period electricity_gbp   gas_gbp total_gbp
#> 1 October 2022 - December 2022       1466.3539 1505.9881  2972.342
#> 2    January 2025 - March 2025        843.9405  717.5489  1561.489
#> 3    January 2027 - March 2027       1017.1609 1149.1980  2166.359
```

October to December 2022 is the cap at its peak; most households paid
the lower Energy Price Guarantee that quarter.

## Examples

### Price cap: rates by region

``` r

cap <- ofgem_price_cap()
london <- cap[cap$region == "London" & cap$payment_method == "other" &
                cap$start == max(cap$start), ]
london[, c("fuel", "metering", "standing_charge_p_day", "unit_rate_p_kwh", "vat_rate")]
#>             fuel       metering standing_charge_p_day unit_rate_p_kwh vat_rate
#> 3383 electricity multi_register              42.51177        31.63206     0.00
#> 3398 electricity    single_rate              42.87820        33.07840     0.00
#> 3413         gas           <NA>              28.74749        10.60705     0.05
```

Rates are in pence excluding VAT; `vat_rate` is the rate Ofgem applied
(electricity is zero-rated from October 2026 to March 2027).

### Price cap: what a bill pays for

``` r

stack <- ofgem_price_cap("components")
stack[stack$start == max(stack$start) & stack$payment_method == "other" &
        stack$fuel == "dual_fuel" & stack$consumption == "benchmark",
      c("component", "value_gbp")]
#>                                    component   value_gbp
#> 3928          Direct fuel (wholesale energy) 1177.649117
#> 3929                         Capacity market   38.442398
#> 3930                    Adjustment allowance    0.000000
#> 3931                            Policy costs   96.392079
#> 3932                           Network costs  417.335270
#> 3934          Smart metering net cost change   -6.927510
#> 3935                        Industry charges   35.290946
#> 3938                    Core operating costs  203.944998
#> 3939                      Debt-related costs   65.001988
#> 3940 Earnings before interest and tax (EBIT)   51.745010
#> 3941                      Headroom allowance   24.326593
#> 3942                  Levelisation allowance    8.433797
#> 3943                     Total excluding VAT 2111.634686
#> 3944                     Total including VAT 2166.358387
```

### Bills by region and payment method

``` r

ofgem_bill(region = c("Merseyside and Northern Wales", "London", "Northern Scotland"),
           payment_method = "prepayment")[, c("region", "payment_method", "total_gbp")]
#>                          region payment_method total_gbp
#> 1 Merseyside and Northern Wales     prepayment  2191.160
#> 2                        London     prepayment  2094.919
#> 3             Northern Scotland     prepayment  2090.698
```

### Data portal

``` r

retail <- ofgem_indicators(sector = "Supply and Retail Market")
nrow(retail)
#> [1] 69
head(retail[, c("chart_id", "title")], 3)
#>    chart_id                                                                              title
#> 1 AYd3_MBwl                   Energy spend as a percentage of total household expenditure (UK)
#> 2 n9WSDfgxc Electricity prices: day-ahead baseload contracts - monthly average (Great Britain)
#> 3 -7wWeiqwF                              Number of active domestic suppliers by fuel type (GB)

gas <- ofgem_indicator("sWt-9ss37")   # gas demand and supply source by month
tail(gas, 3)
#>       chart_id   category       date                      series value
#> 2038 sWt-9ss37 01/07/2026 2026-07-01 BBL (Interconnector export) -0.50
#> 2039 sWt-9ss37 01/08/2026 2026-08-01 BBL (Interconnector export) -0.37
#> 2040 sWt-9ss37 01/09/2026 2026-09-01 BBL (Interconnector export) -0.33
```

### Household energy debt

``` r

debt <- ofgem_debt("total financial value")
tail(debt[, c("category", "date", "series", "value")], 3)
#>     category       date                                    series value
#> 103  Q1 2026 2026-01-01 Total Debt and Arrears - Elec & Gas (£bn)  4.79
#> 104  Q2 2026 2026-04-01 Total Debt and Arrears - Elec & Gas (£bn)  5.02
#> 105  Q3 2026 2026-07-01 Total Debt and Arrears - Elec & Gas (£bn)  5.08
```

### Network returns: allowed and achieved

``` r

# Return on regulatory equity over RIIO-2 for gas distribution, at notional
# gearing, against the allowed equity return
r <- ofgem_rfpr(sector = "GD", table = "rore")
r[r$gearing == "notional" & r$period == "RIIO-2 period" &
    r$measure %in% c("Allowed Equity Return", "RoRE - including financing and tax"),
  c("licensee", "measure", "value")]
#>      licensee                            measure      value
#> 7      Sector              Allowed Equity Return 0.05084386
#> 119    Sector RoRE - including financing and tax 0.07683653
#> 245    Cadent              Allowed Equity Return 0.05083603
#> 357    Cadent RoRE - including financing and tax 0.08017667
#> 483       NGN              Allowed Equity Return 0.05085631
#> 595       NGN RoRE - including financing and tax 0.11481695
#> 721       SGN              Allowed Equity Return 0.05084041
#> 833       SGN RoRE - including financing and tax 0.07214955
#> 959       WWU              Allowed Equity Return 0.05087371
#> 1071      WWU RoRE - including financing and tax 0.03600552

# Allowed cost of equity set at each price control
ofgem_riio(parameter = "cost_of_equity", appeals = FALSE)[
  , c("price_control", "sector", "licensee", "value", "basis")]
#>    price_control sector                     licensee  value     basis
#> 1        RIIO-T1     ET                         NGET 0.0700  real_rpi
#> 2        RIIO-T1     ET                          SPT 0.0700  real_rpi
#> 3        RIIO-T1     ET                         SHET 0.0700  real_rpi
#> 4        RIIO-T1     GT                         NGGT 0.0680  real_rpi
#> 5       RIIO-GD1     GD                         <NA> 0.0670  real_rpi
#> 6       RIIO-ED1     ED ENWL; NPg; UKPN; SPEN; SSEPD 0.0600  real_rpi
#> 7       RIIO-ED1     ED                          WPD 0.0640  real_rpi
#> 8        RIIO-T2     ET                         <NA> 0.0425 real_cpih
#> 9        RIIO-T2     GT                         <NA> 0.0455 real_cpih
#> 10      RIIO-GD2     GD                         <NA> 0.0455 real_cpih
#> 11      RIIO-ED2     ED                         <NA> 0.0523 real_cpih
#> 12      RIIO-ET3     ET                         <NA> 0.0570 real_cpih
#> 13      RIIO-GT3     GT                         <NA> 0.0612 real_cpih
#> 14      RIIO-GD3     GD                         <NA> 0.0612 real_cpih
```

RIIO-2 indexes the cost of equity to gilt yields each year, so the
allowed equity return in the RFPR data (5.08% for gas distribution over
the period) differs from the 4.55% set at the final determinations.

### Who owns the networks

``` r

ofgem_companies("ET")[, c("group", "licensee", "owner_group")]
#>   group                                   licensee
#> 1  NGET National Grid Electricity Transmission plc
#> 2   SPT                        SP Transmission plc
#> 3  SHET   Scottish Hydro Electric Transmission plc
#>                                      owner_group
#> 1                       National Grid plc (100%)
#> 2 Iberdrola (ultimate parent, via ScottishPower)
#> 3             SSE plc 75%, Ontario Teachers' 25%

ofgem_sources("rfpr")[, c("source_id", "file", "retrieved")]
#>      source_id                                                           file
#> 1 rfpr_2023_24 RIIO-2-Regulatory-financial-performance-data-file-2023-24.xlsx
#> 2 rfpr_2024_25                  RIIO-2-Supporting-Data-File-RFPR-2024-25.xlsx
#>    retrieved
#> 1 2026-12-21
#> 2 2026-12-21
```

## Functions

### Price cap (live)

| Function | Returns |
|----|----|
| [`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md) | Cap levels from January 2019 by region, payment method and fuel, with standing charges, unit rates and VAT; or the GB average cost stack (`table = "components"`) |
| [`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md) | Annual bill for any consumption, region, payment method and cap period |

### Data portal (live)

| Function | Returns |
|----|----|
| [`ofgem_indicators()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicators.md) | Catalogue of the portal’s charts, filterable by sector, fuel, programme and scheme |
| [`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md) | The data behind one chart, with dates parsed |
| [`ofgem_debt()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_debt.md) | Domestic debt and arrears indicators |

### Network companies (bundled)

| Function | Returns |
|----|----|
| [`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md) | RIIO-2 RoRE and its components, RoRE inputs, totex performance, RAV and gearing by licensee: every view of the 2023-24 and 2024-25 reports |
| [`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md) | Allowed cost of equity, cost of debt, WACC and notional gearing, RIIO-1 to RIIO-3, with CMA appeal outcomes |
| [`ofgem_companies()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_companies.md) | Network licensees, Companies House numbers and owners |
| [`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md) | Provenance for every bundled value: URL, file, location, dates and checksum |

### Cache

| Function | Returns |
|----|----|
| [`ofgem_cache_info()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_cache_info.md) | Files downloaded so far |
| [`ofgem_clear_cache()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_clear_cache.md) | Deletes them |

## Notes on the data

**Price cap.** Levels are GBP per customer per year excluding VAT, at
nil consumption (the standing charge) and at Ofgem’s benchmark
consumption. Unit rates come from the two, using the benchmark that
applied in each period: it changed in January 2026 and again in July
2026, and the revisions are read from the workbook. The calculation
reproduces Ofgem’s published unit rates and standing charges, and
[`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md)
at benchmark consumption matches the dual fuel totals in Ofgem’s cost
stack in every period. The cap is a maximum: from October 2022 to June
2023 most households paid the lower Energy Price Guarantee.

**RIIO-2 financial performance.**
[`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md)
is read from the licensee backup sheets behind the RFPR workbooks’
dropdowns, so it holds every year, cumulative and full-period figure at
notional and actual gearing, each with its sheet and cell. The extracted
values were checked against the workbooks’ own presentation tabs: 109 of
112 checks agree exactly. The three that do not come from inside Ofgem’s
2023-24 file: its Cadent and UKPN sheets count one item twice, which the
bundled totals correct as Ofgem’s own 2023-24 summary does (Cadent’s
RIIO-2 period RoRE differs from the summary tab by 0.03 percentage
points), and NGED’s equity RAV differs between two tabs by 0.5%. Each
report restates earlier years, so compare figures within one report.
“Allowed Equity Return” excludes the Business Plan Incentive, which
Ofgem’s summary tables add to it.

**Allowed returns.** Each value in
[`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md)
was read from the Ofgem or CMA document named in its `source_ref`,
except the post-appeal RIIO-2 WACC, which the CMA did not state and is
taken from the UK Regulators Network’s 2024 cost of capital report. The
values were checked against UKRN’s annual cost of capital reports, the
CMA’s 2021 and 2026 determinations, the NAO, Citizens Advice and the
Cost of Energy Review, with no conflicts. RIIO-1 values are real (RPI);
RIIO-2 and RIIO-3 values are real (CPIH), with RIIO-3 cost of debt and
WACC also on Ofgem’s semi-nominal and nominal bases. RPI has run above
CPIH, so RIIO-1 and later figures are not directly comparable. RIIO-3
values are those of the corrected Finance Annex (February 2026).

**Ownership** changes.
[`ofgem_companies()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_companies.md)
records the date each row was checked; UK Power Networks, for example,
passed to ENGIE in May 2026.

## Data source and licence

The data are published by Ofgem under the [Open Government Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
Attribute them as: *Contains Ofgem data licensed under the Open
Government Licence v3.0.* Ofgem states that its retail and wholesale
market indicators are not intended for commercial use. Ownership details
in
[`ofgem_companies()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_companies.md)
come from company accounts and filings, and the appeal outcomes in
[`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md)
from the Competition and Markets Authority, cited row by row. This
package is not affiliated with or endorsed by Ofgem. Downloads are
cached in `tools::R_user_dir("readofgem", "cache")`.

## Related packages

| Package | Description |
|----|----|
| [`carbondata`](https://github.com/charlescoverdale/carbondata) | Carbon markets, including the UK ETS |
| [`boe`](https://github.com/charlescoverdale/boe) | Bank of England data: yield curves and rates behind cost of capital |
| [`ons`](https://github.com/charlescoverdale/ons) | Office for National Statistics data, including CPIH |
| [`greenbook`](https://github.com/charlescoverdale/greenbook) | HM Treasury Green Book appraisal |
| [`aemo`](https://github.com/charlescoverdale/aemo) | Australian electricity market data |

## Citation

``` r

citation("readofgem")
```

## Issues

Please report bugs or requests at
<https://github.com/charlescoverdale/readofgem/issues>.

## Keywords

Ofgem, energy price cap, default tariff cap, energy bills, RIIO, price
control, return on regulatory equity, RoRE, cost of capital, WACC,
regulated networks, gas distribution, electricity transmission,
electricity distribution, energy debt, Great Britain, UK energy data, R
package
