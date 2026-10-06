# ============================================================
# 00_utils.R
# Small shared helpers used by every other script in R/.
# No side effects — safe to source repeatedly.
# ============================================================

library(dplyr)
library(stringr)
library(lubridate)

#' Null-coalescing helper
`%||%` <- function(a, b) if (is.null(a) || length(a) == 0 || is.na(a)) b else a

#' Parse a BDT currency string written with Indian-style digit grouping
#' (e.g. "8,87,672") into a numeric value. Any non-digit character is
#' stripped before conversion, so this is robust to the grouping style.
#'
#' @param x character vector, e.g. c("8,87,672", "0", "1,05,000")
#' @return numeric vector
parse_bdt <- function(x) {
  x <- str_trim(x)
  x <- str_remove_all(x, "[^0-9.]")
  suppressWarnings(as.numeric(x))
}

#' Parse a dd/mm/yyyy date string, returning NA (not an error) for
#' blank or malformed input. Vectorised.
#'
#' @param x character vector of dates in dd/mm/yyyy format
#' @return Date vector
parse_ddmmyyyy <- function(x) {
  x <- str_trim(x)
  x[x == ""] <- NA_character_
  suppressWarnings(dmy(x))
}

#' Report the percentage of non-missing / non-placeholder values in a
#' vector, treating a configurable set of placeholder strings as missing.
#'
#' @param x vector
#' @param placeholders character vector of strings to treat as NA
#' @return list(n_total, n_missing, pct_present)
completeness <- function(x, placeholders = c("(N/A)", "N/A", "Not Available", "")) {
  x_chr <- as.character(x)
  is_missing <- is.na(x) | x_chr %in% placeholders
  tibble(
    n_total      = length(x),
    n_missing    = sum(is_missing),
    n_present    = sum(!is_missing),
    pct_present  = round(100 * mean(!is_missing), 1)
  )
}

#' Round a proportion to one decimal-place percentage, formatted for
#' inline manuscript text (e.g. "95.8%").
#'
#' @param n numerator
#' @param d denominator
fmt_pct <- function(n, d, digits = 1) {
  paste0(format(round(100 * n / d, digits), nsmall = digits), "%")
}

#' Format a BDT amount for manuscript text, in crore (1 crore = 10,000,000 BDT)
#' with two decimal places, matching how DGHS reports typically present
#' large asset valuations.
fmt_crore <- function(bdt, digits = 2) {
  paste0(format(round(bdt / 1e7, digits), big.mark = ",", nsmall = digits), " crore BDT")
}

#' Standard project reference date. Centralised here so that every
#' "current age" / "time since acquisition" calculation in the pipeline
#' uses the same anchor date. Override via options(dar.reference_date = ...)
#' before sourcing the pipeline if a different cut-off is required.
project_reference_date <- function() {
  getOption("dar.reference_date", default = as.Date("2026-09-09"))
  # 2026-09-09 matches the "End Date" printed in the DAR export header
  # (see data-raw/README.md). Update via options() rather than editing
  # this file, so the change is visible in analysis logs.
}
