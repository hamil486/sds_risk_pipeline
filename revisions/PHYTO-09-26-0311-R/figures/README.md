# Figure source companions

The publication figure chunks are integrated into ../SDS_REV1_final_computational_checks.Rmd.
Use the main driver for publication reproduction. These files retain the separate
source scripts/fragments supplied by the author, with path defaults adjusted for
portability. They are useful for iterative figure editing, but some predate the
final embedded publication versions.

- Figure 2 and Figure 3: R scripts consuming corrected exported tables.
- Figure 4: Rmd fragment consuming the blocked GAM prediction CSV and existing paths.
- Figure 5: Rmd fragment requiring the corrected blocked GAM fit, population and paths.
- Figure S1: PCA fragment; corrected population or curated CSV.
- FDX hierarchical GAM exploration: earlier exploratory fragment; use the integrated
  final-check publication code for Figure S2 and enabled basis sensitivity.
- Figure 1: standalone geographic map extracted from mapz.Rmd (lines 70–296),
  with shared bubble-size limits across all panels and manuscript population checks.
  Requires authorized map.csv with state, location, year, lat, lon. The original
  file is not redistributed. Run from the repository root (R console):

  ```r
  Sys.setenv(SDS_PROJECT_ROOT = "C:/SDS_risk_assessment",
             SDS_SOURCE_DIR = "C:/SDS_risk_assessment/data")
  source("revisions/PHYTO-09-26-0311-R/figures/Figure_1_REV1.R")
  ```

  Adjust paths; SDS_MAP_PATH can override the coordinate CSV location. The
  script exports a 600-dpi PNG and, where Cairo is available, a PDF. The
  author-supplied map layout is retained; check the regenerated figure against
  the approved revision, especially bubble sizes.

Do not run these files after the authoritative publication chunks unless intending
to replace their outputs.
