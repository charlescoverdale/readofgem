# Network licensees and their owners

Gas and electricity network licensees in Great Britain, with the group
each belongs to, the licence areas it covers and its ultimate owners.

## Usage

``` r
ofgem_companies(sector = NULL)
```

## Arguments

- sector:

  Optional sector(s): `"GD"`, `"GT"`, `"ET"` or `"ED"`. Full names are
  also accepted.

## Value

A data frame with one row per licensee and columns `sector`, `group`
(the short code used by
[`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md)
and
[`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md)),
`licensee` (the licensed company), `company_number` (Companies House),
`licence_area`, `area_codes` (the licence area codes used in the `area`
column of
[`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md),
where a group reports by area), `owner_group`, `owner_detail`,
`source_id`, `source_url`, `source_date` and `note`.

## Details

Ownership is that stated in each licensee's latest accounts when the
table was built (December 2026), or in its group's annual report. It
changes: `source_date` is the date of the source.

Independent network operators and offshore transmission owners, which
also hold licences, are not in the table.

## See also

Other bundled:
[`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md),
[`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md),
[`ofgem_sources()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_sources.md)

## Examples

``` r
ofgem_companies(sector = "ED")[, c("group", "licensee", "owner_group")]
#>    group                                                   licensee
#> 1   ENWL                             Electricity North West Limited
#> 2   NGED National Grid Electricity Distribution (East Midlands) plc
#> 3   NGED National Grid Electricity Distribution (West Midlands) plc
#> 4   NGED   National Grid Electricity Distribution (South Wales) plc
#> 5   NGED    National Grid Electricity Distribution (South West) plc
#> 6    NPg                         Northern Powergrid (Northeast) plc
#> 7    NPg                         Northern Powergrid (Yorkshire) plc
#> 8   SPEN                                        SP Distribution plc
#> 9   SPEN                                              SP Manweb plc
#> 10   SSE             Scottish Hydro Electric Power Distribution plc
#> 11   SSE                   Southern Electric Power Distribution plc
#> 12  UKPN                                 Eastern Power Networks plc
#> 13  UKPN                                  London Power Networks plc
#> 14  UKPN                           South Eastern Power Networks plc
#>                                          owner_group
#> 1  Iberdrola 88%, Kansai Electric-led consortium 12%
#> 2                                  National Grid plc
#> 3                                  National Grid plc
#> 4                                  National Grid plc
#> 5                                  National Grid plc
#> 6                                 Berkshire Hathaway
#> 7                                 Berkshire Hathaway
#> 8                  Iberdrola (through ScottishPower)
#> 9                  Iberdrola (through ScottishPower)
#> 10                                           SSE plc
#> 11                                           SSE plc
#> 12                                      ENGIE (100%)
#> 13                                      ENGIE (100%)
#> 14                                      ENGIE (100%)
```
