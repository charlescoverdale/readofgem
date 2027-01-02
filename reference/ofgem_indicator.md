# Read the data behind one data portal chart

Downloads the chart's definition from everviz, the service Ofgem uses to
draw portal charts, and returns its data table in long form.

## Usage

``` r
ofgem_indicator(id, refresh = FALSE)
```

## Arguments

- id:

  A chart id, the `chart_id` column of
  [`ofgem_indicators()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicators.md)
  (for example `"sWt-9ss37"`).

- refresh:

  If `TRUE`, download again even if a cached copy is fresh.

## Value

A data frame with columns `chart_id`, `category`, `date`, `series`,
`value` and `axis`. `attr(x, "title")` is the chart's title,
`attr(x, "as_of")` Ofgem's note on how current the data are (for example
"Information correct as of November 2026"; `NA` if there is none) and
`attr(x, "source")` the address the data came from.

## Details

The first column of each chart is kept as `category`. Where it holds
dates, `date` gives them as a `Date`: charts that declare a day-first
(`dd/mm/YYYY`) or US month-first (`mm/dd/YYYY`) format are read as
declared (both occur on the portal); undeclared slash dates are read day
first unless the values show otherwise; quarters map to the first day of
the quarter, months and ranges of months to the first of the month.
Years, financial years, seasons ("2019 summer") and other labels give
`NA` in `date`, and one chart can mix them with months.

The unit is not part of the chart's data. It is usually in the label of
the chart's vertical axis, which `axis` gives as published ("p/therm
(GBp)", "GBP £ million (2017/18 price base)"). Otherwise look in the
chart's title or in `series`. A few charts have two axes: `axis` then
gives both labels, since the chart does not say reliably which series is
on which.

Rows come in the order of the chart, which is not always the order of
time. Ofgem's own slips are left as they are: a label can appear twice,
and one chart holds yearly totals among its months. Check for repeated
`category` and `series` pairs before you add up or reshape. Blank cells
are left out. A cell with a dash has `NA` in `value`.

In four charts of its customer satisfaction survey (`k5Xb3BNyg`,
`HwsiUcYVX`, `kEI44bOZy` and `V14P-9qfH`) Ofgem writes 0 for every
answer in a quarter without a survey, such as the second quarter of
2026. Those are `NA` here. Zeros in other charts are given as they are.

## See also

Other data portal:
[`ofgem_debt()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_debt.md),
[`ofgem_indicators()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicators.md)

## Examples

``` r
# \donttest{
op <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem"))
gas <- try(ofgem_indicator("sWt-9ss37"))
if (!inherits(gas, "try-error")) head(gas)
#>    chart_id   category       date series value                             axis
#> 1 sWt-9ss37 01/10/2009 2009-10-01   UKCS  3.85 Billion cubic metres (bcm)/month
#> 2 sWt-9ss37 01/11/2009 2009-11-01   UKCS  3.65 Billion cubic metres (bcm)/month
#> 3 sWt-9ss37 01/12/2009 2009-12-01   UKCS  4.08 Billion cubic metres (bcm)/month
#> 4 sWt-9ss37 01/01/2010 2010-01-01   UKCS  4.02 Billion cubic metres (bcm)/month
#> 5 sWt-9ss37 01/02/2010 2010-02-01   UKCS  3.68 Billion cubic metres (bcm)/month
#> 6 sWt-9ss37 01/03/2010 2010-03-01   UKCS  4.01 Billion cubic metres (bcm)/month
options(op)
# }
```
