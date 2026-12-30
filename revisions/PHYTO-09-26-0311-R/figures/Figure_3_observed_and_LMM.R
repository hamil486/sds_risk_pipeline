# Figure 3: matched-block observed yield differences and categorical LMM contrasts
# Reproduces the combined Figure 3 mockup from the frozen REV1 output tables.
# No models are refitted. Run as a script or paste into a single Rmd chunk.
library(dplyr)
library(tidyr)
library(readr)
library(ggplot2)

# ---- 1. Paths ---------------------------------------------------------------
project_root <- Sys.getenv("SDS_PROJECT_ROOT", unset = getwd())
output_root <- file.path(project_root, "outputs", "revision_1_normalization_corrected")
table_dir <- file.path(output_root, "tables")
fig_dir <- file.path(output_root, "figures")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

# Both files are also in primary_tables.zip, in its tables/ directory.
plot_path <- file.path(table_dir, "curated_plot_data_normalized.csv")
contrast_path <- file.path(table_dir, "S10_expanded_blocked_contrasts.csv")
if (!file.exists(plot_path)) {
  stop("Missing normalized plot table: ", plot_path)
}
if (!file.exists(contrast_path)) {
  stop("Missing categorical contrasts: ", contrast_path)
}
df_fig3_source <- read_csv(plot_path, show_col_types = FALSE, na = c("", "NA", "."))
df_fig3_contrasts <- read_csv(contrast_path, show_col_types = FALSE)

# ---- 2. Shared definitions ---------------------------------------------------
fv_levels <- c("0", "0-1", "1-3", "3-5", ">5")
fv_labels <- c("0", "0-1", "1-3", "3-5", "\u22655")
scn_levels <- c("None", "Low", "High")
scn_labels <- c("SCN not detected\n(SCN = 0)",
                "Low SCN density\n(0 < SCN < 2,000)",
                "High SCN density\n(SCN \u2265 2,000)")
res_levels <- c("r", "s")
res_labels <- c("Partially resistant (R)", "Susceptible (S)")
trt_levels <- c("ILEVO", "Saltro")
trt_labels <- c("CB + fluopyram", "CB + pydiflumetofen")

trt_cols <- setNames(c("#2F7B52", "#265D9B"), trt_labels)
trt_fills <- setNames(c("#D2E5D9", "#D4E3F3"), trt_labels)
window_fill <- "#FAEEDB"
break_even <- 32 / 0.43
y_limits <- c(-2000, 2000)
y_breaks <- seq(-2000, 2000, by = 500)
min_box_n <- 5L

fig3_positions <- function(dat) {
  dat %>%
    mutate(
      fv_class = factor(fv_class, levels = fv_levels, labels = fv_labels),
      scn_class = factor(scn_class, levels = scn_levels, labels = scn_labels),
      resistance = factor(sds_tol, levels = res_levels, labels = res_labels),
      treatment = factor(treatment, levels = trt_levels, labels = trt_labels),
      x_class = as.numeric(fv_class),
      x = x_class + if_else(treatment == trt_labels[1], -0.18, 0.18)
    )
}

# ---- 3. Observed matched-block yield gains ------------------------------------
# Match within location, year, experiment, block, cultivar, resistance class
# and the actual replicate-composited pathogen abundance measurements.
# Average duplicate observations of the same treatment within a matching group.
# Omit unmatchable observations, not all incomplete treatment triplets.
match_keys <- c("state", "location", "year", "exp", "rep", "cultivar",
                "sds_tol", "ratio_fvfg_dnang", "scn_count_rep")

df_fig3_obs <- df_fig3_source %>%
  filter(
    product %in% c("Base", trt_levels),
    sds_tol %in% res_levels,
    is.finite(yield_kgha), yield_kgha > 0,
    is.finite(ratio_fvfg_dnang), ratio_fvfg_dnang >= 0,
    is.finite(scn_count_rep), scn_count_rep >= 0
  ) %>%
  drop_na(all_of(match_keys)) %>%
  group_by(across(all_of(c(match_keys, "product")))) %>%
  summarise(yield = mean(yield_kgha), .groups = "drop") %>%
  pivot_wider(names_from = product, values_from = yield) %>%
  pivot_longer(all_of(trt_levels), names_to = "treatment",
               values_to = "yield_treatment") %>%
  filter(is.finite(Base), is.finite(yield_treatment)) %>%
  mutate(
    gain = yield_treatment - Base,
    fv_class = case_when(
      ratio_fvfg_dnang == 0 ~ "0",
      ratio_fvfg_dnang < 1  ~ "0-1",
      ratio_fvfg_dnang < 3  ~ "1-3",
      ratio_fvfg_dnang < 5  ~ "3-5",
      TRUE                 ~ ">5"
    ),
    scn_class = case_when(
      scn_count_rep == 0   ~ "None",
      scn_count_rep < 2000 ~ "Low",
      TRUE                ~ "High"
    )
  ) %>%
  fig3_positions()

# ---- 4. Frozen categorical model contrasts (Supplemental Table 10) -----------
# Use the expanded BLOCKED model and the original Tukey-adjusted CIs.
# Do not substitute the pH-complete model or test the observed boxplot values.
df_fig3_model <- df_fig3_contrasts %>%
  filter(contrast %in% c("ILEVO - Base", "Saltro - Base")) %>%
  separate(risk_class, into = c("fv_class", "scn_class"),
           sep = "\\.", remove = FALSE) %>%
  mutate(treatment = sub(" - Base$", "", contrast)) %>%
  fig3_positions()

stopifnot(
  nrow(df_fig3_obs) == 1669L,
  nrow(df_fig3_model) == 60L,
  !anyNA(df_fig3_model[c("x", "resistance", "scn_class")]),
  all(is.finite(df_fig3_model$estimate)),
  all(is.finite(df_fig3_model$lower.CL)),
  all(is.finite(df_fig3_model$upper.CL)),
  sum(df_fig3_model$p_tukey < 0.05) == 3L,
  all(df_fig3_contrasts$p_holm_90 >= 0.05)
)

# ---- 5. Plotting populations and annotations --------------------------------
# Keep ALL observations in boxplot calculations, even if outside display limits.
# Boxplots are suppressed if n < 5; their individual observations are retained.
df_fig3_counts <- df_fig3_obs %>%
  count(scn_class, resistance, fv_class, treatment, x, name = "n")

df_fig3_boxes <- df_fig3_obs %>%
  left_join(df_fig3_counts,
            by = c("scn_class", "resistance", "fv_class", "treatment", "x")) %>%
  filter(n >= min_box_n)

df_fig3_points <- df_fig3_obs %>%
  filter(between(gain, y_limits[1], y_limits[2]))

df_fig3_offscale <- df_fig3_obs %>%
  filter(gain < y_limits[1] | gain > y_limits[2]) %>%
  mutate(side = if_else(gain < y_limits[1], "below", "above")) %>%
  count(scn_class, resistance, fv_class, treatment, x, side, name = "n_off") %>%
  mutate(
    y = if_else(side == "below", y_limits[1] + 56, y_limits[2] - 56),
    y_text = y + if_else(side == "below", 160, -160)
  )

n_offscale <- sum(df_fig3_offscale$n_off)
stopifnot(n_offscale == 11L)

df_fig3_stars <- df_fig3_model %>%
  filter(p_tukey < 0.05) %>%
  left_join(
    df_fig3_points %>%
      group_by(scn_class, resistance, fv_class, treatment, x) %>%
      summarise(y_max = max(gain), .groups = "drop"),
    by = c("scn_class", "resistance", "fv_class", "treatment", "x")
  ) %>%
  mutate(y_star = pmin(1680, pmax(upper.CL, coalesce(y_max, upper.CL)) + 180))

# One (n) heading per SCN row, not an extra count column.
df_fig3_n_label <- tibble(
  scn_class = factor(scn_labels, levels = scn_labels),
  resistance = factor(res_labels[1], levels = res_labels),
  x = 0.10, y = -2550, label = "(n)"
)

# Only the low-SCN, 3 <= Fv < 5 cell in each resistance class is shaded.
df_fig3_shade <- tibble(
  scn_class = factor(scn_labels[2], levels = scn_labels),
  resistance = factor(res_labels, levels = res_labels),
  xmin = 3.5, xmax = 4.5
)

# ---- 6. Figure ---------------------------------------------------------------
# Draw the CI as part of the diamond legend key.
draw_key_lmm <- function(data, params, size) {
  grid::grobTree(
    grid::segmentsGrob(x0 = 0.5, x1 = 0.5, y0 = 0.1, y1 = 0.9,
                       gp = grid::gpar(col = "#222222", lwd = 1)),
    grid::segmentsGrob(x0 = c(0.37, 0.37), x1 = c(0.63, 0.63),
                       y0 = c(0.1, 0.9), y1 = c(0.1, 0.9),
                       gp = grid::gpar(col = "#222222", lwd = 1)),
    grid::pointsGrob(x = 0.5, y = 0.5, pch = 23,
                     size = grid::unit(2.0, "mm"),
                     gp = grid::gpar(col = "#222222", fill = "white", lwd = 1))
  )
}
# The two treatment-specific x offsets keep all layers perfectly aligned.
# The white underlay makes the black CI bars legible against the colored boxes.
p_fig3 <- ggplot() +
  geom_rect(
    data = df_fig3_shade,
    aes(xmin = xmin, xmax = xmax, ymin = -Inf, ymax = Inf,
        fill = "Candidate decision window"),
    colour = NA, show.legend = TRUE
  ) +
  geom_hline(yintercept = 0, linewidth = 0.35, colour = "#444444") +
  geom_hline(
    data = tibble(y = break_even),
    aes(yintercept = y, linetype = "Break-even yield gain"),
    colour = "#996921", linewidth = 0.45
  ) +
  geom_boxplot(
    data = df_fig3_boxes,
    aes(x = x, y = gain, group = interaction(fv_class, treatment),
        colour = treatment, fill = treatment),
    width = 0.26, linewidth = 0.4, outlier.shape = NA,
    position = "identity", orientation = "x",
    key_glyph = "rect", show.legend = c(fill = TRUE, colour = FALSE)
  ) +
  geom_point(
    data = df_fig3_points,
    aes(x = x, y = gain, colour = treatment),
    position = position_jitter(width = 0.075, height = 0, seed = 20261228),
    size = 0.85, alpha = 0.48, show.legend = FALSE
  ) +
  geom_point(
    data = filter(df_fig3_offscale, side == "above"),
    aes(x = x, y = y, colour = treatment),
    shape = 17, size = 1.8, show.legend = FALSE
  ) +
  geom_point(
    data = filter(df_fig3_offscale, side == "below"),
    aes(x = x, y = y, colour = treatment, fill = treatment),
    shape = 25, size = 1.8, stroke = 0.5, show.legend = FALSE
  ) +
  geom_text(
    data = filter(df_fig3_offscale, n_off > 1),
    aes(x = x, y = y_text, label = n_off, colour = treatment),
    size = 2.5, fontface = "bold", show.legend = FALSE
  ) +
  # White CI underlay and black CI foreground.
  geom_errorbar(
    data = df_fig3_model, aes(x = x, ymin = lower.CL, ymax = upper.CL),
    width = 0.10, linewidth = 1.10, colour = "white"
  ) +
  geom_errorbar(
    data = df_fig3_model, aes(x = x, ymin = lower.CL, ymax = upper.CL),
    width = 0.10, linewidth = 0.45, colour = "#222222"
  ) +
  geom_point(
    data = df_fig3_model, aes(x = x, y = estimate),
    shape = 23, fill = "white", colour = "white", size = 3.4, stroke = 1
  ) +
  geom_point(
    data = df_fig3_model,
    aes(x = x, y = estimate, shape = "LMM estimate and Tukey-adjusted 95% CI"),
    fill = "white", colour = "#222222", size = 2.6, stroke = 0.55,
    key_glyph = draw_key_lmm
  ) +
  geom_text(
    data = df_fig3_stars,
    aes(x = x, y = y_star, colour = treatment),
    label = "*", size = 6.3, fontface = "bold", show.legend = FALSE
  ) +
  # Sample counts beneath the x tick labels; clip is disabled only for these.
  geom_text(
    data = df_fig3_counts,
    aes(x = x, y = -2550, label = paste0("(", n, ")"), colour = treatment),
    size = 2.8, show.legend = FALSE
  ) +
  geom_text(
    data = df_fig3_n_label, aes(x = x, y = y, label = label),
    size = 2.8, fontface = "bold", hjust = 1, show.legend = FALSE
  ) +
  facet_grid(
    rows = vars(scn_class), cols = vars(resistance),
    scales = "fixed", axes = "all_x", axis.labels = "all"
  ) +
  scale_x_continuous(breaks = 1:5, labels = fv_labels) +
  scale_y_continuous(
    breaks = y_breaks,
    labels = function(x) formatC(x, format = "f", digits = 0, big.mark = ",")
  ) +
  scale_colour_manual(values = trt_cols, guide = "none") +
  scale_fill_manual(
    name = NULL,
    values = c(trt_fills, "Candidate decision window" = window_fill),
    breaks = c(trt_labels, "Candidate decision window")
  ) +
  scale_linetype_manual(
    name = NULL, values = c("Break-even yield gain" = "dashed")
  ) +
  scale_shape_manual(
    name = NULL, values = c("LMM estimate and Tukey-adjusted 95% CI" = 23)
  ) +
  guides(fill = guide_legend(order = 1, nrow = 1),
         linetype = guide_legend(order = 2),
         shape = guide_legend(order = 3)) +
  coord_cartesian(
    xlim = c(0.48, 5.52), ylim = y_limits,
    expand = FALSE, clip = "off"
  ) +
  labs(
    x = expression("Fv DNA abundance class (fg ng"^"-1"*" total eDNA)"),
    y = expression("Yield difference relative to CB (kg ha"^"-1"*")"),
    caption = paste0(
      "* Tukey-adjusted P < 0.05 (blocked categorical model); ",
      "no contrasts significant after Holm correction.\n",
      "Triangles mark off-scale observations (", n_offscale,
      " total); numbers indicate multiplicity."
    )
  ) +
  theme_bw(base_size = 11) +
  theme(
    text = element_text(colour = "black"),
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    panel.grid.major.y = element_line(colour = "#E4E4E4", linewidth = 0.25),
    panel.border = element_rect(colour = "#BFBFBF", fill = NA, linewidth = 0.45),
    panel.spacing.x = grid::unit(0.35, "cm"),
    panel.spacing.y = grid::unit(1.15, "cm"),
    strip.background = element_blank(),
    strip.text.x = element_text(face = "bold", size = 11.5),
    strip.text.y.right = element_text(face = "bold", size = 10, angle = -90),
    axis.ticks = element_blank(),
    axis.text = element_text(colour = "black", size = 9.5),
    axis.title.x = element_text(margin = margin(t = 32)),
    axis.title.y = element_text(margin = margin(r = 10)),
    legend.position = "bottom",
    legend.box = "vertical",
    legend.spacing.y = grid::unit(0.05, "cm"),
    legend.margin = margin(0, 0, 0, 0),
    legend.key = element_blank(),
    legend.key.height = grid::unit(0.32, "cm"),
    legend.text = element_text(size = 9),
    plot.caption = element_text(size = 8, hjust = 0.5, lineheight = 1.15),
    plot.margin = margin(8, 8, 8, 13)
  )

# ---- 7. Audit and export ------------------------------------------------------
print(df_fig3_counts, n = Inf)
print(df_fig3_model %>%
        filter(p_tukey < 0.05) %>%
        select(risk_class, sds_tol, treatment, estimate, lower.CL, upper.CL,
               p_tukey, p_holm_90))
print(p_fig3)

ggsave(file.path(fig_dir, "Figure_3_observed_and_LMM.png"),
       p_fig3, width = 8.8, height = 10.65, units = "in",
       dpi = 600, bg = "white")
ggsave(file.path(fig_dir, "Figure_3_observed_and_LMM.pdf"),
       p_fig3, width = 8.8, height = 10.65, units = "in",
       device = grDevices::cairo_pdf, bg = "white")

write_csv(df_fig3_counts, file.path(fig_dir, "Figure_3_matched_counts.csv"))
write_csv(df_fig3_obs, file.path(fig_dir, "Figure_3_observed_matched_gains.csv"))
