# Auto-sourced by testthat before test-*.R files run. Ensures
# clean_dar_register(), parse_bdt(), etc. are available even if the
# test file is run individually (e.g. via devtools::test_active_file()
# or an IDE's "Run Tests" button) rather than through tests/testthat.R.
if (!exists("clean_dar_register")) {
  invisible(lapply(
    sort(list.files(here::here("R"), pattern = "\\.R$", full.names = TRUE)),
    source
  ))
}
