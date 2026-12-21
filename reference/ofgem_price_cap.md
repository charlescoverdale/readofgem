# Energy price cap levels and cost stack

Downloads the latest Annex 9 workbook ("Levelisation allowance
methodology and levelised cap levels") from Ofgem's price cap page and
returns the default tariff cap from January 2019 to the latest announced
period.

## Usage

``` r
ofgem_price_cap(table = c("levels", "components"), refresh = FALSE)
```

## Arguments

- table:

  `"levels"` (default) or `"components"`.

- refresh:

  If `TRUE`, download again even if a cached copy is fresh.

## Value

A data frame. For `"levels"`: `period`, `start`, `end`, `payment_method`
(`"other"`, Ofgem's "Other Payment Method", mainly direct debit and the
headline cap; `"standard_credit"`; `"prepayment"`), `fuel`, `metering`,
`region`, `nil_gbp` and `benchmark_gbp` (GBP per customer per year,
excluding VAT), `benchmark_kwh`, `standing_charge_p_day` and
`unit_rate_p_kwh` (pence, excluding VAT) and `vat_rate`. For
`"components"`: `period`, `start`, `end`, `indicative`,
`payment_method`, `fuel` (including `"dual_fuel"`), `metering`,
`consumption` (`"nil"` or `"benchmark"`), `component_code`, `component`,
`group` and `value_gbp`. The source URL is stored in
`attr(x, "source")`.

## Details

Ofgem renames the workbook between releases, so the link is found by
pattern on the price cap page and the newest version is used. The
workbook is cached; see
[`ofgem_cache_info()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_cache_info.md).

## Levels

`table = "levels"` reads sheets 2a to 2c, which give the cap for each of
the 14 charge restriction regions at nil consumption and at the
benchmark annual consumption in standard licence condition 28AD. The
benchmark was 3,100 kWh for single-rate electricity, 4,200 kWh for
multi-register electricity and 12,000 kWh for gas until December 2025;
Ofgem then aligned it with typical consumption (2,700, 3,900 and 11,500
kWh from January 2026; 2,500, 3,400 and 9,500 kWh from July 2026). The
revisions are read from sheet 1c of the workbook, so later changes are
picked up. The nil level is the annual standing charge; the unit rate is
the difference divided by the benchmark consumption. A "GB average" row
is the simple mean of the 14 regions, as Ofgem computes it. Levels
exclude VAT; `vat_rate` gives the rate Ofgem applied in each period
(zero for electricity from October 2026 to March 2027).

From October 2022 to June 2023 most households paid the lower Energy
Price Guarantee rather than the cap.

## Components

`table = "components"` reads sheet 1b, the GB average cost stack by
payment method and fuel at nil and benchmark consumption (Ofgem's
"typical consumption" rows in that sheet are at the benchmark
consumption of each period). Components are Ofgem's allowance codes:
direct fuel and capacity market (wholesale), policy, network, operating
costs (from July 2025 split into core operating costs, debt-related
costs and industry charges), smart metering, payment method adjustments,
EBIT, headroom and levelisation. The `group` column is a convenience
grouping added by this package. Periods before January 2019 are Ofgem's
indicative levels for dates before the cap applied and are flagged in
`indicative`.

## See also

Other price cap:
[`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md)

## Examples

``` r
# \donttest{
op <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem"))
if (requireNamespace("readxl", quietly = TRUE)) {
  cap <- try(ofgem_price_cap())
  if (!inherits(cap, "try-error")) {
    head(cap[cap$region == "GB average" & cap$payment_method == "other", ])
  }
}
#>                          period      start        end payment_method
#> 15    January 2019 - March 2019 2019-01-01 2019-03-31          other
#> 30    January 2019 - March 2019 2019-01-01 2019-03-31          other
#> 45    January 2019 - March 2019 2019-01-01 2019-03-31          other
#> 150 April 2019 - September 2019 2019-04-01 2019-09-30          other
#> 165 April 2019 - September 2019 2019-04-01 2019-09-30          other
#> 180 April 2019 - September 2019 2019-04-01 2019-09-30          other
#>            fuel       metering     region  nil_gbp benchmark_gbp benchmark_kwh
#> 15  electricity multi_register GB average 79.43857      696.0900          4200
#> 30  electricity    single_rate GB average 79.15429      566.9771          3100
#> 45          gas           <NA> GB average 89.77000      516.3286         12000
#> 150 electricity multi_register GB average 81.68714      776.3429          4200
#> 165 electricity    single_rate GB average 81.39857      629.4921          3100
#> 180         gas           <NA> GB average 92.19000      564.9964         12000
#>     standing_charge_p_day unit_rate_p_kwh vat_rate
#> 15               21.76399       14.682177     0.05
#> 30               21.68611       15.736221     0.05
#> 45               24.59452        3.554655     0.05
#> 150              22.38004       16.539422     0.05
#> 165              22.30098       17.680438     0.05
#> 180              25.25753        3.940054     0.05
options(op)
# }
```
