# Run from a clean R process:
# Rscript --vanilla run_revision.R <project_root> <source_dir> <lab_dir> [all|primary|checks|qpcr]
# All paths may be quoted; output is generated only under project_root/outputs.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 3L || length(args) > 4L) {
  stop("Usage: Rscript --vanilla run_revision.R <project_root> <source_dir> <lab_dir> [all|primary|checks|qpcr]")
}
stage <- if (length(args) == 4L) match.arg(args[4L], c("all", "primary", "checks", "qpcr")) else "all"
script_arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)
stopifnot(length(script_arg) == 1L)
revision_dir <- dirname(normalizePath(sub("^--file=", "", script_arg), mustWork = TRUE))
dir.create(args[1L], recursive = TRUE, showWarnings = FALSE)
root <- normalizePath(args[1L], winslash = "/", mustWork = TRUE)
source_dir <- normalizePath(args[2L], winslash = "/", mustWork = stage %in% c("all", "primary"))
lab_dir <- normalizePath(args[3L], winslash = "/", mustWork = stage %in% c("all", "qpcr"))
Sys.setenv(SDS_PROJECT_ROOT = root, SDS_SOURCE_DIR = source_dir, SDS_LAB_DIR = lab_dir)
output_root <- file.path(root, "outputs", "revision_1_normalization_corrected")
report_dir <- file.path(output_root, "reports")
dir.create(report_dir, recursive = TRUE, showWarnings = FALSE)
req <- c("rmarkdown", "knitr", "tidyverse", "janitor", "lme4", "lmerTest",
         "emmeans", "mgcv", "polycor", "FactoMineR", "lubridate",
         "ggtext", "patchwork", "readxl", "scales")
missing <- req[!vapply(req, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install required packages: ", paste(missing, collapse = ", "))
if (!rmarkdown::pandoc_available()) stop("Pandoc is required (RStudio includes it).")
if (stage %in% c("all", "checks") && !capabilities("cairo")) {
  stop("Cairo-enabled R is needed for the publication PDF exports.")
}
# Packages used unqualified in the original interactive workflow.
invisible(lapply(c("tidyverse", "janitor", "lme4", "lmerTest", "emmeans", "mgcv"),
                 library, character.only = TRUE))
render_notebook <- function(name, env, params = NULL) {
  message("Rendering ", name)
  opts <- list(input = file.path(revision_dir, name),
               output_format = "html_document", output_dir = report_dir,
               knit_root_dir = root, envir = env, clean = TRUE)
  if (!is.null(params)) opts$params <- params
  do.call(rmarkdown::render, opts)
}
if (stage %in% c("all", "primary")) {
  if (!file.exists(file.path(source_dir, "full2020_2024.csv"))) {
    stop("Missing original source: ", file.path(source_dir, "full2020_2024.csv"))
  }
  primary_env <- new.env(parent = globalenv())
  render_notebook("sds_risk_pipeline_REV1_normalization_corrected.Rmd", primary_env)
  rm(primary_env)
  invisible(gc())
}
if (stage %in% c("all", "checks")) {
  # Crucial: the later figure chunks require these corrected primary objects.
  # Never restore an uncorrected December 22 workspace or .RData at startup.
  checkpoint <- file.path(output_root, "SDS_REV1_normalization_corrected_executed.RData")
  if (!file.exists(checkpoint)) stop("Run primary first: ", checkpoint)
  checks_env <- new.env(parent = globalenv())
  invisible(load(checkpoint, envir = checks_env))
  needed <- c("m_decision_expanded_block_4a", "m_yield_continuous_block_4b",
              "df_continuous_block_4b", "df_fdx_5a", "m_yield_indices_5d",
              "m_yield_indices_ph_5d", "continuous_contrasts_4b",
              "grid_3z", "base_3z", "treated_3z", "scn_ref_3z", "final_model_registry")
  if (!all(needed %in% ls(checks_env))) {
    stop("Incorrect or incomplete corrected checkpoint: ", paste(setdiff(needed, ls(checks_env)), collapse = ", "))
  }
  render_notebook("SDS_REV1_final_computational_checks.Rmd", checks_env,
                  list(project_root = root, run_additional_checks = TRUE))
  # Export exact support counts used in the manuscript's Table 2.
  y <- checks_env$fc_yield
  stopifnot(nrow(y) == 2609L, dplyr::n_distinct(y$siteyear) == 102L)
  table2_cells <- y |>
    dplyr::group_by(fv_level, scn_level, sds_tol, product) |>
    dplyr::summarise(siteyears = dplyr::n_distinct(siteyear),
                     plots = dplyr::n(), .groups = "drop")
  table2_totals <- y |>
    dplyr::group_by(fv_level, scn_level) |>
    dplyr::summarise(siteyears = dplyr::n_distinct(siteyear), plots = dplyr::n(),
                     experiments = dplyr::n_distinct(exp_siteyear),
                     blocks = dplyr::n_distinct(rep_exp_siteyear), .groups = "drop")
  readr::write_csv(table2_cells, file.path(output_root, "tables", "Table_2_cell_support.csv"))
  readr::write_csv(table2_totals, file.path(output_root, "tables", "Table_2_class_totals.csv"))
  # Stand sensitivity AIC was originally read from the interactive console.
  stand_fits <- list("All years" = checks_env$fc_stand_fit,
                     "Excluding 2022" = checks_env$fc_stand_fit_no2022)
  stand_fit_audit <- tibble::tibble(
    population = names(stand_fits),
    nobs = vapply(stand_fits, function(m) as.integer(nobs(m)), integer(1)),
    AIC = vapply(stand_fits, AIC, numeric(1)),
    singular = vapply(stand_fits, lme4::isSingular, logical(1)))
  readr::write_csv(stand_fit_audit, file.path(output_root, "final_checks", "tables",
                                              "20e_stand_density_sensitivity_AIC.csv"))
  rm(checks_env)
  invisible(gc())
}
if (stage %in% c("all", "qpcr")) {
  qpcr_env <- new.env(parent = globalenv())
  render_notebook("SDS_REV1_qPCR_extraction_reproducibility.Rmd", qpcr_env,
                  list(project_root = root, lab_dir = lab_dir,
                       include_2024 = TRUE, qpcr_2024_order = "alternating",
                       dsdna_2024_order_verified = TRUE))
  rm(qpcr_env)
  invisible(gc())
}
# Figure 1 is independent of the model notebooks; generate it when the map input is available.
if (stage == "all") {
  map_input_path <- Sys.getenv("SDS_MAP_PATH", unset = file.path(source_dir, "map.csv"))
  if (file.exists(map_input_path)) {
    sys.source(file.path(revision_dir, "figures", "Figure_1_REV1.R"),
               envir = new.env(parent = globalenv()))
  } else {
    message("Figure 1 not regenerated: map.csv unavailable. See figures/README.md.")
  }
}
capture.output(sessionInfo(), file = file.path(output_root, paste0("run_sessionInfo_", stage, ".txt")))
# The notebook's original freeze manifest predates appended figures.
# Refresh a separate, complete run inventory without changing that historical manifest.
paths <- list.files(output_root, recursive = TRUE, full.names = FALSE)
paths <- paths[paths != "run_output_manifest.csv"]
full <- file.path(output_root, paths)
keep <- !dir.exists(full)
readr::write_csv(tibble::tibble(file = paths[keep],
                              bytes = file.info(full[keep])$size,
                              md5 = unname(tools::md5sum(full[keep]))),
                 file.path(output_root, "run_output_manifest.csv"))
message("Complete: ", stage, " -> ", output_root)
