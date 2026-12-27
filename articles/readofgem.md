# Getting started with readofgem

readofgem reads public data from Ofgem, the energy regulator for Great
Britain. Ofgem has no data API: the price cap comes as a spreadsheet
that is published afresh every quarter, the data portal draws its charts
with a third-party service, and network performance is reported in
workbooks driven by dropdowns. The package finds the current files,
reads them and returns plain data frames.

There are four families of functions:

| Family | Functions | Source |
|----|----|----|
| Price cap | [`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md), [`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md) | Downloaded |
| Data portal | [`ofgem_indicators()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicators.md), [`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md), [`ofgem_debt()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_debt.md) | Downloaded |
| Network companies | [`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md), [`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md), [`ofgem_companies()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_companies.md), [`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md) | Bundled |
| Cache | [`ofgem_cache_info()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_cache_info.md), [`ofgem_clear_cache()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_clear_cache.md) | Local |

Downloads are cached for 24 hours. The network company tables ship with
the package and work offline.

``` r

library(readofgem)
```

## The price cap

Since January 2019 Ofgem has capped what suppliers can charge households
on standard variable tariffs.
[`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md)
downloads the latest cap workbook (it needs the readxl package) and
returns every period since:

``` r

cap <- ofgem_price_cap()
range(cap$start)
#> [1] "2019-01-01" "2027-01-01"
length(unique(cap$period))
#> [1] 26
```

Each row is one period, region, payment method and fuel. The cap is set
as an annual cost in pounds at nil consumption (the standing charge) and
at a benchmark consumption; the standing charge and unit rate follow
from the two, in pence and excluding VAT:

``` r

latest <- cap[cap$start == max(cap$start) & cap$region == "GB average" &
                cap$metering %in% c("single_rate", NA), ]
latest[, c("payment_method", "fuel", "standing_charge_p_day",
           "unit_rate_p_kwh", "vat_rate")]
#>       payment_method        fuel standing_charge_p_day unit_rate_p_kwh vat_rate
#> 3405    direct_debit electricity              54.76698        32.69046     0.00
#> 3420    direct_debit         gas              28.23543        10.43595     0.05
#> 3450 standard_credit electricity              63.36771        34.51734     0.00
#> 3465 standard_credit         gas              35.59785        10.99623     0.05
#> 3495      prepayment electricity              54.76698        31.69617     0.00
#> 3510      prepayment         gas              28.23543        10.09926     0.05
```

`payment_method` is `"direct_debit"` (Ofgem’s workbook calls it “Other
payment method”), `"standard_credit"` or `"prepayment"`. There are 14
regions plus the GB average, and electricity comes as single-rate or
multi-register (Economy 7 style) metering. The `vat_rate` of zero is
right: there is no VAT on electricity from October 2026 to June 2027.

## What a household pays

[`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md)
turns the cap into an annual bill for any consumption, region, payment
method and period. The defaults are Ofgem’s current typical consumption
(2,500 kWh of electricity and 9,500 kWh of gas), direct debit and the GB
average:

``` r

ofgem_bill()[, c("period", "electricity_gbp", "gas_gbp", "total_gbp")]
#>                      period electricity_gbp  gas_gbp total_gbp
#> 1 January 2027 - March 2027        1017.161 1149.198  2166.359
```

`period = "all"` gives the whole history at the same consumption, which
makes the periods comparable even though Ofgem’s own benchmark
consumption has changed twice:

``` r

bills <- ofgem_bill(period = "all", data = cap)
bills[c(1, which.max(bills$total_gbp), nrow(bills)), c("period", "total_gbp")]
#>                       period total_gbp
#> 1  January 2019 - March 2019  945.0231
#> 10 January 2023 - March 2023 3582.1819
#> 26 January 2027 - March 2027 2166.3589
```

![Annual dual fuel bill under the price cap for a household using 2,500
kWh of electricity and 9,500 kWh of gas, paying by direct debit, from
January 2019 to March 2027. The bill stays between about GBP 900 and GBP
1,100 until March 2022, rises to a peak of GBP 3,582 in January to March
2023, falls back to between about GBP 1,400 and GBP 1,800 from mid 2023
to the end of 2026, and rises to GBP 2,166 in January to March
2027.](figures/readofgem-bills-chart-1.png)

The cap is a maximum on standard variable tariffs, not what every
household paid. From October 2022 to June 2023 the government’s Energy
Price Guarantee held most bills below it, and prepayment customers had
that support until March 2024.

### Where the money goes

`ofgem_price_cap("components")` returns the cost stack behind the cap
for the GB average, by fuel and payment method, at nil and benchmark
consumption. For the latest dual fuel bill by direct debit:

``` r

stack <- ofgem_price_cap("components")
now <- stack[stack$start == max(stack$start) & stack$payment_method == "direct_debit" &
               stack$fuel == "dual_fuel" & stack$consumption == "benchmark", ]
by_group <- aggregate(value_gbp ~ group, now[now$group != "total", ], sum)
by_group$share <- round(100 * by_group$value_gbp / sum(by_group$value_gbp), 1)
by_group[order(-by_group$value_gbp), ]
#>          group   value_gbp share
#> 9    wholesale 1216.091515  57.6
#> 5      network  417.335270  19.8
#> 6    operating  304.237932  14.4
#> 7       policy   96.392079   4.6
#> 2         ebit   51.745010   2.5
#> 3     headroom   24.326593   1.2
#> 4 levelisation    8.433797   0.4
#> 1   adjustment    0.000000   0.0
#> 8        smart   -6.927510  -0.3
```

The groups follow Ofgem’s cost categories: wholesale energy, network
charges, policy costs, operating costs, smart metering, the margin
(EBIT) and headroom, and the allowances Ofgem adds for particular costs,
such as levelisation between payment methods.

## The data portal

Ofgem’s data portal has charts on the retail and wholesale markets, the
networks and Ofgem’s schemes.
[`ofgem_indicators()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicators.md)
returns the catalogue, with the portal’s sector, fuel and programme
tags, which its arguments filter on:

``` r

charts <- ofgem_indicators()
nrow(charts)
#> [1] 188
nrow(ofgem_indicators(sector = "Supply and Retail Market"))
#> [1] 70
hits <- charts[grepl("suppliers", charts$title, ignore.case = TRUE),
               c("chart_id", "title")]
nrow(hits)
#> [1] 22
head(hits, 3)
#>     chart_id
#> 9  -7wWeiqwF
#> 11 8B-hJWi3T
#> 12 HWyINkP5W
#>                                                                                      title
#> 9                                    Number of active domestic suppliers by fuel type (GB)
#> 11 Pre-tax domestic supply margins of large legacy suppliers, combined gas and electricity
#> 12                 Large suppliers: Internal and external switching rate by fuel type (GB)
```

Pass a `chart_id` to
[`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md)
for the data behind the chart, in long format. The labels under the
chart are in `category`, with the dates they stand for in `date`; what
the numbers measure is in `axis`:

``` r

suppliers <- ofgem_indicator("-7wWeiqwF")
attr(suppliers, "title")
#> [1] "Number of active domestic suppliers by fuel type (GB)"
total <- suppliers[suppliers$series == "Total", ]
total[c(which.max(total$value), nrow(total)), c("category", "date", "value", "axis")]
#>     category       date value                axis
#> 203   Mar-18 2018-03-01    70 Number of suppliers
#> 236   Jun-26 2026-06-01    17 Number of suppliers
```

![Number of active domestic energy suppliers in Great Britain from
December 2004 to June 2026. The total is around a dozen in the mid
2000s, peaks at 70 in 2018, halves from 49 in June 2021 to 24 in March
2022, and stands at 17 in June
2026.](figures/readofgem-suppliers-chart-1.png)

### Household debt

The domestic debt and arrears indicators sit on their own page.
[`ofgem_debt()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_debt.md)
reads them all, or the ones whose names match a pattern:

``` r

debt <- ofgem_debt("total financial value")
unique(debt$series)
#> [1] "Total debt Elec & Gas (£bn)"              
#> [2] "Total arrears Elec & Gas (£bn)"           
#> [3] "Total Debt and Arrears - Elec & Gas (£bn)"
tail(debt[, c("category", "date", "series", "value")], 3)
#>     category       date                                    series value
#> 103  Q1 2026 2026-01-01 Total Debt and Arrears - Elec & Gas (£bn)  4.79
#> 104  Q2 2026 2026-04-01 Total Debt and Arrears - Elec & Gas (£bn)  5.02
#> 105  Q3 2026 2026-07-01 Total Debt and Arrears - Elec & Gas (£bn)  5.08
```

`date` is the first day of the quarter; the value is the amount owed at
its end.

## Network companies

The companies that own Britain’s gas and electricity networks are
regulated monopolies. Ofgem sets their allowed revenue in multi-year
RIIO price controls, including an allowed return on equity, and each
year reports the return on regulatory equity (RoRE) each company earned.
Three bundled tables cover this and who owns the companies, and a fourth
records where every value came from.

[`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md)
holds the RIIO-2 regulatory financial performance data, read from every
view of the 2023-24 and 2024-25 reports:

``` r

rfpr <- ofgem_rfpr()
table(rfpr$table)
#> 
#> rav_gearing        rore rore_inputs       totex 
#>         106        4186        2571        1512
```

Sector averages for 2024-25 at notional gearing, as percentages:

``` r

rore <- ofgem_rfpr(table = "rore", licensee = "Sector")
keep <- c("Allowed Equity Return", "RoRE - Operational performance",
          "RoRE - including financing and tax")
rore <- rore[rore$gearing == "notional" & rore$period == "2024-25" &
               rore$measure %in% keep, c("sector", "measure", "value")]
rore$value <- round(100 * rore$value, 2)
rore <- reshape(rore, idvar = "sector", timevar = "measure", direction = "wide")
names(rore) <- sub("^value\\.", "", names(rore))
rore
#>     sector Allowed Equity Return RoRE - Operational performance
#> 4       GD                  5.59                           4.34
#> 242     ET                  5.20                           5.52
#> 478     ED                  5.59                           5.37
#>     RoRE - including financing and tax
#> 4                                 7.32
#> 242                               7.41
#> 478                               7.35
```

Operational performance compares a company’s costs and incentive rewards
with its allowances. Financing and tax performance adds the difference
between the interest and tax it pays and what the price control allowed
for them.

[`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md)
has the allowed cost of capital set at each price control, from RIIO-1
to RIIO-3, with the outcome of any appeal to the Competition and Markets
Authority:

``` r

coe <- ofgem_riio(parameter = "cost_of_equity", sector = "GD")
coe[, c("price_control", "value", "basis", "decision", "appeal")]
#>   price_control  value     basis                   decision appeal
#> 1      RIIO-GD1 0.0670  real_rpi      Ofgem final proposals  FALSE
#> 2      RIIO-GD2 0.0455 real_cpih Ofgem final determinations  FALSE
#> 3      RIIO-GD3 0.0612 real_cpih Ofgem final determinations  FALSE
```

RIIO-1 values are real in RPI terms and later ones in CPIH terms. RPI
rose faster than CPIH in every year from 2012 to 2025, so a RIIO-1
return would look higher in CPIH terms than it does here. In RIIO-3 the
cost of debt and the WACC are semi-nominal: see
[`?ofgem_riio`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md)
before comparing them.

[`ofgem_companies()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_companies.md)
lists the licensees, their Companies House numbers and their owners, and
[`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md)
gives the document behind every bundled value, its address and the date
it was read:

``` r

ofgem_companies("GD")[, c("group", "licensee", "owner_group")]
#>    group                       licensee
#> 1 Cadent             Cadent Gas Limited
#> 2    NGN  Northern Gas Networks Limited
#> 3    SGN      Scotland Gas Networks plc
#> 4    SGN      Southern Gas Networks plc
#> 5    WWU Wales & West Utilities Limited
#>                                                                                   owner_group
#> 1                                         Quadgas consortium (Macquarie-led; seven investors)
#> 2                  CK Infrastructure 47.1%, Power Assets 41.3%, SAS Trustee Corporation 11.6%
#> 3                                          Ontario Teachers' 37.5%, Brookfield 37.5%, GIP 25%
#> 4                                          Ontario Teachers' 37.5%, Brookfield 37.5%, GIP 25%
#> 5 CK group (CK Infrastructure 39%, Power Assets 36%, CK Asset 22%, Cheung Kong (Holdings) 3%)
ofgem_sources("riio")[1:3, c("source_id", "publisher", "published")]
#>               source_id publisher  published
#> 1    riio_t1_fp_finance     Ofgem 2012-12-17
#> 2 riio_t1_fast_track_fp     Ofgem 2012-04-23
#> 3 riio_t1_update_letter     Ofgem 2012-12-21
```

## Caching

Downloaded files are kept in `tools::R_user_dir("readofgem", "cache")`
and reused for 24 hours. If Ofgem cannot be reached, a cached copy is
used with a warning.
[`ofgem_cache_info()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_cache_info.md)
lists the files and
[`ofgem_clear_cache()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_clear_cache.md)
deletes them. Three options change the defaults:

``` r

options(
  readofgem.cache_dir = "~/ofgem-cache",  # where downloads go
  readofgem.cache_max_age = 24 * 7,       # hours before a refresh
  readofgem.delay = 1                     # seconds between requests
)
```

## Further reading

- Ofgem, [Energy price cap and standing charges
  explained](https://www.ofgem.gov.uk/your-energy-supply/your-energy-bill/energy-price-cap-and-standing-charges-explained):
  what the cap is and the costs in it.
- Ofgem, [Energy price cap (default tariff)
  levels](https://www.ofgem.gov.uk/energy-regulation/domestic-and-non-domestic/energy-pricing-rules/energy-price-cap/energy-price-cap-default-tariff-levels):
  the workbooks for each period, with the method for each cost.
- Ofgem, [Energy network price
  controls](https://www.ofgem.gov.uk/energy-regulation/how-we-regulate/energy-network-price-controls):
  how RIIO works and links to each control.
- UK Regulators Network (2024), [*Cost of Capital: Annual Update
  Report*](https://ukrn.org.uk/app/uploads/2024/10/UKRN-Annual-Cost-of-Capital-Report-2024-final-Oct-2024.pdf):
  allowed returns across UK regulators, Ofgem’s included.
- National Audit Office (2020), [*Electricity
  networks*](https://www.nao.org.uk/wp-content/uploads/2020/01/Electricity-networks.pdf):
  how returns under RIIO-1 compared with Ofgem’s expectations.

The showcase article on the package website, *Bills, debt and network
returns in five charts*, puts these functions together.

## Licence

Ofgem publishes these data under the Open Government Licence v3.0.
Credit them as: *Contains Ofgem data licensed under the Open Government
Licence v3.0.* Ofgem states that its retail and wholesale market
indicators “are not intended for use or to be relied on for any
commercial purposes”, and that the price cap workbook is not intended
for use as an index in a financial instrument or contract, or as a
benchmark.
