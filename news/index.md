# Changelog

## readofgem 0.1.0

First release.

- [`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md)
  downloads the latest Annex 9 workbook and returns cap levels from
  January 2019 by region, payment method and fuel, with standing
  charges, unit rates and VAT, or the GB average cost stack.
- [`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md)
  computes the annual bill for any consumption, region, payment method
  and cap period.
- [`ofgem_indicators()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicators.md)
  and
  [`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md)
  read the Ofgem data portal’s chart catalogue and the data behind any
  chart.
- [`ofgem_debt()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_debt.md)
  reads the domestic debt and arrears indicators.
- Bundled tables:
  [`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md)
  (RIIO-2 regulatory financial performance, 2023-24 and 2024-25
  reports),
  [`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md)
  (allowed cost of capital, RIIO-1 to RIIO-3, with CMA appeal outcomes),
  [`ofgem_companies()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_companies.md)
  (network licensees and owners) and
  [`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md)
  (provenance for every bundled value).
