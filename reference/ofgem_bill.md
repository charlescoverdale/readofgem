# Annual energy bill under the price cap

Computes the annual bill a household would pay at the default tariff cap
for given consumption, region and payment method, in any cap period.
Each fuel's bill is the annual standing charge (the cap at nil
consumption) plus consumption times the unit rate, plus VAT at the rate
Ofgem applied in that period.

## Usage

``` r
ofgem_bill(
  elec_kwh = 2500,
  gas_kwh = 9500,
  region = "GB average",
  payment_method = "direct_debit",
  period = "latest",
  metering = "single_rate",
  vat = TRUE,
  data = NULL
)
```

## Arguments

- elec_kwh:

  Annual electricity use in kWh, or `NULL` for no electricity supply.

- gas_kwh:

  Annual gas use in kWh, or `NULL` for no gas supply (no gas standing
  charge).

- region:

  One or more charge restriction regions, or `"GB average"` (default).
  Case-insensitive; see the `region` column of
  [`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md).

- payment_method:

  `"direct_debit"` (default; Ofgem's "Other Payment Method"),
  `"standard_credit"` or `"prepayment"`.

- period:

  `"latest"` (default), `"all"`, or a vector of period labels as in
  [`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md),
  dates (each matched to the period containing it) and `"latest"`, in
  any mix.

- metering:

  `"single_rate"` (default) or `"multi_register"`.

- vat:

  If `TRUE` (default), include VAT.

- data:

  Optional levels table from
  [`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md),
  to avoid downloading again.

## Value

A data frame with one row per period and region: `period`, `start`,
`end`, `region`, `payment_method`, `metering`, `elec_kwh`, `gas_kwh`,
`electricity_gbp`, `gas_gbp`, `total_gbp` and `vat`.

## Details

The default consumption is Ofgem's typical domestic consumption values
from July 2026 (2,500 kWh electricity, 9,500 kWh gas). Ofgem's headline
figures from 2024 to June 2026 used 2,700 kWh and 11,500 kWh, and
earlier headlines used other values, so pass those to reproduce a
headline from that time. For multi-register (for example Economy 7)
electricity the unit rate is the average rate implied at the
multi-register benchmark consumption (4,200 kWh until December 2025),
not a day and night split.

The result is the cap, which is a maximum on standard variable tariffs.
From October 2022 to June 2023 most households paid the lower Energy
Price Guarantee instead.

## See also

Other price cap:
[`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md)

## Examples

``` r
# \donttest{
op <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem"))
if (requireNamespace("readxl", quietly = TRUE)) {
  bill <- try(ofgem_bill())
  if (!inherits(bill, "try-error")) print(bill)
}
#>                      period      start        end     region payment_method
#> 1 January 2027 - March 2027 2027-01-01 2027-03-31 GB average          other
#>      metering elec_kwh gas_kwh electricity_gbp  gas_gbp total_gbp  vat
#> 1 single_rate     2500    9500        1017.161 1149.198  2166.359 TRUE
options(op)
# }
```
