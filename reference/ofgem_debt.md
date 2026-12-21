# Domestic debt and arrears indicators

Downloads the charts on Ofgem's debt and arrears indicators page:
average debt with and without a repayment arrangement, the number of
accounts repaying a debt, prepayment repayment rates and plan lengths,
disconnections for debt, smart prepayment self-disconnections and the
total value of domestic debt and arrears. Most series are quarterly from
Q3 2012; some are by supplier.

## Usage

``` r
ofgem_debt(indicator = NULL, refresh = FALSE)
```

## Arguments

- indicator:

  Optional text to keep only indicators whose title contains it
  (case-insensitive), for example `"disconnection"`.

- refresh:

  If `TRUE`, download again even if cached copies are fresh.

## Value

A data frame with columns `indicator` (chart title), `chart_id`,
`category`, `date`, `series` and `value`. `category` keeps the original
first column (for example `"Q3 2012"` or a supplier name); `date` is the
first day of the quarter or month where there is one.

## Details

The page's charts are found afresh on each call, so new indicators are
picked up when Ofgem adds them. Each chart is read with
[`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md).

## See also

Other data portal:
[`ofgem_indicator()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicator.md),
[`ofgem_indicators()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_indicators.md)

## Examples

``` r
# \donttest{
op <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem"))
debt <- try(ofgem_debt("arrangement"))
if (!inherits(debt, "try-error")) head(debt)
#>                                                                      indicator
#> 1 Average debt level where there is no arrangement to repay the debt (arrears)
#> 2 Average debt level where there is no arrangement to repay the debt (arrears)
#> 3 Average debt level where there is no arrangement to repay the debt (arrears)
#> 4 Average debt level where there is no arrangement to repay the debt (arrears)
#> 5 Average debt level where there is no arrangement to repay the debt (arrears)
#> 6 Average debt level where there is no arrangement to repay the debt (arrears)
#>    chart_id category       date      series value
#> 1 oJdJwK0mD  Q3 2012 2012-07-01 Electricity   440
#> 2 oJdJwK0mD  Q4 2012 2012-10-01 Electricity   439
#> 3 oJdJwK0mD  Q1 2013 2013-01-01 Electricity   433
#> 4 oJdJwK0mD  Q2 2013 2013-04-01 Electricity   450
#> 5 oJdJwK0mD  Q3 2013 2013-07-01 Electricity   466
#> 6 oJdJwK0mD  Q4 2013 2013-10-01 Electricity   460
options(op)
# }
```
