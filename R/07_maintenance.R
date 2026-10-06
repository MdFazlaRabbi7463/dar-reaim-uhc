# ============================================================
# 07_maintenance.R
# RE-AIM — MAINTENANCE
# "The extent to which a programme becomes institutionalised and
#  sustained over time" (system-level), and, for this register,
#  ASSET-level maintenance: whether equipment has a defined upkeep
#  schedule and how much of the stock is approaching or past its
#  useful life — the forward-looking sustainability risk the DAR
#  is meant to surface.
#
# NOTE: system-level Maintenance (e.g. "was refresher training
# institutionalised after donor transition?") is a programme-process
# question that this asset-level export cannot answer on its own —
# it requires the same external training/monitoring records flagged
# in R/05_adoption.R. What follows is the asset-level half of the
# Maintenance dimension.
# ============================================================

library(dplyr)

#' What proportion of assets have any defined maintenance schedule,
#' and how are those that do distributed across schedule frequency.
#'
#' @param df cleaned register
maintenance_schedule_summary <- function(df) {
  overall <- df %>%
    summarise(
      n_total = n(),
      n_with_schedule = sum(!is.na(maintenance_schedule)),
      pct_with_schedule = round(100 * n_with_schedule / n_total, 1)
    )

  by_frequency <- df %>%
    filter(!is.na(maintenance_schedule)) %>%
    count(maintenance_schedule, name = "n") %>%
    mutate(pct_of_scheduled = round(100 * n / sum(n), 1))

  list(overall = overall, by_frequency = by_frequency)
}

#' Asset-level useful-life status: how many registered assets have
#' already exceeded their approximate life span (a forward sustainability
#' / replacement-pipeline indicator), overall and by equipment type.
#'
#' Excludes records with a 0-year or missing life span, which are
#' data-entry artefacts rather than genuine "already expired" assets
#' (see check_unparsed(), flag = "implausible_life_span").
#'
#' @param df cleaned register
#' @param min_n minimum registered units per equipment type to report
lifespan_status_summary <- function(df, min_n = 20) {
  eligible <- df %>% filter(!is.na(life_span_exceeded))

  overall <- eligible %>%
    summarise(
      n_assessed = n(),
      n_exceeded = sum(life_span_exceeded),
      pct_exceeded = round(100 * n_exceeded / n_assessed, 1)
    )

  by_equipment <- eligible %>%
    group_by(equipment_type) %>%
    summarise(
      n_assessed = n(),
      n_exceeded = sum(life_span_exceeded),
      pct_exceeded = round(100 * n_exceeded / n_assessed, 1),
      .groups = "drop"
    ) %>%
    filter(n_assessed >= min_n) %>%
    arrange(desc(pct_exceeded))

  list(overall = overall, by_equipment = by_equipment)
}

#' Cross-tabulate life-span-exceeded status against present functional
#' status — checks whether "exceeded life span" is actually predictive
#' of "Condemn-able" in this register, or whether functional equipment
#' is being kept well past its nominal life span (a genuinely useful,
#' non-obvious sustainability finding either way).
#'
#' @param df cleaned register
lifespan_vs_status <- function(df) {
  df %>%
    filter(!is.na(life_span_exceeded), !is.na(present_status)) %>%
    count(life_span_exceeded, present_status) %>%
    group_by(life_span_exceeded) %>%
    mutate(pct = round(100 * n / sum(n), 1)) %>%
    ungroup()
}
