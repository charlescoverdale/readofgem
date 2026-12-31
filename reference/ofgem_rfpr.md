# RIIO-2 regulatory financial performance by licensee

Return on regulatory equity (RoRE), its components and inputs, totex
performance, and RAV and gearing for every RIIO-2 network licensee, from
Ofgem's Regulatory Financial Performance Reporting (RFPR) supporting
data files.

## Usage

``` r
ofgem_rfpr(licensee = NULL, sector = NULL, table = NULL, report = "latest")
```

## Arguments

- licensee:

  Optional licensee code(s), for example `"Cadent"`, `"NGET"` or
  `"UKPN"`. `"Sector"` gives the sector aggregate. Case is ignored.

- sector:

  Optional sector(s): `"GD"` (gas distribution), `"GT"` (gas
  transmission), `"ET"` (electricity transmission) or `"ED"`
  (electricity distribution). Full names are also accepted.

- table:

  Optional table(s): `"rore"` (RoRE and its components, as ratios),
  `"rore_inputs"` (the same in GBP m, with equity RAV), `"totex"` (totex
  allowance, actuals and out- or underperformance, by licence area where
  reported) or `"rav_gearing"` (RAV and gearing summary).

- report:

  Reporting year(s): `"latest"` (the default, currently `"2024-25"`),
  `"2023-24"`, `"2024-25"` or `"all"`.

## Value

A data frame with columns `report`, `sector`, `licensee`, `area`
(licence area for totex rows that report one, otherwise `NA`), `table`,
`gearing` (`"notional"` or `"actual"` for RoRE rows), `measure`,
`period` (a financial year such as `"2024-25"`,
`"Cumulative to 2024-25"` or `"RIIO-2 period"`), `status` (`"actual"`,
`"forecast"` or `"actual and forecast"`), `unit`, `value`, `source_id`,
`sheet` and `cell`. A year after the report's own is always a forecast.
Ofgem heads some of those years "Actuals" in the totex tables for
transmission, which is a slip: its other tables call them forecasts.

## Details

The summary sheets of the published workbooks show one view at a time,
chosen from dropdowns (notional or actual gearing; cumulative to date or
the full RIIO-2 period). This table is read from the licensee backup
sheets behind those views, so it holds every view: each year (actual or
forecast), cumulative to the reporting year, and the whole RIIO-2
period, at notional and at actual gearing. Each row names the sheet and
cell it came from; see
[`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md)
for the files.

Money values are in the price base each sector reports in: 2018-19
prices for gas distribution and both transmission sectors, 2020-21
prices for electricity distribution. RoRE rows are ratios (0.07 is 7%).
The 2023-24 workbook labels five SHET totex rows as 2009-10 prices. The
next workbook gives the same spending as 2018-19 prices, so they are
given as 2018-19 prices here.

RIIO-2 runs from April 2021 to March 2026 for gas distribution and
transmission, and from April 2023 to March 2028 for electricity
distribution, so the electricity distribution rows start in 2023-24.

"Allowed Equity Return" excludes the Business Plan Incentive, which is a
component of operational performance here; Ofgem's summary tables show
"Allowed Equity Return + BPI". Each report restates earlier years, so
compare figures within one `report`.

Every value is that of its cell, with one exception. In the 2023-24
report the Cadent and UKPN sheets repeat one component (an output
delivery incentive and a penalty) in an unlabelled row that their totals
count twice. The operational and total RoRE here count it once, so 14
Cadent values (by up to 0.034 percentage points) and 12 UKPN values (by
up to 0.036) differ from the cell they name. Ofgem's summary for that
year counts UKPN's once but Cadent's twice, and so shows a total RoRE of
7.60% for Cadent over the RIIO-2 period, where this table has 7.57%.

The 2024-25 report has no label on two of SGN's RoRE components, its
shareholder contributions to the H100 and LTS projects, on its own sheet
and on that of the gas distribution sector. Their labels here are those
of the rows in GBP m that they are worked out from. In every block the
components add up to the operational and total RoRE.

## Codes

- Gas distribution: Cadent (areas `EOE` East of England, `London`, `NW`
  North West and `WM` West Midlands), `NGN` Northern Gas Networks, `SGN`
  (areas `Scotland` and `Southern`) and `WWU` Wales & West Utilities.

- Gas transmission: `NGGT` National Gas Transmission.

- Electricity transmission: `NGET` National Grid Electricity
  Transmission, `SPT` SP Transmission and `SHET` Scottish Hydro Electric
  Transmission.

- Electricity distribution: `ENWL` Electricity North West, `NGED`
  National Grid Electricity Distribution (areas `EMID` East Midlands,
  `SWALES` South Wales, `SWEST` South West and `WMID` West Midlands),
  `NPg` Northern Powergrid (`NPgN` Northeast and `NPgY` Yorkshire),
  `SPEN` SP Energy Networks (`SPD` SP Distribution and `SPMW` SP
  Manweb), `SSE` (`SSEH` Scottish Hydro Electric Power Distribution and
  `SSES` Southern Electric Power Distribution) and `UKPN` UK Power
  Networks (`EPN` Eastern, `LPN` London and `SPN` South Eastern).

## See also

Other bundled:
[`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md),
[`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md)

## Examples

``` r
# Total RoRE over the RIIO-2 period at notional gearing
r <- ofgem_rfpr(table = "rore")
r[r$gearing == "notional" & r$period == "RIIO-2 period" &
    r$measure == "RoRE - including financing and tax",
  c("sector", "licensee", "value")]
#>      sector licensee      value
#> 133      GD   Sector 0.07683653
#> 385      GD   Cadent 0.08017667
#> 623      GD      NGN 0.11481695
#> 875      GD      SGN 0.07214955
#> 1127     GD      WWU 0.03600552
#> 1337     GT     NGGT 0.06466533
#> 1547     ET   Sector 0.09162050
#> 1785     ET     NGET 0.09105647
#> 2023     ET      SPT 0.09470479
#> 2261     ET     SHET 0.09153929
#> 2513     ED   Sector 0.07909004
#> 2779     ED     ENWL 0.07526894
#> 3045     ED     NGED 0.07194883
#> 3311     ED      NPg 0.09180893
#> 3577     ED     SPEN 0.07627299
#> 3843     ED      SSE 0.07013168
#> 4109     ED     UKPN 0.09083062
```
