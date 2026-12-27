# Sources for the bundled tables

The documents behind
[`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md),
[`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md)
and
[`ofgem_companies()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_companies.md):
the publisher's URL, where in the document the values sit, the date it
was retrieved and, for the two workbooks behind
[`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md),
the file name and a SHA-256 checksum. Join on `source_id`.

## Usage

``` r
ofgem_sources(dataset = NULL)
```

## Arguments

- dataset:

  Optional dataset(s): `"rfpr"`, `"riio"` or `"companies"`.

## Value

A data frame with columns `source_id`, `dataset`, `title`, `publisher`,
`url`, `page_url`, `file`, `location`, `published`, `retrieved` and
`sha256`.

## See also

Other bundled:
[`ofgem_companies()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_companies.md),
[`ofgem_rfpr()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_rfpr.md),
[`ofgem_riio()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_riio.md)

## Examples

``` r
ofgem_sources("rfpr")[, c("source_id", "file", "retrieved")]
#>      source_id                                                           file
#> 1 rfpr_2023_24 RIIO-2-Regulatory-financial-performance-data-file-2023-24.xlsx
#> 2 rfpr_2024_25                  RIIO-2-Supporting-Data-File-RFPR-2024-25.xlsx
#>    retrieved
#> 1 2026-12-27
#> 2 2026-12-27
```
