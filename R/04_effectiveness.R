# ============================================================
# 04_effectiveness.R
# RE-AIM — EFFECTIVENESS
# "Impact of an intervention on important outcomes."
# Here: what the digitised register reveals about the functional
# status of the national medical equipment stock — the substantive
# asset-management outcome the DAR was built to make visible.
# ============================================================

library(dplyr)

#' Overall functional-status distribution
#'
#' @param df cleaned register
#' @return tibble: status, n, pct
effectiveness_summary <- function(df) {
  df %>%
    filter(!is.na(present_status)) %>%
    count(present_status, name = "n") %>%
    mutate(pct = round(100 * n / sum(n), 1)) %>%
    arrange(desc(n))
}

#' Functional-status distribution by equipment category
#' Useful for identifying which equipment types carry the highest
#' condemn-able burden and should be prioritised for replacement.
#'
#' @param df cleaned register
#' @param min_n only report equipment types with at least this many
#'   registered units (avoids noisy percentages on rare equipment)
#' @return tibble: equipment_type, status, n, pct (within equipment_type)
effectiveness_by_equipment <- function(df, min_n = 20) {
  eligible <- df %>%
    count(equipment_type, name = "n_total") %>%
    filter(n_total >= min_n)

  df %>%
    semi_join(eligible, by = "equipment_type") %>%
    filter(!is.na(present_status)) %>%
    count(equipment_type, present_status, name = "n") %>%
    group_by(equipment_type) %>%
    mutate(pct = round(100 * n / sum(n), 1)) %>%
    ungroup() %>%
    arrange(equipment_type, desc(n))
}

#' Equipment types ranked by condemn-able rate — a direct decommissioning
#' / replacement-prioritisation output for programme managers.
#'
#' @param df cleaned register
#' @param min_n minimum registered units to be included
#' @return tibble: equipment_type, n_total, n_condemnable, pct_condemnable
condemnable_ranking <- function(df, min_n = 20) {
  df %>%
    filter(!is.na(present_status)) %>%
    group_by(equipment_type) %>%
    summarise(
      n_total = n(),
      n_condemnable = sum(present_status == "Condemn-able"),
      pct_condemnable = round(100 * n_condemnable / n_total, 1),
      .groups = "drop"
    ) %>%
    filter(n_total >= min_n) %>%
    arrange(desc(pct_condemnable))
}

#' Asset valuation split by functional status — how much of the
#' digitised national equipment value is currently non-functional.
#'
#' @param df cleaned register
#' @return tibble: present_status, n, total_value_bdt, pct_of_total_value
value_by_status <- function(df) {
  df %>%
    filter(!is.na(present_status)) %>%
    group_by(present_status) %>%
    summarise(
      n = n(),
      total_value_bdt = sum(purchase_value_bdt, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    mutate(pct_of_total_value = round(100 * total_value_bdt / sum(total_value_bdt), 1))
}
