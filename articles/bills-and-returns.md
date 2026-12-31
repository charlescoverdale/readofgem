# Bills, debt and network returns in five charts

Ofgem regulates both ends of a household energy bill: the price cap on
what suppliers charge, and the price controls on the companies that own
the gas and electricity networks. This article tells five stories from
its data. Each starts from the readofgem calls that fetch it. The chart
styling is left out to keep the page readable; the [full
source](https://github.com/charlescoverdale/readofgem/blob/main/vignettes/articles/bills-and-returns.Rmd.orig)
has every line.

``` r

library(readofgem)
```

## 1. What a bill pays for

The price cap comes with the cost stack behind it: wholesale energy,
network charges, policy costs, operating costs, the supplier’s margin
and a set of smaller allowances. Ofgem publishes each at nil consumption
and at its benchmark consumption, and the cap is a straight line between
the two, so the stack can be worked out for any household. Here it is
for one using 2,500 kWh of electricity and 9,500 kWh of gas a year,
Ofgem’s current typical consumption, in every period since April 2019.

``` r

cap   <- ofgem_price_cap()
stack <- ofgem_price_cap("components")

# Direct debit, single-rate electricity and gas, GB average
use <- c(electricity = 2500, gas = 9500)
keep <- stack$payment_method == "direct_debit" & stack$fuel %in% names(use) &
  stack$metering %in% c("single_rate", NA) & stack$start >= as.Date("2019-04-01")
s <- reshape(stack[keep, c("start", "end", "fuel", "component", "group",
                           "consumption", "value_gbp")],
             idvar = c("start", "end", "fuel", "component", "group"),
             timevar = "consumption", direction = "wide")
s$value_gbp.nil[is.na(s$value_gbp.nil)] <- 0

# The benchmark consumption and VAT rate in force in each period
bench <- unique(cap[cap$region == "GB average" & cap$payment_method == "direct_debit" &
                      cap$metering %in% c("single_rate", NA),
                    c("start", "fuel", "benchmark_kwh", "vat_rate")])
s <- merge(s, bench)
s$gbp <- s$value_gbp.nil +
  (s$value_gbp.benchmark - s$value_gbp.nil) * use[s$fuel] / s$benchmark_kwh

# VAT on each fuel's total, then sum the two fuels by cost group
tot <- s[s$component == "Total excluding VAT", ]
vat <- data.frame(start = tot$start, end = tot$end, group = "vat",
                  gbp = tot$gbp * tot$vat_rate)
parts <- rbind(s[s$group != "total", c("start", "end", "group", "gbp")], vat)
bill <- aggregate(gbp ~ start + end + group, parts, sum)

# The result reproduces ofgem_bill() at the same consumption
check <- ofgem_bill(period = unique(format(bill$start)), data = cap)
max(abs(tapply(bill$gbp, bill$start, sum) - check$total_gbp))
#> [1] 0.001904218
```

![Stacked chart of the annual dual fuel bill under the price cap from
April 2019 to March 2027, for a household using 2,500 kWh of electricity
and 9,500 kWh of gas, split into wholesale energy, network costs,
operating costs, policy costs, margin and other allowances, and VAT.
Wholesale energy, in red, swells from about GBP 430 to a peak of about
GBP 2,590 in January to March 2023 and falls back. Network costs, in
blue, rise from about GBP 220 to about GBP 417 a
year.](figures/bills-hero-chart-1.png)

Wholesale energy took the bill from GBP 1,039 in April 2019 to GBP 3,582
in the first quarter of 2023, when it alone came to GBP 2,589. The
slower story is underneath. Network costs, the charges for the wires and
pipes, rose from GBP 219 a year in April 2019 to GBP 417 in early 2027,
about a fifth of the bill at both ends (21% and 19%). Policy costs fell
by GBP 122 in April 2026, when the government took 75% of the domestic
cost of the Renewables Obligation off electricity bills and stopped
funding the Energy Company Obligation through bills (Ofgem 2026).

## 2. The standing charge

The cap’s standing charge is what a household pays before using any
energy. For electricity it is now two and a half times what it was when
the cap began, while the unit rate has roughly doubled.

``` r

sc <- cap[cap$region == "GB average" & cap$payment_method == "direct_debit" &
            cap$metering %in% c("single_rate", NA),
          c("start", "end", "fuel", "standing_charge_p_day", "unit_rate_p_kwh")]
sc <- sc[order(sc$fuel, sc$start), ]
sc[sc$start %in% range(sc$start), ]
#>           start        end        fuel standing_charge_p_day unit_rate_p_kwh
#> 30   2019-01-01 2019-03-31 electricity              21.68611       15.736221
#> 3405 2027-01-01 2027-03-31 electricity              54.76698       32.690457
#> 45   2019-01-01 2019-03-31         gas              24.59452        3.554655
#> 3420 2027-01-01 2027-03-31         gas              28.23543       10.435947

# Network costs in the electricity standing charge, GBP a year, each April
nil <- stack[stack$payment_method == "direct_debit" & stack$fuel == "electricity" &
               stack$metering %in% "single_rate" & stack$consumption == "nil" &
               stack$component %in% c("Network costs", "Total excluding VAT"),
             c("start", "component", "value_gbp")]
nil[nil$component == "Network costs" & format(nil$start, "%m") == "04" &
      nil$start >= as.Date("2021-01-01"), ]
#>          start     component value_gbp
#> 141 2021-04-01 Network costs  17.41311
#> 175 2022-04-01 Network costs  84.41146
#> 226 2023-04-01 Network costs 103.14368
#> 294 2024-04-01 Network costs 120.58568
#> 362 2025-04-01 Network costs  95.20248
#> 430 2026-04-01 Network costs 123.62352
```

![Standing charges under the price cap, GB average, direct debit,
excluding VAT, from January 2019 to March 2027. The electricity standing
charge, in blue, sits near 22 to 24 pence a day until March 2022, jumps
to 43 pence in April 2022, peaks at 58 pence in late 2024 and is 55
pence in early 2027. The gas standing charge, in grey, moves between
about 25 and 33 pence a day
throughout.](figures/bills-standing-chart-1.png)

The electricity standing charge went from 21.7 pence a day in January
2019 to 54.8 pence in early 2027, 2.5 times as much; the gas standing
charge rose by 15%. The biggest step came in April 2022, when the
network costs in the electricity standing charge went from GBP 17 to GBP
84 a year: GBP 67 of the GBP 71 rise in the whole charge.

Ofgem gives two reasons for that step (Ofgem 2023). One is the cost of
the suppliers that failed when wholesale prices rose. The suppliers that
took on their customers can claim costs back through network charges.
This levy added GBP 68 to a typical dual fuel bill in April 2022, the
main driver of the rise in network costs at that date (Ofgem 2022).
Ofgem puts the part collected through the electricity standing charge at
about GBP 34 a year.

The other is the Targeted Charging Review (Ofgem 2019). It moved the
residual charges, which top up what the charges for using the network
raise, from unit rates to a fixed charge: in 2022 for the local
distribution networks and in 2023 for transmission, when the network
costs in the standing charge rose again, from GBP 84 to GBP 103. Ofgem
expected the levy to have next to no effect on standing charges after
2024/25. The second change is there to stay: every household now pays
the same amount towards the residual charges, which raises bills for
those that use little electricity and lowers them for those that use a
lot.

## 3. Household debt

Prices came down from their 2023 peak. Household energy debt did not.

``` r

debt <- ofgem_debt("total financial value")
debt <- debt[debt$series != "Total Debt and Arrears - Elec & Gas (£bn)", ]
debt$type <- ifelse(grepl("arrears", debt$series), "arrears", "debt")
debt <- debt[, c("category", "date", "type", "value")]
tail(debt[order(debt$date), ], 4)
#>    category       date    type value
#> 34  Q2 2026 2026-04-01    debt  1.26
#> 69  Q2 2026 2026-04-01 arrears  3.76
#> 35  Q3 2026 2026-07-01    debt  1.32
#> 70  Q3 2026 2026-07-01 arrears  3.76
```

![Stacked area chart of household energy debt and arrears in Great
Britain, quarterly from the first quarter of 2018 to the third quarter
of 2026, in billions of pounds. The total rises from about GBP 1.1
billion in 2018 to GBP 2.2 billion in the first quarter of 2023, when
bills peaked, and keeps rising to GBP 5.1 billion in the third quarter
of 2026. Arrears with no repayment arrangement, in blue, make up most of
the growth.](figures/bills-debt-chart-1.png)

Households owed suppliers GBP 1.09bn at the end of March 2018 and GBP
2.17bn at the end of March 2023, the quarter when the cap peaked. By the
end of September 2026 the figure was GBP 5.08bn, and 74% of it was
arrears with no repayment arrangement. Suppliers recover bad debt
through the cap’s debt-related costs allowance, so the debt that one
household cannot pay ends up on other households’ bills.

## 4. What the networks are allowed to earn

The network companies are regulated monopolies. In each RIIO price
control Ofgem sets the return on equity that an efficient company should
earn.
[`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md)
has the allowed cost of equity from RIIO-1 (from 2013; 2015 for
electricity distribution) to RIIO-3 (from 2026), as set at final
proposals or determinations.

``` r

coe <- ofgem_riio(parameter = "cost_of_equity", appeals = FALSE)
coe[, c("price_control", "sector", "licensee", "value", "basis")]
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

![Allowed cost of equity at each RIIO price control in four panels, one
per network sector. Gas distribution: 6.70 percent in RIIO-1, 4.55
percent in RIIO-2, 6.12 percent in RIIO-3. Gas transmission: 6.80, 4.55
and 6.12 percent. Electricity transmission: 7.00, 4.25 and 5.70 percent.
Electricity distribution: 6.00 percent in RIIO-1 and 5.23 percent in
RIIO-2, with RIIO-3 not yet set. RIIO-1 values are real in RPI terms;
later values are real in CPIH terms.](figures/bills-riio-chart-1.png)

For gas distribution the allowance went from 6.7% in RIIO-GD1 to 4.55%
in RIIO-GD2, and is 6.12% in RIIO-GD3. The fall is larger than it looks:
RIIO-1 returns were set in real terms against RPI, which rose faster
than CPIH, the index used since, in every year from 2012 to 2025, so a
RIIO-1 return expressed against CPIH would be higher. The Competition
and Markets Authority upheld the RIIO-2 cost of equity on appeal in 2021
while removing the deduction for expected outperformance (CMA 2021). The
appeals on RIIO-GD3, decided in October 2026, were not about the cost of
capital (CMA 2026). The UK Regulators Network tabulates the RIIO-1 and
RIIO-2 figures alongside those of other regulators (UKRN 2024).

## 5. What they earned

Each year Ofgem reports the return on regulatory equity (RoRE) each
licensee earned.
[`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md)
has every figure behind the dropdowns of the RIIO-2 financial
performance workbooks. Here are returns over the whole of RIIO-2 (actual
to 2024-25 and the companies’ forecasts after that), at notional gearing
so that companies are compared on the capital structure Ofgem assumed:

``` r

keep <- c("Allowed Equity Return", "RoRE - Operational performance",
          "RoRE - including financing and tax")
rore <- ofgem_rfpr(table = "rore", report = "2024-25")
rore <- rore[rore$gearing == "notional" & rore$period == "RIIO-2 period" &
               rore$measure %in% keep, c("sector", "licensee", "measure", "value")]
w <- reshape(rore, idvar = c("sector", "licensee"), timevar = "measure",
             direction = "wide")
names(w)[3:5] <- c("allowed", "operational", "with_financing")
w[w$licensee == "Sector", ]
#>      sector licensee    allowed operational with_financing
#> 7        GD   Sector 0.05084386  0.04507397     0.07683653
#> 1435     ET   Sector 0.04776520  0.05748403     0.09162050
#> 2387     ED   Sector 0.05467597  0.05685430     0.07909004
```

![Dot chart of return on regulatory equity over RIIO-2 for 14 network
companies, at notional gearing, actual and forecast. For each licensee a
grey tick marks the allowed equity return, about 4.8 percent for
electricity transmission, 5.1 percent for gas and 5.5 percent for
electricity distribution; a hollow blue dot marks operational
performance and a solid blue dot the return including financing and tax.
The solid dot is above the allowed return for 13 of the 14 companies,
between 6.5 and 11.5 percent, the exception being Wales and West
Utilities at 3.6 percent.](figures/bills-rore-chart-1.png)

Thirteen of the fourteen companies expect to beat their allowed return
over RIIO-2; the exception is WWU, at 3.6% against 5.1%. Most of the
outperformance is not operational. In every sector, financing and tax
added more than operations did: for gas distribution, operational
performance was 0.6 percentage points *below* the allowance, and
financing and tax lifted the return by 3.2 percentage points. In gas
transmission about half of the gain is debt performance (0.8 of 1.5
points) and the rest tax. In the other sectors nearly all of it is debt
performance: 2.8 points in gas distribution, 3.5 in electricity
transmission and 2.2 in electricity distribution. RIIO-2 allowances are
real and the regulatory asset value is indexed to CPIH, so when
inflation surged in 2022 and 2023 the asset base grew with it while the
interest on fixed-rate debt did not. Ofgem calls this the inflation
leverage effect, and in RIIO-3 gives fixed-rate debt a nominal allowance
to remove it (Ofgem 2025, paras 2.137 to 2.148). The best year for any
sector was 2023-24 in electricity distribution, at 14.3%.

None of this is new. When Ofgem designed RIIO-1 it expected returns on
regulatory equity of roughly 2.5% to 10.5%, with only the best companies
near the top; the nine electricity network companies went on to forecast
an average of 9.2% (NAO 2020). Citizens Advice (2017) put the excess
profit over RIIO-1 at GBP 7.5bn, with an average return of 10% and no
company below 7%, and the Cost of Energy Review cited Ofgem’s forecast
averages of 9% for electricity distribution and 10.2% for transmission
(Helm 2017). In its RIIO-3 decisions Ofgem accepted that, in aggregate,
network companies have typically outperformed under previous price
controls (Ofgem 2025, para 3.116). RIIO-1 returns are real in RPI terms,
so they are not directly comparable with the CPIH-real figures above.

## Notes

The price cap is a maximum on standard variable tariffs. From October
2022 to June 2023 the government’s Energy Price Guarantee held most
bills below it. Debt and arrears are the amounts owed at the end of each
quarter. Bills here are in nominal pounds. The RoRE figures for later
years of RIIO-2 are the companies’ own forecasts.

## Sources

- Citizens Advice (2017). [*Energy Consumers’ Missing Billions: the
  profits gifted to energy
  networks*](https://assets.ctfassets.net/mfz4nbgura3g/7aQ6Ze8PYU8v1cJ7hsk6nK/029ae3f18860d60a0d22d7c9168e28c8/EnergyConsumersMissingBillions.pdf).
  July 2017.
- Competition and Markets Authority (2021). [*Energy Licence
  Modification Appeals 2021: summary of final
  determination*](https://assets.publishing.service.gov.uk/media/61791296d3bf7f55ff1fc099/Energy_appeals_-_Summary_of_final_determination_28.10.21.pdf).
  28 October 2021.
- Competition and Markets Authority (2026). [*Energy Licence
  Modification Appeals 2026: final determination
  order*](https://assets.publishing.service.gov.uk/media/6aec53fdd548048bba0e7d88/final_determination_order.pdf).
  29 October 2026.
- Helm, D. (2017). [*Cost of Energy
  Review*](https://assets.publishing.service.gov.uk/media/5a749c26ed915d0e8e39997a/Cost_of_Energy_Review.pdf).
  Department for Business, Energy and Industrial Strategy, October 2017.
  Chapter 8.
- National Audit Office (2020). [*Electricity
  networks*](https://www.nao.org.uk/wp-content/uploads/2020/01/Electricity-networks.pdf).
  HC 42, 30 January 2020. Paragraphs 2.7 to 2.9.
- Ofgem (2019). [*Targeted Charging Review: decision and impact
  assessment*](https://www.ofgem.gov.uk/decision/targeted-charging-review-decision-and-impact-assessment).
  21 November 2019.
- Ofgem (2022). [*Default tariff cap update from 1 April
  2022*](https://www.ofgem.gov.uk/sites/default/files/2022-02/Default%20tariff%20cap%20letter%20for%201%20April%2020221643903154554.pdf).
  3 February 2022.
- Ofgem (2023). [*Standing charges: call for
  input*](https://www.ofgem.gov.uk/sites/default/files/2023-11/Standing%20Charges%20-%20Call%20for%20Input.pdf).
  16 November 2023. Paragraphs 2.8, 3.14, 3.33 to 3.34 and 4.5.
- Ofgem (2025). [*RIIO-3 final determinations: finance
  annex*](https://www.ofgem.gov.uk/sites/default/files/2025-12/RIIO-3-Final-Determinations-Finance-Annex.pdf).
  4 December 2025; the file read was last changed on 13 February 2026.
- Ofgem (2026). [*Changes to ECO and RO in the energy price cap from
  April
  2026*](https://www.ofgem.gov.uk/transparency-document/changes-eco-and-ro-energy-price-cap-april-2026).
- UK Regulators Network (2024). [*Cost of Capital: Annual Update
  Report*](https://ukrn.org.uk/app/uploads/2024/10/UKRN-Annual-Cost-of-Capital-Report-2024-final-Oct-2024.pdf).
  October 2024. Tables 2 and 11.

The data come from Ofgem’s default tariff cap workbook, its debt and
arrears indicators, its RIIO-2 Regulatory Financial Performance
Reporting files and its price control decisions;
[`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md)
lists the files behind the bundled tables. Contains Ofgem data licensed
under the Open Government Licence v3.0.
