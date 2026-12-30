# Figure 1 — Geographic distribution of field trial site-years
# Extracted from the author-supplied mapz.Rmd (lines 70–296).
# Run independently; no fitted model or plot-level dataset is needed.
# Set SDS_SOURCE_DIR to the directory containing authorized map.csv,
# SDS_PROJECT_ROOT to the output project root; optional SDS_MAP_PATH overrides
# the input file. Do not publish the coordinate file without permission.
req <- c("dplyr", "readr", "ggplot2", "maps", "patchwork")
missing <- req[!vapply(req, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install required map packages: ", paste(missing, collapse = ", "))
invisible(lapply(req, library, character.only = TRUE))
map_root <- Sys.getenv("SDS_PROJECT_ROOT", unset = getwd())
map_source <- Sys.getenv("SDS_SOURCE_DIR", unset = file.path(map_root, "data"))
map_path <- Sys.getenv("SDS_MAP_PATH", unset = file.path(map_source, "map.csv"))
if (!file.exists(map_path)) stop("Missing authorized map input: ", map_path)
map_fig_dir <- file.path(map_root, "outputs", "revision_1_normalization_corrected", "figures")
dir.create(map_fig_dir, recursive = TRUE, showWarnings = FALSE)
map_input <- readr::read_csv(map_path, show_col_types = FALSE)
map_cols <- c("state", "location", "year", "lat", "lon")
if (!all(map_cols %in% names(map_input))) {
  stop("Missing map columns: ", paste(setdiff(map_cols, names(map_input)), collapse = ", "))
}
if (anyNA(map_input[map_cols]) || !is.numeric(map_input$lat) ||
    !is.numeric(map_input$lon) || any(!is.finite(map_input$lat)) ||
    any(!is.finite(map_input$lon))) {
  stop("Map rows must contain complete location, year and numeric coordinate values.")
}


#-----------------------------
# Read mapping file
#-----------------------------
df_map <- map_input %>%
  mutate(
    state = trimws(as.character(state)),
    location = trimws(as.character(location)),
    region_panel = case_when(
      state == "ON" ~ "Ontario",
      state == "DE" ~ "Delaware",
      state %in% c("MI","IL","IN","OH","WI","IA","MO","KS","KY","ND","NE") ~ "North Central U.S.",
      TRUE ~ "Other"
    )
  ) %>%
  filter(region_panel != "Other")

#-----------------------------
# Count site-years per location
#-----------------------------
df_counts <- df_map %>%
  group_by(region_panel, state, location) %>%
  summarise(
    site_years = n_distinct(year),
    lat = first(lat),
    lon = first(lon),
    .groups = "drop"
  )

df_counts
# The manuscript Figure 1 describes all geographic site-years, not the yield subset.
map_audit <- tibble::tibble(locations = nrow(df_counts),
                           site_years = sum(df_counts$site_years))
print(map_audit)
if (map_audit$locations != 52L || map_audit$site_years != 107L) {
  stop("Figure 1 population does not match the revised manuscript (52 locations; 107 site-years). Reconcile map.csv before export.")
}

#-----------------------------
# Basemaps
#-----------------------------
us_map <- map_data("state")

can_map <- map_data("world") %>%
  filter(region == "Canada")

#-----------------------------
# Shared style
#-----------------------------
map_theme <- theme_minimal(base_size = 12) +
  theme(
    legend.position = "right",
    legend.title = element_text(face = "bold"),
    plot.margin = margin(t = 0, r = 0, b = 0, l = 2),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_line(color = "grey85", linewidth = 0.2),
    axis.title = element_text(size = 10),
    axis.text = element_text(size = 10, color = "grey20"),
    axis.ticks = element_line(linewidth = 0.2, color = "grey40"),
    panel.border = element_rect(
      color = "black",
      fill = NA,
      linewidth = 0.6
    ) 
  )

siteyear_limits <- range(df_counts$site_years, na.rm = TRUE)
size_breaks <- sort(unique(df_counts$site_years))

#-----------------------------
# North Central panel
#-----------------------------
p_midwest <- ggplot() +
  geom_polygon(
    data = us_map,
    aes(x = long, y = lat, group = group),
    fill = "grey92",
    color = "grey40",
    linewidth = 0.25
  ) +
  geom_point(
    data = df_counts %>% filter(region_panel == "North Central U.S."),
    aes(x = lon, y = lat, size = site_years),
    shape = 21,
    fill = "grey60",
    color = "black",
    alpha = 0.7,
    stroke = 0.3
  ) +
  coord_quickmap(xlim = c(-100, -80), ylim = c(36, 49)) +
  scale_size_continuous(
    range = c(2.5, 8),
    limits = siteyear_limits,
    breaks = size_breaks,
    name = "Site-years",
    guide = "legend"
  ) +
  map_theme +
  scale_x_continuous(expand = expansion(mult = 0)) +
  scale_y_continuous(expand = expansion(mult = 0)) +
  labs(
    title = "North Central U.S.A.",
    x = "Longitude",
    y = "Latitude"
  ) +
  theme(plot.title = element_text(
    face = "bold",
    hjust = 0,
    vjust = -11,
    #margin = margin(b = 0)
  ))

#-----------------------------
# Ontario panel
#-----------------------------
p_ontario <- ggplot() +
  geom_polygon(
    data = can_map,
    aes(x = long, y = lat, group = group),
    fill = "grey92",
    color = "grey40",
    linewidth = 0.25
  ) +
  geom_polygon(
    data = us_map,
    aes(x = long, y = lat, group = group),
    fill = "grey92",
    color = "grey40",
    linewidth = 0.25
  ) +
  geom_point(
    data = df_counts %>% filter(region_panel == "Ontario"),
    aes(x = lon, y = lat, size = site_years),
    shape = 21,
    fill = "grey60",
    color = "black",
    alpha = 0.7,
    stroke = 0.3
  ) +
  coord_quickmap(xlim = c(-84.75, -80), ylim = c(40.75, 44.25)) +
  scale_size_continuous(
    range = c(2.5, 8),
    limits = siteyear_limits,
    breaks = size_breaks,
    name = "Site-years",
    guide = "none"
  ) +
  map_theme +
  scale_x_continuous(expand = expansion(mult = 0)) +
  scale_y_continuous(expand = expansion(mult = 0)) +
  labs(
    title = "Ontario, Canada",
    x = "Longitude",
    y = "Latitude"
  ) +
  theme(plot.title = element_text(
      face = "bold",
      hjust = 0,
      vjust = -7.25,
      #margin = margin(l = 4)
    ))

#-----------------------------
# Delaware panel
#-----------------------------
p_delaware <- ggplot() +
  geom_polygon(
    data = us_map,
    aes(x = long, y = lat, group = group),
    fill = "grey92",
    color = "grey40",
    linewidth = 0.25
  ) +
  geom_point(
    data = df_counts %>% filter(region_panel == "Delaware"),
    aes(x = lon, y = lat, size = site_years),
    shape = 21,
    fill = "grey60",
    color = "black",
    alpha = 0.7,
    stroke = 0.3
  ) +
  coord_quickmap(xlim = c(-76.5, -75), ylim = c(38.25,40)) +
  scale_size_continuous(
    range = c(2.5, 8),
    limits = siteyear_limits,
    breaks = size_breaks,
    name = "Site-years",
    guide = "none"
  ) +
  map_theme +
  scale_x_continuous(expand = expansion(mult = 0)) +
  scale_y_continuous(expand = expansion(mult = 0)) +
  labs(
    title = "Delaware, U.S.A.",
    x = "Longitude",
    y = "Latitude"
  ) +
  theme(plot.title = element_text(
      face = "bold",
      hjust = 0,
      vjust = -4,
      #margin = margin(l = 6)
    ))

#-----------------------------
# Assemble panels: Midwest left, Ontario/Delaware right
#-----------------------------
right_panels <- p_ontario / patchwork::plot_spacer() / p_delaware +
  plot_layout(
    heights = c(1, 0.03, 1.25)
  )

p_map <- (p_midwest | patchwork::plot_spacer() | right_panels) +
  plot_layout(
    widths = c(2.5, 0.12, 0.75),
    guides = "collect"
  ) &
  theme(
    legend.position = "right",
    legend.box = "vertical",
    legend.justification = "center",
    plot.margin = margin(0, 2.5, 0, 2.5)
  )

p_map

ggsave(
  file.path(map_fig_dir, "Figure_1_trial_locations.png"),
  p_map,
  width = 9,
  height = 6,
  dpi = 600
)

# Additional vector export for manuscript production; same assembled map.
if (capabilities("cairo")) {
  ggsave(file.path(map_fig_dir, "Figure_1_trial_locations.pdf"), p_map,
         width = 9, height = 6, device = grDevices::cairo_pdf)
}
