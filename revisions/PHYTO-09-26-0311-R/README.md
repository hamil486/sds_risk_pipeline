# Beyond Symptoms — Phytopathology revision 1

**Manuscript:** PHYTO-09-26-0311-R  
**Study:** soybean sudden death syndrome (SDS), *Fusarium virguliforme* and soybean cyst nematode (SCN), 2020–2024  
**Author:** Ryan Hamilton and collaborators  
**Status:** revision reproducibility package; preserve the originally submitted analysis separately.

This directory documents the revised statistical workflow for the manuscript. Field trials span 52 locations, 107 geographic site-years and 136 experiments across 11 U.S. states and Ontario. The analysis distinguishes pathogen abundance, root and foliar disease expression, yield, and seed treatment response. The data-derived 3–5 fg/ng Fv and positive SCN <2,000 candidate window is exploratory, not a validated action threshold.

## Start here

| File | Purpose |
|---|---|
| [sds_risk_pipeline_REV1_normalization_corrected.Rmd](sds_risk_pipeline_REV1_normalization_corrected.Rmd) | **Authoritative primary analysis**; correct records and molecular units, construct populations, fit LMMs/GAMs, evaluate class boundaries, LOSO/LOYO, partial budgets, export fitted objects and tables. |
| [SDS_REV1_final_computational_checks.Rmd](SDS_REV1_final_computational_checks.Rmd) | Additional sensitivities, matched disease–yield effect comparisons, descriptive associations/PCA, final figures 2–5 and S1–S2, exploratory hierarchical FDX GAMs. |
| [SDS_REV1_qPCR_extraction_reproducibility.Rmd](SDS_REV1_qPCR_extraction_reproducibility.Rmd) | Independent extraction-level reproducibility and classification agreement, including the verified recovered 2024 subset. |
| [run_revision.R](run_revision.R) | Run the notebooks in order with explicit paths, regenerate Figure 1 when its separate coordinate input is available, and produce an end-of-run inventory. |
| [Figure_1_REV1.R](figures/Figure_1_REV1.R) | Standalone geographic site-year map, recovered from mapz.Rmd. |
| [output_registry.md](output_registry.md) | Trace manuscript tables and figures to computational outputs. |
| [revision_changelog.md](revision_changelog.md) | Summary of scientific changes, implementation changes, and limitations. |
| [provenance/](provenance/) | Uploaded-code hashes and historical session information; the private staging diff is retained outside GitHub. |

The standalone Figure 1 script under [figures/](figures/) is the geographic map generator. The other figure-specific companion scripts are convenience/reference sources. The embedded final-check chunks are the authoritative publication versions; the separate Rmd fragments are **not** independent notebooks and should not be run indiscriminately.

## Requirements

The supplied session record is R 4.6.0 (Windows 11), with lme4 2.0-6, lmerTest 3.2-1, emmeans 2.0.5, mgcv 1.9-4, ggplot2 4.0.5, FactoMineR 2.17 and tidyverse 2.0.0. See the recorded [sessionInfo](provenance/SDS_REV1_sessionInfo_20261222.txt). This is a historical snapshot, **not** an exact dependency lock for the later appended figures; ggtext, rmarkdown, Cairo and Pandoc are also required.

Install missing packages in R, using versions compatible with the recorded environment:

```r
pkgs <- c("rmarkdown", "knitr", "tidyverse", "janitor", "lme4", "lmerTest",
          "emmeans", "mgcv", "polycor", "FactoMineR", "lubridate",
          "ggtext", "patchwork", "readxl", "scales", "maps")
install.packages(setdiff(pkgs, rownames(installed.packages())))
```

Use a fresh R session; do not restore `.RData` or use the earlier uncorrected executed checkpoint. The code contains strict population, linkage and model-fit checks. Do not weaken them merely to finish knitting. A Cairo-enabled R installation is needed for vector PDF exports, and RStudio or a separately installed Pandoc is needed for HTML reports.

## Data access and directory layout

No raw or curated plot records, reaction-level lab files, workspaces, fitted model binaries or confidential paths are distributed in this package. Obtain authorized copies from the corresponding author/data archive according to the manuscript data-availability statement. Keep data outside Git, and retain original source files without edits.

```text
SDS_risk_assessment/                      # computational project root, outside Git if preferred
  data/
    full2020_2024.csv                     # ORIGINAL pre-curation source
    map.csv                              # required for Figure 1 only; not needed to fit models
  qPCR/
    full2020qPCRdata_noctrls.csv
    full2021qPCRdata_noctrls.csv
    full2022qPCRdata_noctrls.csv
    full2023qPCRdata_noctrls.csv
    20250312_rh1033-rh1048.csv
    202250314_rh1053-rh1069.csv            # archival filename retained verbatim
    Quant-it_20250327_A.xlsx
    Quant-it_20250327_B.xlsx               # verified duplicate B(2) supported
  outputs/
    revision_1_normalization_corrected/  # created by the scripts
```

Preserve the original quantitative fields and record identifiers in the source CSV; see the primary import chunk for required columns and reconciliation rules. The molecular harmonization is performed once, inside the primary notebook. Do not supply the already curated CSV in place of the original. The archival 2024 lab pairing is author-verified in alternating order; the qPCR notebook includes this subset by default. Excluding it changes the reproducibility population.

## Run order

Use PowerShell from the repository root (adjust paths as needed):

```powershell
Rscript --vanilla ".\revisions\PHYTO-09-26-0311-R\run_revision.R" "C:\SDS_risk_assessment" "C:\SDS_risk_assessment\data" "C:\SDS_risk_assessment\qPCR" all
```

Supply the actual source directory if the original CSV is stored in OneDrive. All three arguments are local directory paths, not GitHub URLs. The final argument can be `primary`, `checks` or `qpcr` to resume a stage. The primary run must finish successfully before either follow-up. Keep `run_additional_checks = TRUE` for the manuscript analysis. The runner renders HTML into `outputs/revision_1_normalization_corrected/reports/`.

Alternatively:

1. Set `SDS_PROJECT_ROOT`, `SDS_SOURCE_DIR`, and optionally `SDS_LAB_DIR` with `Sys.setenv()`; knit the corrected primary notebook.
2. Load only the corrected checkpoint produced by that run into a fresh session, then execute/knit final checks with the project root specified. Later figure chunks require the corrected primary fitted objects, analytical populations and paths. A clean knitted final-check notebook without this checkpoint loaded will not reproduce them merely by changing directories.
3. Knit the independent extraction notebook with the project and lab directory parameters and the verified 2024 settings.

Figure 1 is independent of the model outputs. If an authorized `map.csv` is present in the source directory (columns: state, location, year, lat, lon), the `all` driver will regenerate it. You can also run it separately after setting `SDS_PROJECT_ROOT` and `SDS_SOURCE_DIR`, or override the input with `SDS_MAP_PATH`; see [the figure instructions](figures/README.md). Reconcile the map input against the manuscript's 52 locations and 107 geographic site-years before release. The point-size limits are shared across all three panels; compare any regenerated map against the approved figure.

The main output paths are `tables/`, `figures/`, `final_checks/tables/`, `final_checks/figures/`, and `qpcr_reproducibility/` within the corrected output root. `run_output_manifest.csv` captures all currently generated files, including late figure outputs. Generated outputs may include plot-level information; do not publish that entire directory.

## Numerical anchors

Use these as quick checks, not substitutes for inspection of the model diagnostics and full-precision output.

| Population | Plots | Geographic site-years |
|---|---:|---:|
| Final curated population | 2,907 | 107 |
| Expanded RDX | 1,159 | 43 |
| Expanded FDX | 1,885 | 70 |
| Expanded yield | 2,609 | 102 |
| Disease-conditioned yield (no pH) | 1,058 | 39 |
| Disease-conditioned yield (+pH) / PCA complete cases | 870 | 29 |
| Categorical candidate-window observations | 177 | 19 |

There are 588 composite-sample identifiers, with Fv abundance available for 577 and SCN density for 571. The blocked continuous yield model produces 1,625 unique supported treatment prediction profiles. Extraction reproducibility includes 474 soil composites; detection agreement is 460/474 and within-window agreement across independent extractions is 12/34. The manuscript uses rounded narrative statistics; exported data retain full precision.

## Scope and interpretation

- `Base`, `ILEVO`, `Saltro` represent commercial base (CB), CB + fluopyram, and CB + pydiflumetofen; `r` and `s` denote partially resistant and susceptible cultivars.
- A site-year is a geographic location × year, not an experiment or replicate. Random effects preserve the nested experiment and block structure where estimable.
- Fv uses log10(Fv + 0.001); SCN uses log10(SCN + 1); RDX and FDX use log1p. The historical factor label `>5` means **≥5**. SCN none is distinct from low positive density. The candidate window is 3 ≤ Fv < 5 and 0 < SCN < 2,000.
- The disease-conditioned yield analyses are conditional associations, not causal mediation. Within-class contrasts do not establish an interaction or a validated economic threshold. Holm correction spans the 90 categorical pairwise comparisons; Tukey adjustment is within the three-comparison family.
- Economic calculations assume $0.43 USD/kg and $32 USD/ha incremental cost (break-even = 32/0.43 kg/ha).
- Publication Figure S2 is exploratory absolute FDX, not a treatment-minus-CB effect surface. The shared joint smooth is retained for visualization; linear/additive models have essentially comparable AIC. Different color scales/plotting transformations do not change model predictors.

## Reproduction status

Source scripts were inspected and staged with explicit path and execution-order corrections. The original files were not modified. The author reports that the R Markdown notebooks and the updated standalone Figure 1 script executed cleanly. The all-stage driver has not been independently executed in this staging environment; compare the map and numerical outputs to the approved revision before tagging a release. Figure 1 source has now been recovered, but map.csv itself is not distributed in this archive.

No license is assigned here on behalf of the authors or institution. Retain the repository's existing license and confirm data-sharing permissions before distributing source records or generated datasets.
