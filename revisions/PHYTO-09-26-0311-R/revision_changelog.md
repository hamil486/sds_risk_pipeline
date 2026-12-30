# REV1 changelog — PHYTO-09-26-0311-R

## Scientific revision

- Retain original source and prior analyses; rebuild from original records rather than resuming the earlier workspace.
- Reconcile verified treatment, cultivar, replicate and record exclusions. Harmonize qPCR starting quantity to fg/reaction and total dsDNA to ng/reaction, including 2024's separate fg/µL numerator convention. Retain the ratio-of-mean-quantities aggregation; do not substitute mean extraction ratios.
- Define outcome-specific expanded and pH-complete analytical populations. Fit matched models to distinguish pH adjustment from population restriction. Retain DRW-restricted RDX sensitivity and record random-effect singularity resolutions.
- Account for experimental hierarchy, including replicate/block effects where estimable. Distinguish plot observations, composite soil samples, experiments and geographic site-years.
- Fit unconditional (with respect to measured disease) yield models and matched disease-conditioned models; compare standardized RDX/FDX associations directly with coefficient covariance. Do not interpret their comparison as causal mediation.
- Assess stand density (including exclusion of 2022), planting date, historical commercial-base periods and retrospective CB foliar disease benchmarks.
- Retain the 15-class pathogen grid, exact endpoints, 90-comparison Holm correction, candidate-window cutoff sensitivity, leave-one-site-year-out sensitivity and leave-one-year-out predictive evaluation against the reference model.
- Evaluate continuous blocked GAM contrasts with empirical support, pointwise uncertainty and economic break-even. Treat the decision window as exploratory; continuous modeling and internal validation do not establish a prospective action threshold.
- Evaluate independent extraction reproducibility, threshold instability and LOQ/technical detection restrictions with authorized archived qPCR/Quant-iT records.
- Rebuild descriptive mixed-type associations and PCA on the corrected population. Omit mechanically derived variable–bin pairs from Figure 2; relocate the PCA to Figure S1.
- Rebuild Figure 3 as matched observed yield distributions with categorical-model contrasts; Figure 4 as supported continuous prediction profiles; Figure 5 as supported slices at descriptive SCN reference densities. Add exploratory hierarchical FDX response surfaces as Figure S2, with alternative biological models, block and basis-size sensitivity. Do not equate modeled FDX with measured pathogen activity, or infer a causal SCN effect from the response surface.

## Staging-only implementation changes (2026-12-29)

The staged files are derived from the uploaded normalization-corrected notebook, final-check notebook and extraction notebook, plus the figure companions. See [exact source/staged hashes](provenance/source_manifest.tsv). The complete staging diff is retained privately because it records superseded local paths.

- Replace hard-coded computer-specific project paths and OneDrive discovery with explicit directories. Replace interactive file choosers with informative failures.
- Provide one clean-run driver; explicitly restore the corrected checkpoint into the final-check environment for the appended figures. The primary analytical formulas and cutoffs were not changed.
- Keep the author-executed exploratory FDX k=7 and product-blocked sensitivity chunk enabled; add CSV exports of its AIC comparison and supported-grid k=5 versus k=7 prediction summary. This is not a new model specification.
- Export full-precision Table 2 support counts from the locked expanded population, stand-sensitivity AIC values (previously queried interactively), and an end-of-run manifest. The original freeze manifest is kept separately because it was written before the appended figures.
- Normalize source line endings, remove upload collision suffixes, and keep original sessionInfo as provenance. Do not redistribute earlier pipelines, session histories, checkpoints, lab data, raw/curated plot datasets or manuscript files in the revision code staging archive.

## Recovered geographic map (2026-12-29)

- Extract the Figure 1 mapping chunk from the later-supplied mapz.Rmd; no unrelated cultivar-table or legacy analysis code was imported.
- Add portable input/output paths, a 52-location/107-site-year population check, common bubble-size limits for the three panels, and an optional Cairo PDF. The original panel structure, extents and PNG dimensions are retained.
- Run the map automatically in the all-stage driver if the authorized coordinate input is available. Keep map.csv out of the staging archive.

## Publication caveats

The author reports successful execution of the R Markdown notebooks and the newly extracted Figure 1 script. The staging environment has no R runtime; the all-stage driver has been statically inspected but not independently executed. Confirm the regenerated map and exact final figures, tables and numerical anchors before release.
