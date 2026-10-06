# ============================================================
# 05_adoption.R
# RE-AIM — ADOPTION
# "The absolute number, proportion, and representativeness of settings
#  AND staff who initiate a programme."
#
# IMPORTANT LIMITATION — READ BEFORE USING THIS SCRIPT
# ------------------------------------------------------------
# The Fixed Asset Register export is an ASSET-level extract. It does
# not contain staff/personnel fields (who was trained, which role
# entered data, training dates), which is what full RE-AIM Adoption
# reporting needs (e.g. "858 personnel trained, including RMOs and
# Storekeepers"). That information lives in a separate
# training/HR-system export and must be supplied and joined
# separately — it is NOT fabricated or estimated here.
#
# What this script DOES provide are facility-level ADOPTION PROXIES
# computable from the register alone: which facilities have started
# using the DAR at all, and how thoroughly (depth of digitisation),
# which is a legitimate (if partial) adoption signal and a reasonable
# stand-in until personnel data is linked.
# ============================================================

library(dplyr)

#' Facility-level adoption proxy: which facilities are represented in
#' the register, and how many records each has contributed.
#'
#' @param df cleaned register
#' @return tibble: facility, n_assets, adoption_depth_tercile
adoption_proxy_by_facility <- function(df) {
  df %>%
    count(facility, name = "n_assets") %>%
    mutate(
      adoption_depth_tercile = ntile(n_assets, 3),
      adoption_depth_tercile = factor(
        adoption_depth_tercile, levels = 1:3,
        labels = c("Low", "Medium", "High")
      )
    ) %>%
    arrange(desc(n_assets))
}

#' Distribution summary of records-per-facility — a quick way to see
#' whether adoption is broad-but-shallow (many facilities, few assets
#' each) or narrow-but-deep (few facilities doing thorough entry).
#'
#' @param df cleaned register
adoption_depth_summary <- function(df) {
  per_facility <- df %>% count(facility, name = "n_assets")
  tibble(
    n_facilities = nrow(per_facility),
    min_assets   = min(per_facility$n_assets),
    p25_assets   = quantile(per_facility$n_assets, 0.25),
    median_assets = median(per_facility$n_assets),
    p75_assets   = quantile(per_facility$n_assets, 0.75),
    max_assets   = max(per_facility$n_assets)
  )
}

#' Join externally-supplied personnel/training data onto facility-level
#' adoption, once available. Left as an explicit, documented join point
#' rather than a working default, so the pipeline never silently
#' reports personnel numbers it has no evidence for.
#'
#' @param adoption_proxy output of adoption_proxy_by_facility()
#' @param training_data tibble with (at minimum) columns facility,
#'   n_personnel_trained, cadre — from the DGHS training register
#' @return joined tibble; errors loudly if training_data is missing
#'   required columns, rather than silently returning NAs
join_training_data <- function(adoption_proxy, training_data) {
  required <- c("facility", "n_personnel_trained", "cadre")
  missing_cols <- setdiff(required, names(training_data))
  if (length(missing_cols) > 0) {
    stop(
      "training_data is missing required column(s): ",
      paste(missing_cols, collapse = ", "),
      ". Adoption reporting on personnel/cadre requires this external ",
      "file — see R/05_adoption.R header for why it cannot be derived ",
      "from the asset register alone."
    )
  }
  adoption_proxy %>% left_join(training_data, by = "facility")
}
