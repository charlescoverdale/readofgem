# Inspect the readofgem cache

Lists the files that live functions have downloaded from Ofgem. The
cache lives in `tools::R_user_dir("readofgem", "cache")` unless the
`readofgem.cache_dir` option points elsewhere. A saved file is used for
24 hours, or for the number of hours in the `readofgem.cache_max_age`
option; `refresh = TRUE` in any function that downloads fetches a new
one.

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
#> [1] "/tmp/RtmpHoHDrE/readofgem"
#> 
#> $n_files
#> [1] 2
#> 
#> $size_bytes
#> [1] 1849622
#> 
#> $files
#>                                                                                              name
#> 1  www.ofgem.gov.uk_levelisation_allowance_methodology_and_levelised_cap_levels_36e1bce4092d.xlsx
#> 2 www.ofgem.gov.uk_ules_energy_price_cap_energy_price_cap_default_tariff_levels_08a78dd0bd21.html
#>   size_bytes            modified
#> 1    1453948 2026-12-30 08:46:02
#> 2     395674 2026-12-30 08:46:01
#> 
options(op)
```
