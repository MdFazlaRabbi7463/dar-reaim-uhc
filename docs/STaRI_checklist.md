# STaRI checklist — DAR national rollout evaluation

Standards for Reporting Implementation Studies (Pinnock et al., 2017,
*BMJ*). As with the TIDieR table, this maps each item to where its
evidence lives — in this repo, in the wider manuscript, or flagged as
requiring a source this repo does not contain.

| Section | Item | Reported? | Evidence location |
|---|---|---|---|
| **Title/Abstract** | Identify the report as concerning implementation of a health-related intervention | ✅ | Manuscript title ("...A national implementation research study using the RE-AIM framework") |
| **Introduction** | Rationale/knowledge gap for the implementation strategy | ✅ | Manuscript Introduction |
| | Aims/objectives of the implementation study | ✅ | Manuscript Introduction; this repo operationalises them per-dimension in `docs/REAIM_mapping.md` |
| **Methods — Context** | Setting/context in which the intervention and strategy were implemented | ✅ | Manuscript Methods; `data-raw/README.md` (facility type filter, extract scope) |
| **Methods — Implementation strategy** | Detailed description of the implementation strategy | Partial | See TIDieR table (`docs/TIDieR_checklist.md`) — items requiring external process documentation are flagged there, not fabricated here |
| **Methods — Study design** | Design used to evaluate implementation (here: mixed-methods, cross-sectional register extract + RE-AIM framework) | ✅ | Manuscript Methods |
| **Methods — Outcomes (implementation)** | Implementation outcomes measured (e.g., reach, fidelity/completeness, adoption) | ✅ | `R/03_reach.R`, `R/05_adoption.R`, `R/06_implementation.R` |
| **Methods — Outcomes (intervention effectiveness)** | Clinical/service outcomes the intervention targets | ✅ | `R/04_effectiveness.R` — operationalised here as equipment functional-status outcomes |
| **Methods — Analysis** | Statistical/analytic methods for both implementation and effectiveness outcomes | ✅ | This repository **is** the analysis method: `scripts/run_all.R` documents the full pipeline; `tests/testthat/` verifies the parsing logic underlying every downstream number |
| **Methods — Ethical considerations** | Ethical approvals, data governance | ⚠️ Flagged | Not contained in this data export — state your ethical clearance/data-use authorisation explicitly in the manuscript; see `data-raw/README.md` for a data-sensitivity note relevant to this specific file |
| **Results — Participants/recruitment** | Facilities/participants reached, flow through the implementation process | ✅ | Table 1 (Reach) |
| **Results — Implementation outcomes** | Fidelity, adoption, cost, sustainability as measured | Partial | Table 3 (Implementation/fidelity proxy via completeness), Table 4 (Maintenance); Adoption is explicitly partial — see `docs/REAIM_mapping.md` |
| **Results — Intervention effectiveness** | Effect on the targeted outcome | ✅ | Table 2, Figures 1–2 |
| **Results — Adaptations** | Changes made to the implementation strategy during rollout | ❌ Not derivable | Requires implementation-monitoring records outside this dataset; do not infer from a single cross-sectional extract |
| **Discussion** | Interpretation, generalisability, limitations of both implementation and effectiveness findings | — | Manuscript Discussion — **must explicitly cite the limitations listed in `docs/REAIM_mapping.md`** (single extract, no personnel data, unvalidated district mapping) so the reported RE-AIM Adoption/Maintenance findings are not overstated relative to what the underlying data actually supports |

**Use of this table:** tick ✅/⚠️/❌ against each item as the manuscript is finalised, and keep the "Evidence location" column pointing at real files/sections — a checklist entry with no evidence pointer is a gap to close before submission, not a formality to complete.
