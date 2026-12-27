# RIIO allowed cost of capital

Ofgem's allowed cost of equity, cost of debt, WACC and notional gearing
for each RIIO price control: RIIO-1 (T1, GD1, ED1), RIIO-2 (T2, GD2,
ED2) and RIIO-3 (ET3, GT3, GD3; final determinations of 4 December
2025), with the outcomes of appeals to the Competition and Markets
Authority (CMA) as separate, tagged rows.

## Usage

``` r
ofgem_riio(
  price_control = NULL,
  sector = NULL,
  parameter = NULL,
  appeals = TRUE
)
```

## Arguments

- price_control:

  Optional price control(s), for example `"RIIO-ED2"` or `"RIIO-GD3"`.

- sector:

  Optional sector(s): `"GD"`, `"GT"`, `"ET"` or `"ED"`. Full names are
  also accepted.

- parameter:

  Optional parameter(s): `"cost_of_equity"`,
  `"outperformance_adjustment"` (the RIIO-2 deduction from the cost of
  equity), `"allowed_return_on_equity"` (the cost of equity less the
  deduction), `"cost_of_debt"`, `"wacc_vanilla"` or
  `"notional_gearing"`.

- appeals:

  If `TRUE` (the default), include rows from CMA appeal decisions. Their
  `decision` column names the appeal.

## Value

A data frame with columns `price_control`, `sector`, `licensee` (`NA`
where a value applies to the whole sector, otherwise the licensees or
licence areas it applies to, as named in the decision and separated by
`"; "`; WPD is now NGED), `parameter`, `value` (a ratio: 0.05 is 5%),
`basis`, `estimate_type`, `decision`, `decision_date`, `appeal` (`TRUE`
for CMA rows), `source_id`, `source_url`, `source_ref` and `note`.

## Details

Values are as published, on the basis stated in `basis`, so compare like
with like. RIIO-1 values are real, deflated by RPI. RIIO-2 values and
the RIIO-3 cost of equity are real, deflated by CPIH. In RIIO-3 the cost
of debt, and with it the WACC, is semi-nominal: the part of the debt
that is not index-linked is allowed a nominal return. Ofgem also gives
the RIIO-3 WACC in real (CPIH) and in nominal terms, as rows of their
own.

The cost of debt is indexed and moves each year, so the single value
here is the one Ofgem quoted at the decision; `estimate_type` and `note`
say which. Cost of equity is post-tax at the notional gearing. Each row
carries the URL and the table or page of its source.

In October 2021 the CMA removed the outperformance deduction from the
RIIO-2 return on equity for transmission and gas distribution. It did
not publish a WACC. The one in the table for gas transmission, Cadent
and SGN Southern (2.91%) is that of the UK Regulators Network's annual
cost of capital report. For the other licensees the WACC of December
2020 is the only one in the table, and its `note` gives the arithmetic
without the deduction. The appeals on RIIO-GD3, decided in October 2026,
were not about the cost of capital, so they have no rows.

## See also

Other bundled:
[`ofgem_companies()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_companies.md),
[`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md),
[`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md)

## Examples

``` r
w <- ofgem_riio(parameter = "cost_of_equity")
w[, c("price_control", "sector", "value", "basis", "decision")]
#>    price_control sector  value     basis
#> 1        RIIO-T1     ET 0.0700  real_rpi
#> 2        RIIO-T1     ET 0.0700  real_rpi
#> 3        RIIO-T1     ET 0.0700  real_rpi
#> 4        RIIO-T1     GT 0.0680  real_rpi
#> 5       RIIO-GD1     GD 0.0670  real_rpi
#> 6       RIIO-ED1     ED 0.0600  real_rpi
#> 7       RIIO-ED1     ED 0.0640  real_rpi
#> 8        RIIO-T2     ET 0.0425 real_cpih
#> 9        RIIO-T2     GT 0.0455 real_cpih
#> 10      RIIO-GD2     GD 0.0455 real_cpih
#> 11      RIIO-ED2     ED 0.0523 real_cpih
#> 12      RIIO-ET3     ET 0.0570 real_cpih
#> 13      RIIO-GT3     GT 0.0612 real_cpih
#> 14      RIIO-GD3     GD 0.0612 real_cpih
#>                                                  decision
#> 1                                   Ofgem final proposals
#> 2                      Ofgem final proposals (fast-track)
#> 3                      Ofgem final proposals (fast-track)
#> 4                                   Ofgem final proposals
#> 5                                   Ofgem final proposals
#> 6                 Ofgem final determinations (slow-track)
#> 7  Ofgem fast-track final determination (decision letter)
#> 8                              Ofgem final determinations
#> 9                              Ofgem final determinations
#> 10                             Ofgem final determinations
#> 11                             Ofgem final determinations
#> 12                             Ofgem final determinations
#> 13                             Ofgem final determinations
#> 14                             Ofgem final determinations
```
