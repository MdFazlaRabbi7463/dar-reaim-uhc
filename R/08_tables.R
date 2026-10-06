# ============================================================
# 08_tables.R
# Manuscript-ready tables (gt), one per RE-AIM dimension, saved as
# both .docx (paste into the manuscript) and .png (quick preview).
# ============================================================

library(gt)
library(dplyr)

.save_table <- function(gt_tbl, name, dir = "outputs/tables") {
  if (!dir.exists(dir)) dir.create(dir, recursive = TRUE)
  gtsave(gt_tbl, file.path(dir, paste0(name, ".docx")))
  gtsave(gt_tbl, file.path(dir, paste0(name, ".png")))
  invisible(gt_tbl)
}

#' Table 1 — Reach
table_reach <- function(reach_df, save = TRUE) {
  tbl <- reach_df %>%
    tidyr::pivot_longer(everything(), names_to = "Indicator", values_to = "Value") %>%
    mutate(Indicator = c(
      "Total sanctioned UHCs (denominator)",
      "UHCs with \u2265 1 digitised asset record",
      "Facilities reporting (%)",
      "Total assets digitised",
      "Total digitised asset value (BDT)",
      "Mean assets per facility",
      "Median assets per facility"
    )) %>%
    gt() %>%
    tab_header(title = "Table 1. Reach of the Digital Asset Register") %>%
    fmt_number(columns = Value, rows = Indicator == "Total digitised asset value (BDT)",
               decimals = 0, use_seps = TRUE) %>%
    cols_align(align = "right", columns = Value)
  if (save) .save_table(tbl, "table1_reach")
  tbl
}

#' Table 2 — Effectiveness by equipment category
table_effectiveness <- function(effectiveness_by_equip_df, save = TRUE) {
  tbl <- effectiveness_by_equip_df %>%
    tidyr::pivot_wider(
      id_cols = equipment_type, names_from = present_status,
      values_from = pct, values_fill = 0
    ) %>%
    gt(rowname_col = "equipment_type") %>%
    tab_header(title = "Table 2. Functional status by equipment category (%)",
               subtitle = "Equipment types with \u2265 20 registered units") %>%
    fmt_number(columns = -equipment_type, decimals = 1)
  if (save) .save_table(tbl, "table2_effectiveness_by_equipment")
  tbl
}

#' Table 3 — Implementation (data completeness)
table_implementation <- function(completeness_df, save = TRUE) {
  tbl <- completeness_df %>%
    select(field, n_total, n_present, pct_present) %>%
    gt() %>%
    tab_header(title = "Table 3. Field-level data completeness (implementation fidelity)") %>%
    cols_label(
      field = "Field", n_total = "N records", n_present = "N complete",
      pct_present = "% complete"
    ) %>%
    fmt_number(columns = pct_present, decimals = 1)
  if (save) .save_table(tbl, "table3_implementation_completeness")
  tbl
}

#' Table 4 — Maintenance / sustainability
table_maintenance <- function(schedule_summary, lifespan_summary, save = TRUE) {
  tbl <- bind_rows(
    schedule_summary$overall %>%
      transmute(Indicator = "Assets with a defined maintenance schedule",
                Value = paste0(n_with_schedule, "/", n_total, " (", pct_with_schedule, "%)")),
    lifespan_summary$overall %>%
      transmute(Indicator = "Assets past approximate useful life span",
                Value = paste0(n_exceeded, "/", n_assessed, " (", pct_exceeded, "%)"))
  ) %>%
    gt() %>%
    tab_header(title = "Table 4. Maintenance and sustainability indicators")
  if (save) .save_table(tbl, "table4_maintenance")
  tbl
}
