test_that("JSON and HTML unescaping", {
  expect_identical(readofgem:::ofgem_json_unescape("a\\nb\\u003Cp\\u003E\\/\\\""), "a\nb<p>/\"")
  expect_identical(readofgem:::ofgem_json_unescape(NA_character_), NA_character_)
  expect_identical(readofgem:::ofgem_json_unescape(character(0)), character(0))
  expect_identical(readofgem:::ofgem_html_unescape("&quot;x&quot; &amp; &#39;y&#39; &amp;quot;"),
                   "\"x\" & 'y' &quot;")
  expect_identical(readofgem:::ofgem_strip_html("<p>One</p><p>two&nbsp; three</p>"),
                   "One two three")
  expect_identical(readofgem:::ofgem_url_decode("a%20b%2Fc"), "a b/c")
})

test_that("number coercion handles Ofgem's placeholders", {
  expect_equal(readofgem:::ofgem_as_number(c("1,234.5", "-", "", "12%", "x", "3")),
               c(1234.5, NA, NA, 12, NA, 3))
})

test_that("argument matching is case-insensitive and lists valid values", {
  m <- readofgem:::ofgem_match_arg
  expect_identical(m("ppm", c("other", "prepayment"), "pm", c(ppm = "prepayment")), "prepayment")
  expect_identical(m("OTHER", c("other", "prepayment"), "pm"), "other")
  expect_null(m(NULL, "a", "x"))
  expect_error(m("foo", c("a", "b"), "x"), "Unknown")
})
