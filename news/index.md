# Changelog

## readofgem (development version)

Every function was checked against Ofgem’s own files. The price cap
levels, the portal’s figures and the bundled returns were right; what
follows was not.

### Quarters without a survey

Four charts of customer satisfaction gave 0 per cent for the quarters in
which Ofgem made no survey, 8 or 9 of the 32 since 2018. That is how
Ofgem’s file has them.
[`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md)
now gives `NA`. The mean of overall satisfaction since 2018 came to 51
per cent with the zeros and is 71.

### Forecasts that were marked as actual

[`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md)
marked 66 totex rows for years to come as `"actual"`: 2024-25 and
2025-26 for transmission in the report for 2023-24, and 2025-26 for
National Gas in the one for 2024-25. Ofgem’s sheets head those columns
“Actuals”, and its other tables for the same years say forecast. They
are `"forecast"` now. The values have not changed.

### A damaged saved file is downloaded again

A saved file that was cut short later, by a full disk or a program that
syncs files, was used for up to a day. Most functions gave an error that
blamed Ofgem’s layout, but
[`ofgem_debt()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_debt.md)
could return some of the 12 indicators without a warning. The package
now downloads such a file again.

### Two functions removed

- `ofgem_companies()`, a list of licensees and their owners, which
  changes too often to come with the package.
  [`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md)
  has their codes, and its help the names, but not the owners.
  [`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md)
  no longer takes `"companies"`.
- `ofgem_cache_info()`: use
  `list.files(getOption("readofgem.cache_dir", tools::R_user_dir("readofgem", "cache")))`.

### Changes to the results

- [`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md)
  no longer takes the workbook of the cap before levelisation for the
  one it wants. In a month with both, as in May 2026, it warned that its
  levels came from an older workbook when they were the newest there
  were.

- [`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md)
  and
  [`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md):
  the payment method Ofgem calls “Other” is now `"direct_debit"`.
  [`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md)
  still accepts `"other"`.

- `ofgem_price_cap("components")`: the first cap period is January to
  March

  2019. It was given as October 2018 to March 2019, the label in Ofgem’s
        workbook, and marked as never having applied.

- The cap levels and bills have a new column, `indicative`. It marks the
  prepayment levels for January to September 2019, which never applied:
  a different cap covered prepayment meters then.
  [`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md)
  warns when it uses one.

- [`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md)
  and
  [`ofgem_debt()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_debt.md)
  return the chart’s axis title in a new column, `axis`. It is often the
  only place that gives the units. The title attribute is now the
  chart’s own; for some charts it was the title of an axis.

- [`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md)
  keeps the gaps in a chart as rows with a missing value, and warns if a
  value is not a number. Month ranges written with spaces (“Oct - Dec
  2022”) are dated like those without.

- [`ofgem_indicators()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicators.md)
  lists every entry on the portal. One was hidden because Ofgem links
  two entries to the same chart. Tags are plain text, joined by “;”.

- [`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md):
  the `cell` column named the cell one row too high in 29 of the 36
  sheets, and one column out as well in the two RAV and gearing sheets.
  Each value now names its own cell, and all were compared with the
  workbooks again. The values are unchanged. Five SHET rows for 2023-24
  that the workbook labels as 2009-10 prices are given as 2018-19
  prices, which is what they are. Two RoRE components of SGN were
  missing from the 2024-25 report, because Ofgem’s workbook leaves their
  labels blank: its shareholder contributions to the H100 and LTS
  projects, which take up to 0.09 percentage points off a year’s return.
  The totals always included them.

- [`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md):
  a period label must match a cap period in full. Only the first month
  was compared, so `"October 2022 - March 2023"` gave the bill for
  October to December 2022. It is now an error that names the cap
  periods in that time.

- [`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md):
  four rows credited the CMA with cost of capital decisions on RIIO-GD3
  that it did not make. They are gone.

### Bug fixes

- [`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md)
  no longer falls back to an older workbook without saying so if the
  newest cannot be read.
- The price cap workbook is read correctly in any language setting.
  Month names were read in the user’s own language.
- [`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md)
  takes the region names in Ofgem’s cap tables of 2026, such as “West
  Midlands” and “South Eastern England”, and “Economy 7” with a space.
- An empty filter is an error that lists the choices.
  `ofgem_rfpr(sector = character(0))` returned an empty table, and
  `ofgem_indicators(sector = "")` part of the catalogue.
- A web page sent in place of a file, or a download cut short, no longer
  replaces a good cached file.
- Requests are spaced out as `readofgem.delay` says, and a server that
  asks for a long wait gives an error straight away instead of a silent
  pause.
- [`ofgem_clear_cache()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_clear_cache.md)
  deletes only files that readofgem downloaded. If you had pointed
  `options(readofgem.cache_dir = )` at a folder that held your own work,
  it deleted everything in it, including subfolders. The default cache
  folder was never affected.

### Documentation

- The article said the jump in the electricity standing charge in April
  2022 came from a change to network charging alone. Ofgem gives two
  causes: the cost of failed suppliers and that change. It now says so
  and cites both of Ofgem’s documents.
- Not every prepayment customer was under the separate cap until the end
  of 2020, as the help and README said. Those with a fully interoperable
  smart meter were under this one.
- [`?ofgem_riio`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md)
  said that all RIIO-3 values are real. The cost of debt and the WACC
  are semi-nominal.
- The help, README and guides give the right dates for the Energy Price
  Guarantee and for the period without VAT on electricity.
- readofgem now needs httr2 1.2.2 or later, and jsonlite.

## readofgem 0.1.0

First release.

### Price cap

- [`ofgem_price_cap()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_price_cap.md)
  downloads the latest Annex 9 workbook and returns cap levels from
  January 2019 by region, payment method and fuel, with standing
  charges, unit rates and VAT, or the GB average cost stack
  (`table = "components"`). Region names are those on Ofgem’s
  rates-by-region page (“Merseyside and Northern Wales”, “South
  Western”, “Southern Wales”); the workbook’s abbreviations are accepted
  as input.
- [`ofgem_bill()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_bill.md)
  computes the annual bill for any consumption, region, payment method
  and cap period. `period` takes dates, period labels and `"latest"`,
  mixed in one vector.

### Data portal

- [`ofgem_indicators()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicators.md)
  and
  [`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md)
  read the Ofgem data portal’s chart catalogue and the data behind any
  chart.
- [`ofgem_debt()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_debt.md)
  reads the domestic debt and arrears indicators.

### Network companies (bundled)

- [`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md):
  RIIO-2 regulatory financial performance from the 2023-24 and 2024-25
  reports, every view behind the workbooks’ dropdowns. Where the 2023-24
  Cadent and UKPN sheets repeat a component in an unlabelled row, the
  RoRE totals count it once.
- [`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md):
  allowed cost of capital, RIIO-1 to RIIO-3, with CMA appeal outcomes.
- `ofgem_companies()`: network licensees and their owners.
- [`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md):
  provenance for every bundled value.

### Documentation

- A getting-started vignette, and a showcase article on the website:
  bills, debt and network returns in five charts.
