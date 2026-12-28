# Clear the readofgem cache

Deletes every file that live functions have downloaded. The next call to
a live function downloads afresh.

## Usage

``` r
ofgem_clear_cache()
```

## Value

Invisibly, the number of files removed.

## Details

In a folder set with `options(readofgem.cache_dir = )`, only files that
readofgem downloaded are deleted. Anything else there is left alone.

## See also

Other cache:
[`ofgem_cache_info()`](https://charlescoverdale.github.io/readofgem/reference/ofgem_cache_info.md)

## Examples

``` r
op <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem"))
ofgem_clear_cache()
#> Removed 2 cached files from /tmp/RtmpZaMqVX/readofgem.
options(op)
```
