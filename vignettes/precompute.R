# Pre-render the vignettes and README.md, which download data from Ofgem.
#
# Run from the package root, with this version of readofgem installed:
#   Rscript vignettes/precompute.R
#
# This knits each .Rmd.orig into the .Rmd that ships with the package, so
# neither CRAN nor the pkgdown build touches the network. Figures are
# committed alongside the .Rmd files. Then read the results: words about the
# numbers, and the alt texts of the charts, may need changing too.

library(knitr)

# Knit from each file's own folder so figures land beside it:
# vignettes/figures/ for the CRAN vignette, vignettes/articles/figures/ for
# the pkgdown-only articles (which are .Rbuildignored).
orig_files <- list.files("vignettes", pattern = "\\.Rmd\\.orig$",
                         full.names = TRUE, recursive = TRUE)

for (orig in orig_files) {
  message("Rendering ", orig)
  withr::with_dir(dirname(orig), {
    dir.create("figures", showWarnings = FALSE)
    knit(basename(orig), output = sub("\\.orig$", "", basename(orig)))
  })
}

message("Rendering README.Rmd")
rmarkdown::render("README.Rmd", quiet = TRUE)

message("Done. Commit the .Rmd files and their figures/ directories.")
