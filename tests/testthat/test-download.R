get <- function(url = "https://www.ofgem.gov.uk/a/file.json", ...) {
  readofgem:::ofgem_fetch(url, ext = "json", what = "a test file", ...)
}

test_that("a saved copy is replaced only by a whole file of the right kind", {
  local_cache()
  httr2::local_mocked_responses(function(req) reply("{\"a\":1}"))
  path <- get()
  expect_identical(readofgem:::ofgem_read_text(path), "{\"a\":1}")
  for (bad in list(reply("<html>Service unavailable</html>"), reply(raw(0)),
                   reply("oops", 500L), reply("gone", 404L))) {
    httr2::local_mocked_responses(function(req) bad)
    expect_warning(p <- get(refresh = TRUE), "Using the copy saved on", class = "readofgem_stale")
    expect_identical(readofgem:::ofgem_read_text(p), "{\"a\":1}")
  }
  expect_length(list.files(getOption("readofgem.cache_dir")), 1L)
})

test_that("a saved copy that was damaged since is fetched again, and never used", {
  skip_if_not_installed("readxl")
  local_cache()
  httr2::local_mocked_responses(fake_ofgem)
  l <- ofgem_price_cap()
  path <- list.files(getOption("readofgem.cache_dir"), "[.]xlsx$", full.names = TRUE)
  expect_length(path, 1L)
  whole <- readBin(path, "raw", file.size(path))
  writeBin(whole[1:20000], path)
  expect_silent(again <- ofgem_price_cap())
  expect_identical(again, l)
  expect_identical(readBin(path, "raw", file.size(path)), whole)

  # When Ofgem does not answer there is an error, not half a file
  writeBin(whole[1:20000], path)
  httr2::local_mocked_responses(function(req) {
    if (grepl("[.]xlsx$", req$url)) reply("down", 500L) else fake_ofgem(req)
  })
  expect_error(ofgem_price_cap(), "HTTP 500", class = "readofgem_error")
})

test_that("the same holds for a saved list, web page or chart", {
  dir <- local_cache()
  httr2::local_mocked_responses(fake_ofgem)
  calls <- list(json = function() ofgem_indicators(tags = FALSE),
                html = function() ofgem_debt("total financial value"),
                js   = function() ofgem_indicator("ZvwWoTl51"))
  for (kind in names(calls)) {
    get  <- calls[[kind]]
    good <- get()
    path <- list.files(dir, paste0("[.]", kind, "$"), full.names = TRUE)
    if (kind == "js") path <- grep("ZvwWoTl51", path, value = TRUE)
    expect_length(path, 1L)
    whole <- readBin(path, "raw", file.size(path))
    expect_true(readofgem:::ofgem_is_whole(path))
    size <- length(whole)
    for (keep in floor(size * c(0, 0.1, 0.5, 0.9))) {
      for (rest in c(0L, size - keep)) {  # cut off, or filled up with zeros
        writeBin(c(whole[seq_len(keep)], raw(rest)), path)
        expect_false(readofgem:::ofgem_is_whole(path))
      }
      expect_silent(again <- get())
      expect_identical(again, good)
      expect_identical(readBin(path, "raw", file.size(path)), whole)
    }
  }
})

test_that("failures without a saved copy say what happened", {
  local_cache()
  httr2::local_mocked_responses(function(req) reply("no", 404L))
  expect_error(get(), "HTTP 404", class = "readofgem_not_found")
  httr2::local_mocked_responses(function(req) reply("no", 403L))
  expect_error(get(), "HTTP 403", class = "readofgem_http")
  httr2::local_mocked_responses(function(req) reply("wait", 429L, list("Retry-After" = "3600")))
  expect_error(get(), "3600 seconds", class = "readofgem_error")
  httr2::local_mocked_responses(function(req) stop("Could not resolve host"))
  expect_error(get(), "connection to www.ofgem.gov.uk failed", class = "readofgem_connection")
  expect_length(list.files(getOption("readofgem.cache_dir")), 0L)
})

test_that("a long Retry-After is not waited for", {
  f <- readofgem:::ofgem_request("https://www.ofgem.gov.uk/")$policies$retry_is_transient
  wait <- function(status, s = NULL) {
    f(reply("x", status, if (is.null(s)) list() else list("Retry-After" = s)))
  }
  expect_true(wait(503L))
  expect_true(wait(429L, "5"))
  expect_false(wait(429L, "3600"))
  expect_false(wait(500L))
})

test_that("an old copy is fetched again and a fresh one is not", {
  local_cache()
  n <- 0L
  httr2::local_mocked_responses(function(req) {
    n <<- n + 1L
    reply("{\"a\":1}")
  })
  path <- get()
  get()
  expect_identical(n, 1L)
  Sys.setFileTime(path, Sys.time() - 25 * 3600)
  get()
  expect_identical(n, 2L)
})

test_that("addresses that differ only in case or punctuation do not share a file", {
  nm <- function(id) readofgem:::ofgem_cache_name(sprintf("https://app.everviz.com/inject/%s/", id), "js")
  ids <- c("ab-C", "ab_C", "ab-c", "abC")
  expect_length(unique(tolower(vapply(ids, nm, ""))), 4L)
})
