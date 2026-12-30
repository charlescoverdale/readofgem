test_that("clearing the cache works in a temporary directory", {
  old <- options(readofgem.cache_dir = file.path(tempdir(), "readofgem-cache-test"))
  on.exit(options(old))
  d <- readofgem:::ofgem_cache_dir()
  expect_true(dir.exists(d))
  writeLines("x", file.path(d, "www.ofgem.gov.uk_a.txt"))
  expect_message(n <- ofgem_clear_cache(), "Removed 1")
  expect_identical(n, 1L)
  expect_length(list.files(d), 0L)
})

test_that("cache file names are safe and stable", {
  nm <- readofgem:::ofgem_cache_name("https://www.ofgem.gov.uk/api/listing/2156?page=1", "json")
  expect_match(nm, "\\.json$")
  expect_false(grepl("[?/:]", nm))
  long <- paste0("https://www.ofgem.gov.uk/", strrep("a", 400))
  expect_lt(nchar(readofgem:::ofgem_cache_name(long)), 200)
})
