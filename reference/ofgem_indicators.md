# Catalogue of Ofgem data portal charts

Lists the charts on the Ofgem data portal (retail and wholesale market
indicators, network performance and scheme statistics), from the listing
API behind the portal's search page. Each chart's data can be read with
[`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md).

## Usage

``` r
ofgem_indicators(
  sector = NULL,
  fuel = NULL,
  programme = NULL,
  scheme = NULL,
  tags = TRUE,
  refresh = FALSE
)
```

## Arguments

- sector, fuel, programme, scheme:

  Optional filters: industry sector (for example
  `"Supply and Retail Market"`), fuel type (`"Electricity"`, `"Gas"`),
  programme (for example `"Default Tariff Cap"`) and scheme (for example
  `"FIT"`, `"ECO"`).

- tags:

  If `TRUE`, add columns with each chart's facet tags.

- refresh:

  If `TRUE`, query Ofgem again even if cached results are fresh.

## Value

A data frame with one row per entry: `id` (Ofgem node id), `chart_id`
(pass to
[`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md)),
`title`, `description` and, with `tags = TRUE`, `sector`, `fuel`,
`programme` and `scheme` (semicolon-separated where a chart has several
tags).

## Details

Filters are applied by Ofgem's API. Text is matched to the portal's
facet labels case-insensitively. If no label is the same, every label
that contains the text is used (for example `sector = "retail"` matches
"Supply and Retail Market", and `sector = "network"` both network
sectors). Several values within one filter are combined with "or";
different filters are combined with "and".

With `tags = TRUE` (the default) the catalogue also records each chart's
sector, fuel, programme and scheme tags. That takes one listing query
per facet term (about 40 requests), so the first call takes some
seconds; results are cached. Use `tags = FALSE` for a quick listing.
Many charts have no tag of some kinds, so a filter leaves out charts
that Ofgem has not tagged as well as those that do not match.

A few entries point to the wrong chart. At the time of writing "Customer
satisfaction: Six large electricity suppliers" and the same for gas
share one `chart_id`, which holds the gas figures. The chart's own title
is in `attr(x, "title")` of what
[`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md)
returns.

Ofgem states that its retail and wholesale market indicators are not
intended for commercial use. The data are published under the Open
Government Licence v3.0.

## See also

Other data portal:
[`ofgem_debt()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_debt.md),
[`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md)

## Examples

``` r
# \donttest{
op <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem"))
charts <- try(ofgem_indicators(sector = "retail", tags = FALSE))
if (!inherits(charts, "try-error")) head(charts[, c("chart_id", "title")])
#>    chart_id
#> 1 AYd3_MBwl
#> 2 n9WSDfgxc
#> 3 -7wWeiqwF
#> 4 _o5LqZ5Dk
#> 5 8B-hJWi3T
#> 6 HWyINkP5W
#>                                                                                     title
#> 1                        Energy spend as a percentage of total household expenditure (UK)
#> 2      Electricity prices: day-ahead baseload contracts - monthly average (Great Britain)
#> 3                                   Number of active domestic suppliers by fuel type (GB)
#> 4                              Electricity supply market shares by company: Domestic (GB)
#> 5 Pre-tax domestic supply margins of large legacy suppliers, combined gas and electricity
#> 6                 Large suppliers: Internal and external switching rate by fuel type (GB)
options(op)
# }
```
