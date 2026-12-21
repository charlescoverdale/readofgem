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

A data frame with columns `chart_id`, `category`, `date`, `series` and
`value`, with the chart title in `attr(x, "title")`.

## Details

The first column of each chart is kept as `category`. Where it holds
dates, `date` gives them as a `Date`: charts that declare a day-first
(`dd/mm/YYYY`) or US month-first (`mm/dd/YYYY`) format are read as
declared (both occur on the portal); undeclared slash dates are read day
first unless the values show otherwise; quarters map to the first day of
the quarter and months to the first of the month. Financial years and
other labels give `NA` in `date`.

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
#>    chart_id   category       date series value
#> 1 sWt-9ss37 01/10/2009 2009-10-01   UKCS  3.85
#> 2 sWt-9ss37 01/11/2009 2009-11-01   UKCS  3.65
#> 3 sWt-9ss37 01/12/2009 2009-12-01   UKCS  4.08
#> 4 sWt-9ss37 01/01/2010 2010-01-01   UKCS  4.02
#> 5 sWt-9ss37 01/02/2010 2010-02-01   UKCS  3.68
#> 6 sWt-9ss37 01/03/2010 2010-03-01   UKCS  4.01
options(op)
# }
```
