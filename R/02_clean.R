# ============================================================
# 02_clean.R
# Parse the portal's concatenated columns into analysis-ready fields.
#
# The raw export packs several logical fields into single columns
# (e.g. "Purchase Value (BDT)/ Procuring Entity" -> one string like
# "8,87,672 CMSD"). Every regex below was derived empirically against
# the full 5,088-row export and verified to have zero unmatched rows
# at the time this pipeline was written (see tests/testthat and the
# data provenance note in data-raw/README.md). If a future DAR export
# introduces a new status label, procuring-entity code, or
# source-of-fund code that isn't in the vocabularies below, the
# relevant parser will return NA rather than a wrong value, and
# check_unparsed() (below) will flag it — treat that as a signal to
# update the vocabulary, not a bug to silence.
# ============================================================

library(dplyr)
library(stringr)
library(tidyr)

# ---- Closed vocabularies confirmed against the 2026-09-09 export ----
# (Bangladesh MOHFW Supply Chain Management Portal, DAR module)

DAR_STATUS_LEVELS <- c("Functional", "Condemn-able", "Not Installed",
                        "Not in Use", "Not Working")

DAR_FUND_CODES <- c("GOB-Rev", "GOB-Dev", "DPA", "Global Fund",
                     "RPA(GOB)", "RPA(JICA)", "UNICEF", "USAID",
                     "WHO", "UNFPA", "IDA", "KfW")

# Regex-escaped counterpart of DAR_FUND_CODES, maintained by hand
# (deliberately NOT auto-escaped at runtime — a paste()/str_replace_all()
# construction to escape "(" and ")" is easy to get subtly wrong and hard
# to eyeball-verify; a flat, explicit vector is not). If you add a new
# fund-source code to DAR_FUND_CODES above, add its escaped form here too
# — tests/testthat/test-02_clean.R checks the two vectors stay the same
# length as a tripwire against forgetting.
DAR_FUND_CODES_ESCAPED <- c("GOB-Rev", "GOB-Dev", "DPA", "Global Fund",
                             "RPA\\(GOB\\)", "RPA\\(JICA\\)", "UNICEF",
                             "USAID", "WHO", "UNFPA", "IDA", "KfW")

# Longest-first so "RPA(JICA)" isn't partially swallowed by a shorter
# alternative when matching the end of the string.
.fund_code_regex <- paste0(
  "(", paste(DAR_FUND_CODES_ESCAPED[order(-nchar(DAR_FUND_CODES))], collapse = "|"),
  ")$"
)

#' Clean a raw, freshly-imported DAR register into analysis-ready form
#'
#' @param raw tibble from import_dar_register()
#' @return tibble with one row per asset and clearly separated fields
clean_dar_register <- function(raw) {

  raw %>%
    mutate(
      row_id = row_number(),

      # -- Facility / equipment (already single-purpose columns) -----
      facility = str_trim(facility),
      equipment_type = str_trim(equipment),

      # -- Asset Tag/Code/Name: "EQBD11701 MH01698 X-Ray Machine- C-Arm"
      .asset_tag_parts = str_match(
        asset_tag_code_name, "^(EQBD\\S+)\\s+(MH\\S+)\\s+(.*)$"
      ),
      asset_tag   = .asset_tag_parts[, 2],
      mh_code     = .asset_tag_parts[, 3],
      asset_name  = str_trim(.asset_tag_parts[, 4]),

      # -- Date of Acceptance/Receipt/Installation:
      #    "Acquisition: dd/mm/yyyy Receipt: dd/mm/yyyy Installation: dd/mm/yyyy"
      .date_parts = str_match(
        date_of_acceptance_receipt_installation,
        "^Acquisition:\\s*([0-9/]*)\\s*Receipt:\\s*([0-9/]*)\\s*Installation:\\s*([0-9/]*)\\s*$"
      ),
      acquisition_date  = parse_ddmmyyyy(.date_parts[, 2]),
      receipt_date      = parse_ddmmyyyy(.date_parts[, 3]),
      installation_date = parse_ddmmyyyy(.date_parts[, 4]),

      # -- Present Status/Last date of Warranty:
      #    "Functional 10/09/2025" / "Condemn-able 29/10/2012" / "Not Installed"
      .status_parts = str_match(
        present_status_last_date_of_warranty,
        "^(Functional|Condemn-able|Not Installed|Not in Use|Not Working)\\s*([0-9/]*)\\s*$"
      ),
      present_status = factor(.status_parts[, 2], levels = DAR_STATUS_LEVELS),
      warranty_end_date = parse_ddmmyyyy(.status_parts[, 3]),

      # -- Supplier/Manufacturer/Product Serial No: left as free text.
      #    This field mixes supplier name, manufacturer name, and
      #    (inconsistently) a repeated location string; it does not
      #    have a reliable delimiter and is NOT split further here.
      #    See docs/REAIM_mapping.md, "Known data limitations".
      supplier_manufacturer_raw = str_trim(supplier_manufacturer_product_serial_no),

      brand_model_raw = str_trim(brand_model),

      # -- Purchase Value (BDT)/ Procuring Entity: "8,87,672 CMSD"
      .value_parts = str_match(
        purchase_value_bdt_procuring_entity, "^([0-9,]+)\\s*(.*)$"
      ),
      purchase_value_bdt = parse_bdt(.value_parts[, 2]),
      procuring_entity    = na_if(str_trim(.value_parts[, 3]), ""),

      depreciation_rate_pct = as.numeric(rate_of_depreciation_percent),

      # -- Country of Origin/ Source of Fund: "China GOB-Rev" /
      #    "Korea, Republic of GOB-Rev" (country names may contain commas,
      #    so we anchor on the closed set of fund-source codes instead
      #    of splitting on the comma).
      source_of_fund = str_extract(country_of_origin_source_of_fund, .fund_code_regex),
      country_of_origin = str_trim(str_remove(
        country_of_origin_source_of_fund, .fund_code_regex
      )),

      # -- Maintenance schedule: "(N/A)" is a placeholder for "none
      #    defined", not a fifth schedule category.
      maintenance_schedule = na_if(str_trim(maintenance_schedule), "(N/A)"),
      maintenance_schedule = factor(
        maintenance_schedule,
        levels = c("Monthly", "Quarterly", "Half-Yearly", "Yearly")
      ),

      life_span_years  = as.numeric(life_span_approx_year),
      salvage_value_bdt = parse_bdt(salvage_value),

      remarks = na_if(str_trim(remarks), ""),

      # -- Derived fields -------------------------------------------
      asset_age_years = as.numeric(
        difftime(project_reference_date(), acquisition_date, units = "days")
      ) / 365.25,
      life_span_exceeded = case_when(
        is.na(asset_age_years) | is.na(life_span_years) ~ NA,
        life_span_years <= 0 ~ NA,             # 0-year life span is a
                                                # data-entry artefact,
                                                # not a real value
        TRUE ~ asset_age_years > life_span_years
      )
    ) %>%
    select(-starts_with(".")) %>%
    relocate(row_id)
}

#' Sanity-check the cleaned register for parsing failures and
#' implausible values. Run this immediately after clean_dar_register()
#' in every pipeline execution — never silently ship a cleaned dataset
#' that hasn't passed this check (STaRI item 12: unanticipated
#' implementation-outcome changes / data-quality issues encountered).
#'
#' @return tibble of flagged rows with a `flag` column; zero rows if clean
check_unparsed <- function(df) {
  bind_rows(
    df %>% filter(is.na(asset_tag) & !is.na(asset_tag_code_name)) %>%
      mutate(flag = "asset_tag_unparsed"),
    df %>% filter(is.na(present_status)) %>%
      mutate(flag = "status_unparsed"),
    df %>% filter(!is.na(country_of_origin_source_of_fund) & is.na(source_of_fund)) %>%
      mutate(flag = "fund_code_unrecognised"),
    df %>% filter(!is.na(life_span_years) & (life_span_years <= 0 | life_span_years > 100)) %>%
      mutate(flag = "implausible_life_span"),
    df %>% filter(purchase_value_bdt == 0) %>%
      mutate(flag = "zero_purchase_value"),
    df %>%
      filter(!is.na(asset_tag)) %>%
      filter(duplicated(asset_tag) | duplicated(asset_tag, fromLast = TRUE)) %>%
      mutate(flag = "duplicate_asset_tag")
  ) %>%
    select(row_id, facility, equipment_type, flag, everything())
}
