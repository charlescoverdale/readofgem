# readofgem (development version)

## Bug fixes

* `ofgem_clear_cache()` deletes only files that readofgem downloaded. If you
  had pointed `options(readofgem.cache_dir = )` at a folder that held your
  own work, it deleted everything in it, including subfolders. The default
  cache folder was never affected. `ofgem_cache_info()` counts the same
  files.

# readofgem 0.1.0

First release.

## Price cap

* `ofgem_price_cap()` downloads the latest Annex 9 workbook and returns cap
  levels from January 2019 by region, payment method and fuel, with
  standing charges, unit rates and VAT, or the GB average cost stack
  (`table = "components"`). Region names are those on Ofgem's rates-by-region
  page ("Merseyside and Northern Wales", "South Western", "Southern
  Wales"); the workbook's abbreviations are accepted as input.
* `ofgem_bill()` computes the annual bill for any consumption, region,
  payment method and cap period. `period` takes dates, period labels and
  `"latest"`, mixed in one vector.

## Data portal

* `ofgem_indicators()` and `ofgem_indicator()` read the Ofgem data portal's
  chart catalogue and the data behind any chart.
* `ofgem_debt()` reads the domestic debt and arrears indicators.

## Network companies (bundled)

* `ofgem_rfpr()`: RIIO-2 regulatory financial performance from the
  2023-24 and 2024-25 reports, every view behind the workbooks' dropdowns.
  Where the 2023-24 Cadent and UKPN sheets repeat a component in an
  unlabelled row, the RoRE totals count it once, as Ofgem's summary does.
* `ofgem_riio()`: allowed cost of capital, RIIO-1 to RIIO-3, with CMA
  appeal outcomes.
* `ofgem_companies()`: network licensees and their owners.
* `ofgem_sources()`: provenance for every bundled value.

## Documentation

* A getting-started vignette, and a showcase article on the website:
  bills, debt and network returns in five charts.
