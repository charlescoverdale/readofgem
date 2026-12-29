# readofgem

**readofgem** gets the figures behind energy bills in Great Britain: the
price cap, what it pays for, household energy debt, and what the network
companies earn.

## What is Ofgem?

[Ofgem](https://www.ofgem.gov.uk) regulates gas and electricity in Great
Britain. Two of its jobs decide much of what households pay:

- **The energy price cap.** Since January 2019, Ofgem has limited what
  suppliers can charge households on standard variable tariffs. It caps
  the price of each unit of energy and the daily standing charge, not
  the total bill. The cap changes every three months (every six until
  October 2022) and differs by region and by how you pay.
- **Network price controls.** The companies that own the pipes and wires
  have no competitors. Every few years Ofgem decides how much their
  owners may collect from customers, and what return they may earn.
  These settlements are called RIIO.

The figures are all public, but there is no data service that code can
call. The price cap is a new spreadsheet every quarter. The charts on
Ofgem’s website are drawn by another company’s service, and the numbers
have to be downloaded by hand, one chart at a time. The network
spreadsheet’s summary shows one period at a time, chosen from a menu,
and the yearly figures are on a separate sheet for each company.

`readofgem` finds the current files, reads them, and returns plain
tables.

## How is this different from what already exists?

No package on CRAN covers Ofgem. The usual way is to open each
spreadsheet and copy from it.

The price cap, charts and debt figures are downloaded when you ask, and
kept on your computer for a day. The network figures come with the
package, because each had to be read from a report. All of them record
the document they came from, and
[`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md)
gives the sheet and cell.

## Installation

``` r

# readofgem is not on CRAN yet: install it from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/readofgem")
```

Reading the price cap also needs
[readxl](https://CRAN.R-project.org/package=readxl):
`install.packages("readxl")`.

## Examples

### 1. How has the price cap changed?

``` r

library(readofgem)

# A typical household: 2,500 kWh of electricity and 9,500 kWh of gas a year,
# paying by direct debit, averaged across Great Britain, including VAT
bill <- ofgem_bill(period = "all")

par(mar = c(3, 4.5, 2.5, 1), las = 1, bty = "l")
plot(c(bill$start, max(bill$end)), c(bill$total_gbp, tail(bill$total_gbp, 1)),
     type = "s", lwd = 2, col = "#1f4e79", xaxs = "i", yaxs = "i",
     ylim = c(0, 1.1 * max(bill$total_gbp)), xlab = "", ylab = "GBP a year")
title("A typical bill at the level of the price cap", adj = 0, font.main = 1)
```

![Step chart of the annual bill under the energy price cap for a typical
household paying by direct debit, from January 2019. It rises from about
GBP 1,000 to a peak of about GBP 3,580 in January to March 2023, falls
to between GBP 1,400 and 1,770 from mid-2023, and is about GBP 2,170 for
January to March 2027.](reference/figures/README-cap-1.png)

The cap peaked at GBP 3,582 a year in January to March 2023. Most
households paid less than that, because the government’s Energy Price
Guarantee held bills down. The figure quoted at the time was higher, GBP
4,279, because Ofgem then assumed that a typical household used more
energy (2,900 kWh of electricity and 12,000 kWh of gas). For January
2027 to March 2027 it is GBP 2,166.

### 2. What does the bill pay for?

``` r

stack <- ofgem_price_cap("components")
stack[stack$start == max(stack$start) & stack$payment_method == "direct_debit" &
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

All but the last row are before VAT. Wholesale energy is the largest
part. Network costs pay for the pipes and wires, and policy costs for
government environmental and social schemes.

### 3. Does it matter where you live?

``` r

b <- ofgem_bill(region = c("Merseyside and Northern Wales", "London", "Northern Scotland"))
b[, c("region", "payment_method", "total_gbp")]
#>                          region payment_method total_gbp
#> 1 Merseyside and Northern Wales   direct_debit  2252.537
#> 2                        London   direct_debit  2151.694
#> 3             Northern Scotland   direct_debit  2151.835
```

The same energy costs different amounts, mainly because the cost of
running the networks differs from place to place.

### 4. How much do households owe?

``` r

debt <- ofgem_debt("total financial value")
total <- debt[grepl("^Total Debt and Arrears", debt$series), ]
tail(total[, c("category", "date", "series", "value")], 3)
#>     category       date                                    series value
#> 103  Q1 2026 2026-01-01 Total Debt and Arrears - Elec & Gas (£bn)  4.79
#> 104  Q2 2026 2026-04-01 Total Debt and Arrears - Elec & Gas (£bn)  5.02
#> 105  Q3 2026 2026-07-01 Total Debt and Arrears - Elec & Gas (£bn)  5.08
```

The value is in billions of pounds. It counts what had been owed for
more than 91 days at the end of the quarter. `date` is the first day of
the quarter.

### 5. What do the network companies earn?

``` r

# Gas distribution over RIIO-2 (2021 to 2026): what Ofgem allowed the owners
# to earn on their investment, and what they earned, in per cent a year
r <- ofgem_rfpr(sector = "GD", table = "rore")
r <- r[r$gearing == "notional" & r$period == "RIIO-2 period", ]
allowed <- r[r$measure == "Allowed Equity Return", ]
earned  <- r[r$measure == "RoRE - including financing and tax", ]
data.frame(company = allowed$licensee, allowed = round(100 * allowed$value, 1),
           earned = round(100 * earned$value, 1))
#>   company allowed earned
#> 1  Sector     5.1    7.7
#> 2  Cadent     5.1    8.0
#> 3     NGN     5.1   11.5
#> 4     SGN     5.1    7.2
#> 5     WWU     5.1    3.6
```

These are Ofgem’s estimates of the return on regulatory equity. They are
above inflation, treat every company as if it had the same share of
debt, and include the companies’ forecast for the last year. Cadent, NGN
(Northern Gas Networks) and SGN earned more than Ofgem allowed for, and
WWU (Wales & West Utilities) less.
[`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md)
gives the return allowed to the network companies at every price control
since 2013.

## Functions

### Price cap

| Function | What it gives |
|----|----|
| [`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md) | The cap since January 2019, by region, payment method and fuel, or the costs behind it |
| [`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md) | The annual bill at the cap for any amount of energy, region and payment method |

### Ofgem’s charts and debt figures

| Function | What it gives |
|----|----|
| [`ofgem_indicators()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicators.md) | A list of the charts on Ofgem’s data portal |
| [`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md) | The numbers behind one chart |
| [`ofgem_debt()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_debt.md) | Household energy debt and arrears, each quarter |

### Network companies

| Function | What it gives |
|----|----|
| [`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md) | What each company earned, spent and owed under RIIO-2, from the 2023-24 and 2024-25 reports |
| [`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md) | The return allowed at each price control, and the result of any appeal |
| [`ofgem_companies()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_companies.md) | Licensees, Companies House numbers and owners |
| [`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md) | The document behind every figure that comes with the package |

### Downloaded files

| Function | What it gives |
|----|----|
| [`ofgem_cache_info()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_cache_info.md) | The files kept on your computer |
| [`ofgem_clear_cache()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_clear_cache.md) | Deletes them, so that the next call downloads again |

### Good to know

- **The cap limits prices, not bills.** Use more energy and you pay
  more.
  [`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md)
  works out the bill for the amount you give it.
- **Prices are before VAT**, except in
  [`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md),
  which adds it. The VAT rate is in `vat_rate`: there is [none on
  electricity](https://www.ofgem.gov.uk/your-energy-supply/your-energy-bill/energy-price-cap-unit-rates-and-standing-charges)
  from October 2026 to June 2027.
- **Prepayment before October 2019** is marked `indicative`. A different
  cap applied to most prepayment customers then.
- **Compare network figures within one report.** Each report revises
  earlier years.
- **Returns are not all on one basis.** RIIO-1 returns are above RPI
  inflation and later ones above CPIH, a lower measure, so they can’t be
  compared directly. The `basis` column says which.
- **26 figures differ from the spreadsheet on purpose.** For Cadent and
  UKPN in the 2023-24 report, it counts one item twice.
  [`?ofgem_rfpr`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md)
  explains.

## Academic references

- Competition and Markets Authority (2016). [Energy market
  investigation: final
  report](https://www.gov.uk/cma-cases/energy-market-investigation). The
  inquiry into competition in household energy, two years before the
  price cap became law.
- [Domestic Gas and Electricity (Tariff Cap) Act
  2018](https://www.legislation.gov.uk/ukpga/2018/21/contents). The law
  behind the price cap.
- Ofgem (2025). [RIIO-3 final determinations: finance
  annex](https://www.ofgem.gov.uk/sites/default/files/2025-12/RIIO-3-Final-Determinations-Finance-Annex.pdf).
  How the allowed return was set for the years from April 2026.

[`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md)
lists every document used for the network figures.

## Related packages

| Package | What it does |
|----|----|
| [ofwat](https://github.com/charlescoverdale/ofwat) | The same for water companies in England and Wales |
| [carbondata](https://github.com/charlescoverdale/carbondata) | Carbon markets: emissions in the EU and UK, and prices in the EU and California |
| [boe](https://github.com/charlescoverdale/boe) | Bank of England interest rates |
| [ons](https://github.com/charlescoverdale/ons) | UK statistics, including inflation |
| [aemo](https://github.com/charlescoverdale/aemo) | Australian electricity prices and demand |

## Licence

The package is under the MIT licence. Ofgem’s data are under the [Open
Government Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/):
credit them as *Contains Ofgem data licensed under the Open Government
Licence v3.0.* Ofgem says that its market indicators “are not intended
for use or to be relied on for any commercial purposes”, and that the
price cap spreadsheet is not meant as an index in a financial contract.
The package is not connected with Ofgem.

Please report problems at [GitHub
Issues](https://github.com/charlescoverdale/readofgem/issues).

## Keywords

Ofgem, energy price cap, energy bills, energy debt, RIIO, price control,
return on regulatory equity, cost of capital, gas and electricity
networks, Great Britain
