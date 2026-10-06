library(testthat)
library(here)

# This repository is a research compendium, not an R package, so there
# is no NAMESPACE for testthat to load automatically — source the
# pipeline explicitly before running tests. helper.R (in
# tests/testthat/) does this for interactive test_dir() runs too.
invisible(lapply(
  sort(list.files(here("R"), pattern = "\\.R$", full.names = TRUE)),
  source
))

test_dir(here("tests", "testthat"))
