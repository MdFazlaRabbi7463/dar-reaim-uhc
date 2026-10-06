# ============================================================
# scripts/run_all.R
#
# Reproduces the full RE-AIM results pipeline from the raw DAR export
# through to manuscript tables/figures and a console-printed results
# summary. Run from the repository root:
#
#   Rscript scripts/run_all.R
#
# or, interactively, after opening dar-reaim-uhc.Rproj:
#
#   source("scripts/run_all.R")
# ============================================================

library(here)

# ---- 0. Source the pipeline (order matters: 00 before 02, etc.) ----
invisible(lapply(
  sort(list.files(here("R"), pattern = "\\.R$", full.names = TRUE)),
  source
))

# ---- 1. Import + clean --------------------------------------------
raw_path <- here("data-raw", "Fixed_Asset_Register.xlsx")
raw   <- import_dar_register(raw_path) |> log_import_provenance()
clean <- clean_dar_register(raw)

quality_flags <- check_unparsed(clean)
message(sprintf(
  "Data-quality check: %d/%d records (%.2f%%) flagged for review.",
  nrow(quality_flags), nrow(clean), 100 * nrow(quality_flags) / nrow(clean)
))
readr::write_csv(quality_flags, here("outputs", "quality_flags.csv"))

saveRDS(clean, here("data", "dar_clean.rds"))

# ---- 2. RE-AIM metrics ----------------------------------------------
reach          <- reach_summary(clean, total_uhc = 429)
effectiveness  <- effectiveness_summary(clean)
eff_by_equip   <- effectiveness_by_equipment(clean)
condemnable    <- condemnable_ranking(clean)
value_status   <- value_by_status(clean)

adoption_depth <- adoption_depth_summary(clean)
adoption_prox  <- adoption_proxy_by_facility(clean)

completeness_tbl <- implementation_completeness(clean)
date_trio        <- date_trio_completeness(clean)

maint_schedule <- maintenance_schedule_summary(clean)
lifespan       <- lifespan_status_summary(clean)
lifespan_cross <- lifespan_vs_status(clean)

# ---- 3. Tables + figures -------------------------------------------
table_reach(reach)
table_effectiveness(eff_by_equip)
table_implementation(completeness_tbl)
table_maintenance(maint_schedule, lifespan)

fig_status_distribution(effectiveness)
fig_condemnable_ranking(condemnable)
fig_completeness(completeness_tbl)
fig_age_vs_lifespan(clean)

# ---- 4. Console results summary (mirrors reports/results_section.Rmd) --
cat("\n==================== RESULTS SUMMARY ====================\n")

cat(sprintf(
  "Reach: %d of %d sanctioned UHCs (%s) had \u2265 1 digitised asset record, totalling %d assets valued at %s.\n",
  reach$n_facilities_reporting, reach$total_sanctioned_uhc,
  fmt_pct(reach$n_facilities_reporting, reach$total_sanctioned_uhc),
  reach$n_assets_digitised, fmt_crore(reach$total_asset_value_bdt)
))

func_row <- effectiveness |> dplyr::filter(present_status == "Functional")
cond_row <- effectiveness |> dplyr::filter(present_status == "Condemn-able")
cat(sprintf(
  "Effectiveness: %s of registered assets were functional; %s were condemn-able.\n",
  paste0(func_row$pct, "%"), paste0(cond_row$pct, "%")
))

cat(sprintf(
  "Adoption (proxy): median of %s assets digitised per reporting facility (IQR %s\u2013%s).\n",
  adoption_depth$median_assets, adoption_depth$p25_assets, adoption_depth$p75_assets
))

cat(sprintf(
  "Implementation: least-complete field was '%s' (%s%% complete); %s of dated records had all three acquisition/receipt/installation dates recorded.\n",
  completeness_tbl$field[1], completeness_tbl$pct_present[1],
  paste0(date_trio$pct_all_three_dates_present, "%")
))

cat(sprintf(
  "Maintenance: %s of assets had a defined maintenance schedule; %s had exceeded their approximate useful life span.\n",
  paste0(maint_schedule$overall$pct_with_schedule, "%"),
  paste0(lifespan$overall$pct_exceeded, "%")
))

cat("===========================================================\n\n")
message("Tables written to outputs/tables/, figures to outputs/figures/.")
message("Render reports/results_section.Rmd for the full narrative Results section.")
