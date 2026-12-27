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
