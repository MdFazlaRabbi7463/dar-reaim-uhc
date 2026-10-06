# TIDieR checklist — Digital Asset Register (DAR)

Template for Intervention Description and Replication (Hoffmann et al.,
2014, *BMJ*), completed for the DAR as the intervention being evaluated.
Column 3 points to where in this repository (or in the wider study
protocol/manuscript) the corresponding evidence lives, so a reader can
verify each item rather than take it on faith.

| # | Item | Description | Evidence location |
|---|---|---|---|
| 1 | Brief name | Web-based Digital Asset Register (DAR), MOHFW Supply Chain Management Portal | `README.md` §Background |
| 2 | Why | Rationale: fragmented, paper-based UHC equipment registers limited visibility of status, maintenance needs, and procurement priorities | Manuscript Introduction *(not duplicated here — see manuscript)* |
| 3 | What (materials) | Web portal + structured data-entry fields per asset (facility, equipment, tag/code, department/location, acquisition/receipt/installation dates, status/warranty, supplier/manufacturer, brand/model, purchase value, depreciation rate, country of origin/source of fund, maintenance schedule, life span, salvage value, remarks) | `data-raw/README.md` (field-by-field description), `R/02_clean.R` (how each field is parsed) |
| 4 | What (procedures) | Facility-level data entry into DAR by designated staff (role-based accountability), with divisional coordination | *Requires linkage to process/training documentation — not contained in the asset export; see `docs/REAIM_mapping.md`, Adoption limitation* |
| 5 | Who provided | Facility-level personnel (e.g., Residential Medical Officers, Storekeepers) per prior programme reporting | *External training register required — see `R/05_adoption.R`* |
| 6 | How | Web-based portal entry; ongoing WhatsApp-supported monitoring per prior programme reporting | *External monitoring documentation required, not in this export* |
| 7 | Where | All sanctioned Upazila Health Complexes nationally (8 divisions) | `R/03_reach.R::reach_by_division()` once lookup table is completed |
| 8 | When/how much | Extract date printed in portal header: **09/09/2026** (`data-raw/Fixed_Asset_Register.xlsx`, header rows 1–9); dose/frequency of monitoring activity not contained in this export | `data-raw/README.md` |
| 9 | Tailoring | Not assessed in this dataset | — |
| 10 | Modifications | Not assessed in this dataset (would require comparing successive extracts — see `docs/REAIM_mapping.md`, "single cross-sectional extract" limitation) | — |
| 11 | How well (planned) | Planned fidelity criteria (e.g., completeness targets, mandatory fields) not documented in this export | *Refer to DAR SOP/protocol document, if available* |
| 12 | How well (actual) | **This is what the R pipeline in this repo directly measures**: field-level completeness (Table 3), date-trio completeness, data-quality flag rate | `R/06_implementation.R`, Table 3, Figure 3 |

**Bottom line for authors:** items 1, 3, 8, 12 are directly evidenced by this repository. Items 4, 5, 6, 9, 10, 11 describe the *programme* (training, monitoring, rollout process) rather than the *register's data*, and must be sourced from implementation-monitoring reports/protocol documents, not fabricated from the asset export — flag this explicitly in the manuscript's Methods if those sources are cited elsewhere.
