# readofgem 0.1.0

First release.

* `ofgem_price_cap()` downloads the latest Annex 9 workbook and returns cap
  levels from January 2019 by region, payment method and fuel, with
  standing charges, unit rates and VAT, or the GB average cost stack.
* `ofgem_bill()` computes the annual bill for any consumption, region,
  payment method and cap period.
* `ofgem_indicators()` and `ofgem_indicator()` read the Ofgem data portal's
  chart catalogue and the data behind any chart.
* `ofgem_debt()` reads the domestic debt and arrears indicators.
* Bundled tables: `ofgem_rfpr()` (RIIO-2 regulatory financial
  performance, 2023-24 and 2024-25 reports), `ofgem_riio()` (allowed cost
  of capital, RIIO-1 to RIIO-3, with CMA appeal outcomes),
  `ofgem_companies()` (network licensees and owners) and `ofgem_sources()`
  (provenance for every bundled value).
