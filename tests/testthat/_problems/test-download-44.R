# Extracted from test-download.R:44

# prequel ----------------------------------------------------------------------
get <- function(url = "https://www.ofgem.gov.uk/a/file.json", ...) {
  readofgem:::ofgem_fetch(url, ext = "json", what = "a test file", ...)
}

# test -------------------------------------------------------------------------
dir <- local_cache()
httr2::local_mocked_responses(fake_ofgem)
calls <- list(json = function() ofgem_indicators(tags = FALSE),
                html = function() ofgem_debt("debt"),
                js   = function() ofgem_indicator("ZvwWoTl51"))
