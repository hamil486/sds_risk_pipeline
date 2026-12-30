# SDS Risk Analysis Pipeline

## Current manuscript revision (REV1)

**Beyond Symptoms: Context-dependent yield responses to fluopyram and pydiflumetofen in soybean sudden death syndrome**

The [PHYTO-09-26-0311-R revision directory](revisions/PHYTO-09-26-0311-R/) is the authoritative source for the revised manuscript analysis. Field experiments encompassed 52 locations, 107 geographic site-years and 136 experiments across 11 U.S. states and Ontario, Canada (2020–2024). The expanded yield analysis includes 102 geographic site-years.

- [Reproduction instructions](revisions/PHYTO-09-26-0311-R/README.md)
- [Revision changelog](revisions/PHYTO-09-26-0311-R/revision_changelog.md)
- [Manuscript table and figure registry](revisions/PHYTO-09-26-0311-R/output_registry.md)

REV1 harmonizes molecular normalization, fits outcome-specific hierarchical models, evaluates treatment contrasts and internal validation, assesses extraction reproducibility, and regenerates the manuscript figures. The candidate pathogen-abundance window is exploratory and requires independent validation before use as an action threshold.

Raw plot-level data, laboratory reaction records, model checkpoints and generated restricted datasets are not included in the REV1 code directory. Data access follows the manuscript's data-availability statement.

---

## Historical initial-submission workflow

The following original README is retained for provenance. Its title, analyses and population descriptions reflect the initial submission, not REV1.

[README_sds_risk_pipeline.md](https://github.com/user-attachments/files/27417294/README_sds_risk_pipeline.md)

# SDS Risk Analysis Pipeline

## Overview

This repository contains the analytical pipeline, figure generation code, and supplemental table workflows associated with the manuscript:

> **Beyond Symptoms: Discrete Decision Windows Govern SDHI Seed Treatment Efficacy in Soybean Sudden Death Syndrome**

The project integrates molecular diagnostics, mixed-effects modeling, multivariate analyses, and economic risk stratification to investigate relationships among *Fusarium virguliforme*, soybean cyst nematode (SCN), disease development, and soybean yield across multistate field experiments conducted from 2020–2024.

---

## Main Pipeline

The primary workflow is contained in:

```text
sds_risk_pipeline_RH.Rmd
```

This annotated RMarkdown file includes:

- Data import and cleaning
- Feature engineering
- Linear mixed-effects modeling
- Correlation and network analyses
- Principal component analysis (PCA)
- Response surface analyses
- Decision-window / ROI modeling
- Figure generation and export
- Supplemental table generation
- Mapping workflows for manuscript Figure 1

---

## Study Scope

Field experiments were conducted from 2020–2024 across:

- 11 U.S. states
- Ontario, Canada
- 102 site-years

The dataset integrates:

- *Fusarium virguliforme* qPCR abundance
- SCN population density
- Root and foliar disease assessments
- Soil variables
- Yield outcomes
- Seed treatment responses

---

## Required R Packages

Core packages used in the workflow include:

```r
tidyverse
lme4
lmerTest
performance
rstatix
FactoMineR
factoextra
patchwork
maps
```

Additional packages may be required for specialized visualization or exploratory analyses.

---

## Running the Pipeline

1. Clone the repository
2. Place required datasets into the `data/` directory
3. Update file paths if necessary
4. Open the `.Rmd` file in RStudio
5. Run sequentially or knit the document

---

## Manuscript Outputs

The pipeline generates:

- Manuscript figures
- Supplemental tables
- Mixed-model outputs
- PCA visualizations
- ROI / decision-window analyses
- Geographic site-year maps

Annotated comments throughout the workflow identify which code blocks correspond to manuscript figures, tables, and supplemental outputs.

---

## Reproducibility Notes

- All analyses were conducted in R
- Figure export blocks are included throughout the workflow
- File paths may require modification for local environments
- The repository is structured to facilitate reproducibility and manuscript revision

---

## Citation

If using or adapting this workflow, please cite the associated manuscript once published.

---

## Contact

Ryan Hamilton  
Department of Plant, Soil and Microbial Sciences  
Michigan State University
