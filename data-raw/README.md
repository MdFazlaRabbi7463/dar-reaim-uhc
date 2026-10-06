# data-raw/ — provenance notes

## Source

`Fixed_Asset_Register.xlsx` (rename your export to this exact filename,
or update the path in `scripts/run_all.R` / `reports/results_section.Rmd`)
is exported from the **MOHFW Supply Chain Management Portal**, Digital
Asset Register (DAR) module, filtered as follows (printed in the
export's own header rows 1–9, preserved verbatim for audit):

- Division: All · District: All
- Type of Facility: **Upazila Health Complex** · Health Facility: All
- Department: All · Unit: All
- Present Status: All
- Procuring Entity: All
- Equipment: All
- Date filter: **User Data Entry Date**, End Date **09/09/2026** (no start date set — i.e. a full cumulative extract, not a period-bounded one)

At the time this pipeline was built, the extract contained **5,088
asset records across 406 uniquely-named facilities** (16 raw columns).
If you regenerate the extract, re-run `python3` (or R) exploration
before trusting the pipeline unchanged — a portal update could alter
column order, header row position, or the vocabulary of status/
procuring-entity/fund-source codes that `R/02_clean.R` parses against.
`import_dar_register()` will fail loudly (not silently mis-parse) if
the header row moves; `check_unparsed()` will flag, but not
automatically fix, new vocabulary values.

## Data-governance note — read before pushing this repository public

This file is a **government administrative asset register**: it
contains facility-identifiable equipment valuations, supplier names,
and serial numbers. Before publishing this repository (or this raw
file specifically) to a public GitHub remote:

1. Confirm with your DGHS/MOHFW data-governance point of contact
   whether this extract is cleared for public release in raw form.
2. If not cleared, keep `data-raw/*.xlsx` out of version control
   (see the project `.gitignore`, which already excludes it by
   default) and instead document *how a collaborator obtains their
   own copy* from the portal, as this file does.
3. The derived, cleaned outputs (`data/dar_clean.rds`, and the
   summary tables in `outputs/`) are aggregate/summary statistics and
   are typically lower-risk to share than the row-level raw export —
   but confirm this against your own data-governance policy rather
   than assuming it.

## Field dictionary (raw → parsed)

| Raw column | Parsed into | Notes |
|---|---|---|
| `sl` | *(dropped — row order artefact)* | |
| `facility` | `facility` | Kept as-is |
| `equipment` | `equipment_type` | 58 distinct categories in the source extract |
| `asset_tag_code_name` | `asset_tag`, `mh_code`, `asset_name` | `"EQBD##### MH##### <name>"` — 100% pattern match confirmed |
| `department_unit_location` | *(kept raw as `department_unit_location`)* | **Not** reliably structured — see `docs/REAIM_mapping.md` limitations |
| `date_of_acceptance_receipt_installation` | `acquisition_date`, `receipt_date`, `installation_date` | `"Acquisition: dd/mm/yyyy Receipt: dd/mm/yyyy Installation: dd/mm/yyyy"` |
| `present_status_last_date_of_warranty` | `present_status`, `warranty_end_date` | 5-level status vocabulary (see `DAR_STATUS_LEVELS` in `R/02_clean.R`) |
| `supplier_manufacturer_product_serial_no` | `supplier_manufacturer_raw` | Not further parsed — no reliable delimiter |
| `brand_model` | `brand_model_raw` | Not further parsed |
| `purchase_value_bdt_procuring_entity` | `purchase_value_bdt`, `procuring_entity` | Indian-style digit grouping (e.g. `"8,87,672"`) |
| `rate_of_depreciation_percent` | `depreciation_rate_pct` | |
| `country_of_origin_source_of_fund` | `country_of_origin`, `source_of_fund` | Split on a closed 12-code fund-source vocabulary (`DAR_FUND_CODES`), not on comma, because country names themselves may contain commas |
| `maintenance_schedule` | `maintenance_schedule` | `"(N/A)"` recoded to `NA` (not a 5th category) |
| `life_span_approx_year` | `life_span_years` | Contains implausible outliers in the raw data — see quality flags |
| `salvage_value` | `salvage_value_bdt` | |
| `remarks` | `remarks` | Free text; some entries in Bengali — ensure UTF-8 encoding throughout |

## upazila_division_lookup.csv

A **template only** — three columns (`facility`, `district`,
`division`), currently empty of rows beyond the header. Complete this
against authoritative LGD (Local Government Division) or BBS
administrative-boundary data before using `reach_by_division()`. Do
not attempt to derive it by parsing `department_unit_location`, which
is not consistently populated with location detail (see
`docs/REAIM_mapping.md`).
