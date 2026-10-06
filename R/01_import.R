# ============================================================
# 01_import.R
# Import the raw MOHFW Supply Chain Management Portal export.
#
# The export is not a tidy spreadsheet: rows 1-10 are a report header
# (filter parameters printed by the portal), and the true column
# header sits on row 11 ("SL." ... "Remarks"). This function isolates
# that quirk so nothing downstream has to know about it.
# ============================================================

library(readxl)
library(dplyr)
library(janitor)

#' Import a raw Fixed Asset Register export from the DAR portal
#'
#' @param path path to the .xlsx export
#' @param sheet sheet name or index (default 1)
#' @return a tibble with the 16 original portal columns, column names
#'   cleaned to snake_case but VALUES left untouched (all further
#'   parsing happens in 02_clean.R, kept separate so raw import can be
#'   unit-tested independently of parsing logic)
import_dar_register <- function(path, sheet = 1) {

  stopifnot(file.exists(path))

  # Confirm the header really is on row 11 before trusting the skip=10
  # default — export formats from government portals can change
  # without notice, and a silent off-by-one here would corrupt every
  # downstream number.
  probe <- read_excel(path, sheet = sheet, n_max = 15, col_names = FALSE)
  header_row <- which(probe[[1]] == "SL.")
  if (length(header_row) != 1) {
    stop(
      "Could not locate the 'SL.' header row in the first 15 rows of ",
      path, ". The portal export format may have changed — inspect ",
      "the file manually and update import_dar_register() accordingly."
    )
  }

  raw <- read_excel(
    path,
    sheet     = sheet,
    skip      = header_row - 1,
    col_types = "text"   # import everything as text; 02_clean.R parses
                          # each field explicitly and deliberately, so
                          # we do not want readxl guessing types (it
                          # mis-guesses the BDT/date hybrid columns).
  )

  raw <- janitor::clean_names(raw)

  # Drop fully-blank trailing rows some portal exports append.
  raw <- raw %>% filter(!if_all(everything(), is.na))

  # janitor::clean_names() output is deterministic but depends on the
  # installed {snakecase} version's transliteration rules (e.g. whether
  # "%" becomes "percent"). 02_clean.R references these exact names —
  # fail loudly here, with a clear diagnostic, rather than have a
  # renamed column surface later as a confusing NA cascade.
  expected_cols <- c(
    "sl", "facility", "equipment", "asset_tag_code_name",
    "department_unit_location", "date_of_acceptance_receipt_installation",
    "present_status_last_date_of_warranty",
    "supplier_manufacturer_product_serial_no", "brand_model",
    "purchase_value_bdt_procuring_entity", "rate_of_depreciation_percent",
    "country_of_origin_source_of_fund", "maintenance_schedule",
    "life_span_approx_year", "salvage_value", "remarks"
  )
  missing_expected <- setdiff(expected_cols, names(raw))
  if (length(missing_expected) > 0) {
    stop(
      "janitor::clean_names() produced different column names than ",
      "R/02_clean.R expects (missing: ", paste(missing_expected, collapse = ", "),
      "). Run `names(import_dar_register(path))` interactively, compare ",
      "against `expected_cols` in R/01_import.R, and update either the ",
      "{janitor}/{snakecase} version pin or the column references in ",
      "R/02_clean.R accordingly."
    )
  }

  attr(raw, "source_file")   <- basename(path)
  attr(raw, "import_run_at") <- Sys.time()
  raw
}

#' Print a short provenance note — call this right after import so the
#' console log of every pipeline run records exactly which file and
#' how many rows were read (STaRI item 8b: implementation as delivered).
log_import_provenance <- function(df) {
  message(sprintf(
    "Imported %s: %d records, %d columns, at %s",
    attr(df, "source_file")   %||% "unknown file",
    nrow(df), ncol(df),
    format(attr(df, "import_run_at") %||% Sys.time(), "%Y-%m-%d %H:%M")
  ))
  invisible(df)
}
