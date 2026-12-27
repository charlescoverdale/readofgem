fixture <- function(name) test_path("fixtures", name)

fixture_text <- function(name) readofgem:::ofgem_read_text(fixture(name))

# A cache folder of its own for one test, with no pause between requests.
local_cache <- function(env = parent.frame()) {
  dir <- withr::local_tempdir("readofgem_test_", .local_envir = env)
  withr::local_options(readofgem.cache_dir = dir, readofgem.delay = 0, .local_envir = env)
  dir
}

reply <- function(body, status = 200L, headers = list()) {
  httr2::response(status = status, headers = headers,
                  body = if (is.character(body)) charToRaw(body) else body)
}

fixture_raw <- function(name) readBin(fixture(name), "raw", file.size(fixture(name)))

# Answer as Ofgem does, from the extracts in fixtures/.
fake_ofgem <- function(req) {
  url <- req$url
  if (grepl("everviz.com/inject/", url, fixed = TRUE)) {
    f <- paste0("chart_", sub("^.*/inject/([^/]+)/?$", "\\1", url), ".js")
    return(if (file.exists(fixture(f))) reply(fixture_raw(f)) else reply("Not found", 404L))
  }
  if (grepl("/api/listing/", url, fixed = TRUE)) {
    # The extract holds the retail filter; other filters find nothing.
    if (!grepl("filter", url, fixed = TRUE)) return(reply(fixture_raw("listing.json")))
    if (grepl("=1609$", url)) return(reply(fixture_raw("listing_retail.json")))
    none <- jsonlite::fromJSON(fixture("listing.json"), simplifyVector = FALSE)
    none$items <- list()
    none$meta$count <- 0L
    return(reply(as.character(jsonlite::toJSON(none, auto_unbox = TRUE, null = "null"))))
  }
  if (grepl("debt-and-arrears", url, fixed = TRUE)) return(reply(fixture_raw("debt.html")))
  if (grepl("\\.xlsx$", url)) return(reply(fixture_raw("annex9.xlsx")))
  if (grepl("price-cap", url, fixed = TRUE)) return(reply(fixture_raw("price_cap.html")))
  reply("Not found", 404L)
}
