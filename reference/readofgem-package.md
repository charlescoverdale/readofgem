# readofgem: Download and Tidy Data from Ofgem, the GB Energy Regulator

Functions to fetch and tidy public data published by Ofgem, the energy
regulator for Great Britain.

## Details

Live functions download from Ofgem on each call and cache the files:

- [`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md):
  default tariff cap levels by region, payment method and fuel, and the
  GB average cost stack.

- [`ofgem_indicators()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicators.md)
  and
  [`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md):
  the catalogue of charts on the Ofgem data portal and the data behind
  any one chart.

- [`ofgem_debt()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_debt.md):
  the domestic debt and arrears indicators.

Bundled functions return curated tables built from Ofgem publications,
with provenance in
[`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md):

- [`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md):
  RIIO-2 regulatory financial performance (RoRE, totex performance, RAV
  and gearing) by licensee.

- [`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md):
  allowed cost of equity, cost of debt, WACC and notional gearing from
  RIIO-1 to RIIO-3.

- [`ofgem_companies()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_companies.md):
  network licensees and their owners.

[`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md)
computes an annual bill under any cap period from January 2019.

## Licence and attribution

Ofgem publishes its data under the Open Government Licence v3.0. Ofgem
states that its retail and wholesale market indicators "are not intended
for use or to be relied on for any commercial purposes", and that the
workbook behind
[`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md)
is not intended for use as an index in a financial instrument or
contract, or as a benchmark. Attribute data as "Contains Ofgem data
licensed under the Open Government Licence v3.0".

## Options

- `readofgem.cache_dir`: cache directory. Defaults to
  `tools::R_user_dir("readofgem", "cache")`.

- `readofgem.cache_max_age`: hours before a cached file is fetched again
  (default 24).

- `readofgem.delay`: minimum seconds between requests to Ofgem (default
  0.5).

## See also

Useful links:

- <https://charlescoverdale.github.io/readofgem/>

- <https://github.com/charlescoverdale/readofgem>

- Report bugs at <https://github.com/charlescoverdale/readofgem/issues>

## Author

**Maintainer**: Charles Coverdale <charlesfcoverdale@gmail.com>
([ORCID](https://orcid.org/0009-0005-0405-6153))

Authors:

- Charles Coverdale <charlesfcoverdale@gmail.com>
  ([ORCID](https://orcid.org/0009-0005-0405-6153))
