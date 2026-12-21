# CRAN submission comments: readofgem 0.1.0

## Submission

New submission.

The package reads public data from Ofgem, the energy regulator for Great
Britain. It is called 'readofgem' because 'ofgem' would differ only in case
from the existing CRAN package 'ofGEM'.

## R CMD check results

Local check (R CMD check --as-cran, macOS): 0 errors | 0 warnings | 1 note.

* The note is "checking for future file timestamps ... unable to verify
  current time": the check machine could not reach the time server. It is
  not a package issue.

CRAN's incoming checks will also note that this is a new submission.

## Network use

Functions that download from Ofgem cache files in
`tools::R_user_dir("readofgem", "cache")` and fail with an informative
message if the site cannot be reached. Examples that use the network are in
`\donttest{}`, set the cache to `tempdir()` and are wrapped in `try()`.
Tests that use the network are skipped on CRAN.

## Downstream dependencies

None (new package).
