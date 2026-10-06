# Digital Asset Register — RE-AIM Evaluation

Reproducible analysis pipeline for the results section of *"Scaling a
Digital Asset Register Across Upazila Health Complexes in Bangladesh:
A National Implementation Research Study Using the RE-AIM Framework"*
(Md. Fazla Rabbi, Directorate General of Health Services, Ministry of
Health and Family Welfare, Bangladesh).

This repository turns the raw DAR portal export into the manuscript's
Results section — tables, figures, and a fully reproducible narrative
— organised around the five RE-AIM dimensions (**R**each,
**E**ffectiveness, **A**doption, **I**mplementation, **M**aintenance),
and cross-referenced against the **TIDieR** and **STaRI** reporting
checklists (see `docs/`).

## Quick start

```r
# 1. Install dependencies (creates/uses a project-local library)
renv::restore()

# 2. Place your own export at data-raw/Fixed_Asset_Register.xlsx
#    (see data-raw/README.md for provenance/format notes and a
#    data-governance note before committing this file anywhere public)

# 3. Run the full pipeline
source("scripts/run_all.R")

# 4. Knit the narrative Results section
rmarkdown::render("reports/results_section.Rmd")
```

Or from a shell: `Rscript scripts/run_all.R`.

## Repository structure

```
dar-reaim-uhc/
├── data-raw/                 Raw portal export + provenance notes (see data-governance note)
│   ├── Fixed_Asset_Register.xlsx
│   ├── upazila_division_lookup.csv   (template — complete before use)
│   └── README.md             Field dictionary, extract scope, data governance
├── data/                     Generated — cleaned analysis dataset (.rds)
├── R/                        Pipeline, one script per pipeline stage
│   ├── 00_utils.R            Shared helpers (currency/date parsing, formatting)
│   ├── 01_import.R           Raw import (handles the portal's 10-row report header)
│   ├── 02_clean.R            Parses concatenated columns into analysis fields
│   ├── 03_reach.R            RE-AIM: Reach
│   ├── 04_effectiveness.R    RE-AIM: Effectiveness
│   ├── 05_adoption.R         RE-AIM: Adoption (facility-level proxy; documented limitation)
│   ├── 06_implementation.R   RE-AIM: Implementation (data completeness/fidelity)
│   ├── 07_maintenance.R      RE-AIM: Maintenance (asset life span, schedules)
│   ├── 08_tables.R           gt tables for the manuscript
│   └── 09_figures.R          ggplot2 figures for the manuscript
├── scripts/
│   └── run_all.R             Master script: import → clean → metrics → tables/figures
├── reports/
│   └── results_section.Rmd   Knits the narrative Results section with inline stats
├── outputs/                  Generated — tables/, figures/, quality_flags.csv
├── docs/
│   ├── REAIM_mapping.md      Every dimension → data fields → function → output → limitation
│   ├── TIDieR_checklist.md   Intervention description, mapped to evidence
│   └── STaRI_checklist.md    Implementation-study reporting, mapped to evidence
├── tests/testthat/           Unit tests for the field-parsing logic
└── .github/workflows/        CI: runs the pipeline + renders the Results section on push
```

## Background

Under the 4th Health, Population and Nutrition Sector Program, DGHS's
Management Information System division implemented a web-based
Digital Asset Register to replace fragmented, paper-based equipment
registers at Upazila Health Complexes. This repository evaluates the
national rollout using the RE-AIM implementation framework, drawing on
a structured extract from the DAR platform itself.

## Reproducibility notes

- **Deterministic parsing, not guesswork.** Every regex in
  `R/02_clean.R` was derived empirically against the full export and
  verified to have zero unmatched rows at the time of writing (see
  `tests/testthat/test-02_clean.R`). If a future export introduces new
  vocabulary (a new status label, fund-source code, etc.), parsers
  return `NA` and `check_unparsed()` flags it — nothing is silently
  mis-parsed.
- **Partial dimensions are documented, not filled in.** RE-AIM
  Adoption (staff/personnel-level) and system-level Maintenance
  (institutionalisation of training/monitoring) require data this
  asset-level export does not contain. `docs/REAIM_mapping.md` states
  exactly what is and is not covered, dimension by dimension — read it
  before writing the manuscript's Adoption/Maintenance paragraphs.
- **No hand-entered numbers.** `reports/results_section.Rmd` computes
  every statistic inline from the cleaned data; if the underlying
  export changes, re-running `scripts/run_all.R` and re-knitting is
  the only way results should ever update.

## Citation

See `CITATION.cff`.

## License

Code: MIT (see `LICENSE`). The underlying government asset-register
data is **not** covered by this license — see `data-raw/README.md` for
its data-governance status.
