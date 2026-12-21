# Inspect the readofgem cache

Lists the files that live functions have downloaded from Ofgem. The
cache lives in `tools::R_user_dir("readofgem", "cache")` unless the
`readofgem.cache_dir` option points elsewhere.

## Usage

``` r
ofgem_cache_info()
```

## Value

A list with elements `dir`, `n_files`, `size_bytes` and `files` (a data
frame of file name, size in bytes and modification time).

## See also

Other cache:
[`ofgem_clear_cache()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_clear_cache.md)

## Examples

``` r
op <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem"))
ofgem_cache_info()
#> $dir
#> [1] "/tmp/RtmpThH6ct/readofgem"
#> 
#> $n_files
#> [1] 2
#> 
#> $size_bytes
#> [1] 1849622
#> 
#> $files
#>                                                                                                                                             name
#> 1 www.ofgem.gov.uk_energy_regulation_domestic_and_non_domestic_energy_pricing_rules_energy_price_cap_energy_price_cap_default_tariff_levels.html
#> 2                          www.ofgem.gov.uk_sites_default_files_2026_11_annex_9_levelisation_allowance_methodology_and_levelised_cap_levels.xlsx
#>   size_bytes            modified
#> 1     395674 2026-12-21 07:49:45
#> 2    1453948 2026-12-21 07:49:46
#> 
options(op)
```
