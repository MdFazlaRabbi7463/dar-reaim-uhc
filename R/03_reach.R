# ============================================================
# 03_reach.R
# RE-AIM — REACH
# "The absolute number, proportion, and representativeness of
#  settings/individuals who are willing to participate."
# Here: the proportion of sanctioned UHCs that digitised at least one
# asset record in the DAR, and the volume/value of what was digitised.
# ============================================================

library(dplyr)

#' National-level Reach summary
#'
#' @param df cleaned register (output of clean_dar_register())
#' @param total_uhc total sanctioned Upazila Health Complexes nationally.
#'   Defaults to 429 (DGHS administrative count at time of writing) —
#'   pass the figure current at your reporting date explicitly rather
#'   than relying on the default, since this denominator changes as
#'   new Upazilas are gazetted.
#' @return one-row tibble of Reach indicators
reach_summary <- function(df, total_uhc = 429) {
  n_facilities <- n_distinct(df$facility)

  tibble(
    total_sanctioned_uhc      = total_uhc,
    n_facilities_reporting    = n_facilities,
    pct_facilities_reporting  = round(100 * n_facilities / total_uhc, 1),
    n_assets_digitised        = nrow(df),
    total_asset_value_bdt     = sum(df$purchase_value_bdt, na.rm = TRUE),
    mean_assets_per_facility  = round(nrow(df) / n_facilities, 1),
    median_assets_per_facility = median(
      as.numeric(table(df$facility)), na.rm = TRUE
    )
  )
}

#' Reach broken down by administrative division/district
#'
#' Requires an external facility -> district -> division lookup table,
#' because the portal export does not reliably carry district/division
#' as a discrete field (it is embedded, inconsistently, inside the
#' free-text "Department/Unit/Location" column — see
#' docs/REAIM_mapping.md, "Known data limitations"). Supply
#' `data-raw/upazila_division_lookup.csv` (template provided; must be
#' completed against LGD/BBS administrative boundary data before use).
#'
#' @param df cleaned register
#' @param lookup tibble with columns facility, district, division
#' @return tibble of facility/asset counts by division
reach_by_division <- function(df, lookup) {
  stopifnot(all(c("facility", "district", "division") %in% names(lookup)))

  joined <- df %>%
    left_join(lookup, by = "facility")

  unmatched <- joined %>% filter(is.na(division)) %>% distinct(facility)
  if (nrow(unmatched) > 0) {
    warning(
      nrow(unmatched), " facilities in the register have no match in ",
      "the division lookup table and will be reported as 'Unmatched'. ",
      "Run `print(unmatched)` to see which."
    )
  }

  joined %>%
    mutate(division = tidyr::replace_na(division, "Unmatched")) %>%
    group_by(division) %>%
    summarise(
      n_facilities_reporting = n_distinct(facility),
      n_assets_digitised     = n(),
      total_asset_value_bdt  = sum(purchase_value_bdt, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    arrange(desc(n_facilities_reporting))
}
