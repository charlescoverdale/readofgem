# Getting started with readofgem

readofgem reads public data from Ofgem, the energy regulator for Great
Britain. Ofgem has no data API: the price cap comes as a spreadsheet
that is renamed every quarter, the data portal draws its charts with a
third-party service, and network performance is reported in workbooks
driven by dropdowns. The package finds the current files, reads them and
returns plain data frames.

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
#> 3405           other electricity              54.76698        32.69046     0.00
#> 3420           other         gas              28.23543        10.43595     0.05
#> 3450 standard_credit electricity              63.36771        34.51734     0.00
#> 3465 standard_credit         gas              35.59785        10.99623     0.05
#> 3495      prepayment electricity              54.76698        31.69617     0.00
#> 3510      prepayment         gas              28.23543        10.09926     0.05
```

`payment_method` uses Ofgem’s categories: `"other"` is direct debit,
then standard credit and prepayment. There are 14 regions plus the GB
average, and electricity comes as single-rate or multi-register (Economy
7 style) metering.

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
2023, falls back to between about GBP 1,400 and GBP 1,700 from mid 2023
to the end of 2026, and rises to GBP 2,166 in January to March
2027.](figures/readofgem-bills-chart-1.png)

The cap is a maximum on standard variable tariffs, not what every
household paid: from October 2022 to June 2023 the government’s Energy
Price Guarantee held bills below it.

### Where the money goes

`ofgem_price_cap("components")` returns the cost stack behind the cap
for the GB average, by fuel and payment method, at nil and benchmark
consumption. For the latest dual fuel bill by direct debit:

``` r

stack <- ofgem_price_cap("components")
now <- stack[stack$start == max(stack$start) & stack$payment_method == "other" &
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

Ofgem’s data portal has around 190 charts on the retail and wholesale
markets, the networks and Ofgem’s schemes.
[`ofgem_indicators()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicators.md)
returns the catalogue, with the portal’s sector, fuel and programme
tags:

``` r

charts <- ofgem_indicators()
nrow(charts)
#> [1] 187
table(charts$sector)
#> 
#>                                      Distribution Network 
#>                                                        14 
#>                Distribution Network; Transmission Network 
#>                                                         1 
#>                           Generation and Wholesale Market 
#>                                                        10 
#> Generation and Wholesale Market; Supply and Retail Market 
#>                                                         2 
#>                                  Supply and Retail Market 
#>                                                        67 
#>                                      Transmission Network 
#>                                                        11
hits <- charts[grepl("suppliers", charts$title, ignore.case = TRUE),
               c("chart_id", "title")]
nrow(hits)
#> [1] 21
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
for the data behind the chart, in long format with dates parsed:

``` r

suppliers <- ofgem_indicator("-7wWeiqwF")
attr(suppliers, "title")
#> [1] "Number of suppliers"
total <- suppliers[suppliers$series == "Total", ]
total[c(which.max(total$value), nrow(total)), c("date", "value")]
#>           date value
#> 203 2018-03-01    70
#> 236 2026-06-01    17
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
tail(debt[, c("category", "series", "value")], 3)
#>     category                                    series value
#> 103  Q1 2026 Total Debt and Arrears - Elec & Gas (£bn)  4.79
#> 104  Q2 2026 Total Debt and Arrears - Elec & Gas (£bn)  5.02
#> 105  Q3 2026 Total Debt and Arrears - Elec & Gas (£bn)  5.08
```

## Network companies

The companies that own Britain’s gas and electricity networks are
regulated monopolies. Ofgem sets their allowed revenue in multi-year
RIIO price controls, including an allowed return on equity, and each
year reports the return on regulatory equity (RoRE) each company earned.
Three bundled tables cover this, and a fourth records where every value
came from.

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
#>   price_control  value     basis
#> 1      RIIO-GD1 0.0670  real_rpi
#> 2      RIIO-GD2 0.0455 real_cpih
#> 3      RIIO-GD3 0.0612 real_cpih
#> 4      RIIO-GD3 0.0612 real_cpih
#>                                                            decision appeal
#> 1                                             Ofgem final proposals  FALSE
#> 2                                        Ofgem final determinations  FALSE
#> 3                                        Ofgem final determinations  FALSE
#> 4 CMA final determination, Energy Licence Modification Appeals 2026   TRUE
```

RIIO-1 values are real in RPI terms and later ones in CPIH terms. RPI
has run above CPIH, so a RIIO-1 return would look higher in CPIH terms
than it does here. The values agree with those tabulated in the UK
Regulators Network’s annual cost of capital reports.

[`ofgem_companies()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_companies.md)
lists the licensees, their Companies House numbers and their owners, and
[`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md)
gives the URL, file, retrieval date and checksum behind every bundled
value:

``` r

ofgem_companies("GD")[, c("group", "licensee", "owner_group")]
#>    group                       licensee
#> 1 Cadent             Cadent Gas Limited
#> 2    NGN  Northern Gas Networks Limited
#> 3    SGN      Scotland Gas Networks plc
#> 4    SGN      Southern Gas Networks plc
#> 5    WWU Wales & West Utilities Limited
#>                                                 owner_group
#> 1           Quadgas consortium (Macquarie-led; 7 investors)
#> 2 CK group (CKI, Power Assets) plus SAS Trustee Corporation
#> 3        Ontario Teachers' 37.5%, Brookfield 37.5%, GIP 25%
#> 4        Ontario Teachers' 37.5%, Brookfield 37.5%, GIP 25%
#> 5                CK group (CKI, Power Assets, CK Hutchison)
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

- Ofgem, [Energy price
  cap](https://www.ofgem.gov.uk/your-energy-supply/your-energy-bill/energy-price-cap-and-standing-charges-explained):
  the methodology and the cap levels for each period.
- Ofgem, [Network price
  controls](https://www.ofgem.gov.uk/energy-regulation/how-we-regulate/energy-network-price-controls):
  RIIO-2 decisions and the annual financial performance reports.
- UK Regulators Network, [annual cost of capital
  reports](https://ukrn.org.uk): allowed returns across UK regulators,
  Ofgem’s included.
- National Audit Office (2020), [*Electricity
  networks*](https://www.nao.org.uk/wp-content/uploads/2020/01/Electricity-networks.pdf):
  how returns under RIIO-1 compared with Ofgem’s expectations.

The showcase article on the package website, *Bills, debt and network
returns in five charts*, puts these functions together.

## Licence

Ofgem publishes these data under the Open Government Licence v3.0.
Credit them as: *Contains Ofgem data licensed under the Open Government
Licence v3.0.* Ofgem states that its retail and wholesale market
indicators are not intended for commercial use.
