# ============================================================
# 06_implementation.R
# RE-AIM — IMPLEMENTATION
# "Fidelity to the various elements of an intervention's protocol,
#  including consistency and cost."
#
# For a digital registry, implementation fidelity is best evidenced
# by DATA QUALITY: how completely and consistently front-line staff
# actually filled in the register, not just whether a record exists.
# This script quantifies that directly from the cleaned data, and is
# the closest RE-AIM analogue this repo has to STaRI's "implementation
# as delivered" reporting requirement.
# ============================================================

library(dplyr)

#' Field-level completeness across all key register columns
#'
#' @param df cleaned register
#' @return tibble: field, n_total, n_present, pct_present — sorted
#'   ascending, so the least-complete fields (the ones most useful for
#'   an implementation-fidelity discussion) appear first
implementation_completeness <- function(df) {
  fields <- list(
    equipment_type        = df$equipment_type,
    asset_tag             = df$asset_tag,
    present_status        = df$present_status,
    acquisition_date      = df$acquisition_date,
    purchase_value_bdt    = ifelse(df$purchase_value_bdt > 0, df$purchase_value_bdt, NA),
    depreciation_rate_pct = df$depreciation_rate_pct,
    country_of_origin     = df$country_of_origin,
    source_of_fund        = df$source_of_fund,
    maintenance_schedule  = df$maintenance_schedule,
    life_span_years       = df$life_span_years,
    remarks                = df$remarks
  )

  purrr::imap_dfr(fields, ~ completeness(.x) %>% mutate(field = .y, .before = 1)) %>%
    arrange(pct_present)
}

#' Data-quality flags at the record level (parsing failures,
#' implausible values, duplicates) — wraps check_unparsed() from
#' 02_clean.R with a summarised count per flag type for reporting.
#'
#' @param df cleaned register
#' @return tibble: flag, n_records, pct_of_register
implementation_quality_flags <- function(df) {
  flagged <- check_unparsed(df)
  flagged %>%
    count(flag, name = "n_records") %>%
    mutate(pct_of_register = round(100 * n_records / nrow(df), 2)) %>%
    arrange(desc(n_records))
}

#' Proportion of records with a fully-specified acquisition/receipt/
#' installation date trio vs. at least one missing component — a
#' proxy for how completely the acquisition workflow was documented
#' at the point of data entry.
#'
#' @param df cleaned register
date_trio_completeness <- function(df) {
  df %>%
    summarise(
      pct_all_three_dates_present = round(100 * mean(
        !is.na(acquisition_date) & !is.na(receipt_date) & !is.na(installation_date)
      ), 1),
      pct_acquisition_date_missing = round(100 * mean(is.na(acquisition_date)), 1),
      pct_installation_date_missing = round(100 * mean(is.na(installation_date)), 1)
    )
}
