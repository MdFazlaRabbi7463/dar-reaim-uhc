# ============================================================
# 09_figures.R
# Manuscript figures (ggplot2), saved as 300dpi PNG + editable PDF.
# ============================================================

library(ggplot2)
library(dplyr)

.save_figure <- function(plot, name, dir = "outputs/figures", width = 7, height = 5) {
  if (!dir.exists(dir)) dir.create(dir, recursive = TRUE)
  ggsave(file.path(dir, paste0(name, ".png")), plot, width = width, height = height, dpi = 300)
  ggsave(file.path(dir, paste0(name, ".pdf")), plot, width = width, height = height)
  invisible(plot)
}

#' Figure 1 — National functional-status distribution (Effectiveness)
fig_status_distribution <- function(effectiveness_df, save = TRUE) {
  p <- ggplot(effectiveness_df, aes(x = reorder(present_status, n), y = n)) +
    geom_col(fill = "#2C5F8A") +
    geom_text(aes(label = paste0(pct, "%")), hjust = -0.15, size = 3.5) +
    coord_flip() +
    scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
    labs(
      title = "Functional status of digitised medical equipment (n = %d)" |>
        sprintf(sum(effectiveness_df$n)),
      x = NULL, y = "Number of assets"
    ) +
    theme_minimal(base_size = 12)
  if (save) .save_figure(p, "fig1_status_distribution")
  p
}

#' Figure 2 — Condemn-able rate by equipment category (Effectiveness)
fig_condemnable_ranking <- function(condemnable_df, top_n = 15, save = TRUE) {
  plot_df <- condemnable_df %>% slice_max(pct_condemnable, n = top_n)
  p <- ggplot(plot_df, aes(x = reorder(equipment_type, pct_condemnable), y = pct_condemnable)) +
    geom_col(fill = "#B23A48") +
    coord_flip() +
    labs(
      title = paste0("Condemn-able rate by equipment category (top ", top_n, ")"),
      subtitle = "Equipment types with \u2265 20 registered units",
      x = NULL, y = "% condemn-able"
    ) +
    theme_minimal(base_size = 12)
  if (save) .save_figure(p, "fig2_condemnable_ranking")
  p
}

#' Figure 3 — Field-level data completeness (Implementation)
fig_completeness <- function(completeness_df, save = TRUE) {
  p <- ggplot(completeness_df, aes(x = reorder(field, pct_present), y = pct_present)) +
    geom_col(fill = "#4C8C4A") +
    geom_hline(yintercept = 90, linetype = "dashed", colour = "grey40") +
    coord_flip() +
    labs(
      title = "Field-level data completeness across the register",
      subtitle = "Dashed line = 90% completeness reference",
      x = NULL, y = "% complete"
    ) +
    theme_minimal(base_size = 12)
  if (save) .save_figure(p, "fig3_completeness")
  p
}

#' Figure 4 — Asset age vs. approximate life span (Maintenance)
fig_age_vs_lifespan <- function(df, save = TRUE) {
  plot_df <- df %>% filter(!is.na(life_span_exceeded))
  p <- ggplot(plot_df, aes(x = asset_age_years, fill = life_span_exceeded)) +
    geom_histogram(binwidth = 1, boundary = 0) +
    scale_fill_manual(
      values = c(`FALSE` = "#2C5F8A", `TRUE` = "#B23A48"),
      labels = c("Within life span", "Life span exceeded"),
      name = NULL
    ) +
    labs(
      title = "Asset age relative to approximate useful life span",
      x = "Asset age (years)", y = "Number of assets"
    ) +
    theme_minimal(base_size = 12) +
    theme(legend.position = "top")
  if (save) .save_figure(p, "fig4_age_vs_lifespan")
  p
}
