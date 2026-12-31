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

## Examples

``` r
op <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem"))
ofgem_clear_cache()
#> Removed 2 cached files from /tmp/RtmpnuXxWp/readofgem.
options(op)
```
