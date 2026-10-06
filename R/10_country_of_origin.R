# ============================================================
# 10_country_of_origin.R
# Supplementary descriptive analysis — NOT one of the five RE-AIM
# dimensions. Analyses where registered equipment originates, which
# speaks to procurement diversity / donor dependency and pairs
# naturally with `source_of_fund` (see R/02_clean.R).
#
# IMPORTANT: country_of_origin is recorded on roughly two-thirds of
# records (see country_origin_completeness() below) — every summary
# here reports its denominator explicitly so you don't accidentally
# imply you know the origin of equipment you don't.
# ============================================================

library(dplyr)
library(ggplot2)

#' How complete is the country_of_origin field, overall
country_origin_completeness <- function(df) {
  df %>%
    summarise(
      n_total = n(),
      n_recorded = sum(!is.na(country_of_origin)),
      pct_recorded = round(100 * n_recorded / n_total, 1)
    )
}

#' Asset counts by country of origin
country_origin_summary <- function(df, top_n = NULL) {
  out <- df %>%
    filter(!is.na(country_of_origin)) %>%
    count(country_of_origin, name = "n") %>%
    mutate(pct_of_recorded = round(100 * n / sum(n), 1)) %>%
    arrange(desc(n))
  if (!is.null(top_n)) out <- head(out, top_n)
  out
}

#' Total asset value by country of origin
country_origin_value_summary <- function(df, top_n = NULL) {
  out <- df %>%
    filter(!is.na(country_of_origin)) %>%
    group_by(country_of_origin) %>%
    summarise(
      n = n(),
      total_value_bdt = sum(purchase_value_bdt, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    mutate(pct_of_recorded_value = round(100 * total_value_bdt / sum(total_value_bdt), 1)) %>%
    arrange(desc(total_value_bdt))
  if (!is.null(top_n)) out <- head(out, top_n)
  out
}

#' Functional status by country of origin
country_origin_status_summary <- function(df, min_n = 15) {
  df %>%
    filter(!is.na(country_of_origin), !is.na(present_status)) %>%
    group_by(country_of_origin) %>%
    summarise(
      n = n(),
      pct_functional = round(100 * mean(present_status == "Functional"), 1),
      pct_condemnable = round(100 * mean(present_status == "Condemn-able"), 1),
      .groups = "drop"
    ) %>%
    filter(n >= min_n) %>%
    arrange(desc(pct_condemnable))
}

#' Country of origin crossed with source of fund
country_origin_by_fund_source <- function(df, top_n_countries = 10) {
  top_countries <- country_origin_summary(df, top_n = top_n_countries)$country_of_origin
  
  df %>%
    filter(country_of_origin %in% top_countries, !is.na(source_of_fund)) %>%
    count(country_of_origin, source_of_fund, name = "n") %>%
    arrange(factor(country_of_origin, levels = top_countries), desc(n))
}

#' Bar chart: top countries by asset count
fig_top_countries <- function(df, top_n = 10, save = TRUE) {
  comp <- country_origin_completeness(df)
  
  full <- country_origin_summary(df)
  plot_df <- full %>%
    mutate(country_of_origin = if_else(
      row_number() <= top_n, country_of_origin, "Other"
    )) %>%
    group_by(country_of_origin) %>%
    summarise(n = sum(n), .groups = "drop") %>%
    arrange(desc(n))
  
  p <- ggplot(plot_df, aes(x = reorder(country_of_origin, n), y = n)) +
    geom_col(fill = "#2C5F8A") +
    coord_flip() +
    labs(
      title = paste0("Registered assets by country of origin (top ", top_n, ")"),
      subtitle = paste0(
        "Based on ", comp$n_recorded, " of ", comp$n_total,
        " records with country recorded (", comp$pct_recorded, "%)"
      ),
      x = NULL, y = "Number of assets"
    ) +
    theme_minimal(base_size = 12)
  
  if (save && exists(".save_figure")) {
    .save_figure(p, "fig5_top_countries")
  }
  p
}
