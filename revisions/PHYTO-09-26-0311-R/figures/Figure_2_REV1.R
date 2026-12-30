# Figure 2 - REV1 heterogeneous correlation-association matrix
# Recreates the approved Figure 2 layout using frozen Supplemental Table 9
# coefficients. No statistical analyses are rerun.
# Only standard R packages (grid, grDevices, utils) are used.
#
# Save this script locally and source it, or copy the code into the REV1 Rmd.
# Edit these paths if your project has moved.

fig2_project <- Sys.getenv("SDS_PROJECT_ROOT", unset = getwd())
fig2_revision <- file.path(
  fig2_project, "outputs", "revision_1_normalization_corrected", "final_checks"
)
fig2_csv <- file.path(fig2_revision, "tables", "10_mixed_association_pairs.csv")
fig2_out <- file.path(fig2_revision, "figures")
fig2_font <- "DejaVu Sans"  # use "sans" if DejaVu Sans is unavailable locally

# ------------------------------------------------------------
# Read and validate the frozen association coefficients
# ------------------------------------------------------------
if (!file.exists(fig2_csv)) {
  stop("Association-pair CSV not found: ", fig2_csv)
}

fig2_data <- utils::read.csv(
  fig2_csv, stringsAsFactors = FALSE, check.names = FALSE,
  na.strings = c("NA", "")
)

fig2_required <- c(
  "variable_1", "variable_2", "metric", "signed",
  "association", "omitted_derived_pair"
)
stopifnot(all(fig2_required %in% names(fig2_data)))
fig2_data$signed <- as.logical(fig2_data$signed)
fig2_data$omitted_derived_pair <- as.logical(fig2_data$omitted_derived_pair)

fig2_order <- c(
  "Fv DNA", "Fv class", "SCN", "SCN class", "Soil pH",
  "RDX", "FDX", "FDX class", "Yield", "SDS tolerance", "Treatment"
)

fig2_labels <- setNames(
  c("Fv DNA", "Fv class", "SCN density", "SCN class", "Soil pH",
    "RDX", "FDX", "FDX class", "Yield", "SDS resistance", "Seed treatment"),
  fig2_order
)
fig2_metrics <- c(
  "Spearman rho" = "\u03c1",
  "Polyserial" = "PS",
  "Polychoric" = "PC",
  "Point-biserial" = "PB",
  "Eta" = "\u03b7",
  "Cramer's V" = "V"
)

fig2_key <- function(a, b) {
  paste(pmin(a, b), pmax(a, b), sep = " | ")
}

fig2_data$key <- fig2_key(fig2_data$variable_1, fig2_data$variable_2)
fig2_expected <- utils::combn(fig2_order, 2)
fig2_expected_keys <- fig2_key(fig2_expected[1, ], fig2_expected[2, ])
fig2_omitted <- fig2_data$omitted_derived_pair
fig2_signed <- fig2_data$signed

stopifnot(
  nrow(fig2_data) == 55L,
  !anyNA(fig2_omitted),
  !anyNA(fig2_signed),
  sum(fig2_omitted) == 3L,
  sum(is.finite(fig2_data$association)) == 52L,
  all(is.na(fig2_data$association[fig2_omitted])),
  all(is.finite(fig2_data$association[!fig2_omitted])),
  !anyDuplicated(fig2_data$key),
  setequal(fig2_data$key, fig2_expected_keys),
  all(fig2_data$metric %in% names(fig2_metrics)),
  setequal(
    fig2_data$key[fig2_omitted],
    fig2_key(c("Fv DNA", "SCN", "FDX"), c("Fv class", "SCN class", "FDX class"))
  ),
  all(abs(fig2_data$association[!fig2_omitted]) <= 1),
  all(fig2_data$association[!fig2_omitted & !fig2_signed] >= 0)
)

# ------------------------------------------------------------
# Figure design: original color values, tile size, layout, labels
# ------------------------------------------------------------
fig2_signed_palette <- grDevices::colorRampPalette(
  c("#A71930", "#FFFFFF", "#225B9E")
)(256)
fig2_unsigned_palette <- grDevices::colorRampPalette(
  c("#FFFFFF", "#287B77")
)(256)

fig2_fill <- function(value, signed) {
  p <- if (signed) (value + 1) / 2 else value
  idx <- min(256L, max(1L, floor(p * 256) + 1L))
  if (signed) fig2_signed_palette[idx] else fig2_unsigned_palette[idx]
}

fig2_format <- function(value) {
  # Match the approved figure: two decimal places, with the smallest
  # nonzero coefficients displayed as inequalities.
  if (abs(value) >= 0.005) return(sprintf("%.2f", value))
  if (value == 0) return("0.00")
  if (value > 0) "<0.01" else ">-0.01"
}

fig2_width <- 7.50
fig2_height <- 7.04

fig2_draw <- function(dat = fig2_data, family = fig2_font) {
  u <- function(x) grid::unit(x, "inches")
  grid::grid.newpage()

  # Square matrix, in inches on the exported graphics device.
  tile <- 0.58135
  left <- 1.19931
  bottom <- 0.12
  top <- bottom + 10 * tile
  tile_side <- 0.95 * tile

  text_at <- function(label, x, y, size = 10, face = "plain",
                      colour = "#000000", just = "centre", rot = 0) {
    grid::grid.text(
      label, x = u(x), y = u(y), just = just, rot = rot,
      gp = grid::gpar(fontfamily = family, fontsize = size,
                     fontface = face, col = colour)
    )
  }

  # Hatched tile, with each hatch segment clipped geometrically
  # to the square. No ggpattern or other add-on package needed.
  hatch_tile <- function(cx, cy, side) {
    grid::grid.rect(
      x = u(cx), y = u(cy), width = u(side), height = u(side),
      gp = grid::gpar(fill = "#EEEEEE", col = "#CBCBCB", lwd = 0.5)
    )
    x0 <- cx - side / 2
    y0 <- cy - side / 2
    for (b in seq(-side, side, by = 0.15)) {
      xa <- max(0, -b)
      xb <- min(side, side - b)
      if (xb > xa) {
        grid::grid.segments(
          x0 = u(x0 + xa), y0 = u(y0 + xa + b),
          x1 = u(x0 + xb), y1 = u(y0 + xb + b),
          gp = grid::gpar(col = "#CBCBCB", lwd = 0.75)
        )
      }
    }
    # Small opaque background behind the omission symbol.
    grid::grid.rect(
      x = u(cx), y = u(cy), width = u(0.17), height = u(0.15),
      gp = grid::gpar(fill = "#EEEEEE", col = NA)
    )
    text_at("\u2014", cx, cy, size = 11, colour = "#555555")
  }

  # Only the upper triangle; the first column and last row
  # of a conventional full matrix are not needed.
  for (i in seq_len(10L)) {
    for (j in seq.int(i, 10L)) {
      k <- fig2_key(fig2_order[i], fig2_order[j + 1L])
      a <- dat[match(k, dat$key), , drop = FALSE]
      cx <- left + (j - 0.5) * tile
      cy <- top - (i - 0.5) * tile

      if (a$omitted_derived_pair) {
        hatch_tile(cx, cy, tile_side)
      } else {
        grid::grid.rect(
          x = u(cx), y = u(cy),
          width = u(tile_side), height = u(tile_side),
          gp = grid::gpar(
            fill = fig2_fill(a$association, a$signed),
            col = "#C7C7C7", lwd = 0.45
          )
        )
        text_at(fig2_format(a$association), cx,
                top - (i - 1 + 0.41) * tile,
                size = 10.8, face = "bold")
        text_at(unname(fig2_metrics[a$metric]), cx,
                top - (i - 1 + 0.73) * tile,
                size = 7.6, colour = "#353535")
      }
    }
  }

  # Row and column labels.
  for (i in seq_len(10L)) {
    text_at(
      unname(fig2_labels[fig2_order[i]]),
      left - 0.056, top - (i - 0.5) * tile,
      size = 9.8, just = c("right", "centre")
    )
    text_at(
      unname(fig2_labels[fig2_order[i + 1L]]),
      left + (i - 0.5) * tile, top + 0.085,
      size = 9.8, just = c("left", "centre"), rot = 52
    )
  }

  # Two horizontal color scales in the open lower-left triangle.
  colourbar <- function(x, y, palette, ticks, labels, lim, title) {
    w <- 2.241
    h <- 0.1359
    n <- length(palette)
    grid::grid.rect(
      x = u(x + (seq_len(n) - 0.5) * w / n), y = u(y + h / 2),
      width = u(w / n + 0.0008), height = u(h),
      gp = grid::gpar(fill = palette, col = NA)
    )
    grid::grid.rect(
      x = u(x + w / 2), y = u(y + h / 2),
      width = u(w), height = u(h),
      gp = grid::gpar(fill = NA, col = "#000000", lwd = 0.5)
    )
    xx <- x + (ticks - lim[1]) / diff(lim) * w
    grid::grid.segments(
      x0 = u(xx), y0 = u(rep(y, length(xx))),
      x1 = u(xx), y1 = u(rep(y - 0.031, length(xx))),
      gp = grid::gpar(col = "#000000", lwd = 0.6)
    )
    for (k in seq_along(xx)) {
      text_at(labels[k], xx[k], y - 0.105, size = 8)
    }
    text_at(title, x, y + h + 0.114, size = 9, just = c("left", "centre"))
  }

  colourbar(
    x = 1.42931, y = 2.12075, palette = fig2_signed_palette,
    ticks = c(-1, -0.5, 0, 0.5, 1),
    labels = c("\u22121.0", "\u22120.5", "0.0", "0.5", "1.0"),
    lim = c(-1, 1), title = "Signed correlation"
  )
  colourbar(
    x = 1.42931, y = 1.32045, palette = fig2_unsigned_palette,
    ticks = c(0, 0.5, 1), labels = c("0.0", "0.5", "1.0"),
    lim = c(0, 1), title = "Unsigned association"
  )
  text_at(
    "Hatched cells: directly derived pairs omitted",
    1.42931, 0.792, size = 8, colour = "#444444",
    just = c("left", "centre")
  )
  invisible(NULL)
}

# ------------------------------------------------------------
# Export: use Cairo to embed fonts and retain Greek symbols
# in the PDF. The PNG is 600 dpi for insertion into Word.
# ------------------------------------------------------------
if (!capabilities("cairo")) {
  stop("Cairo graphics support is required for this export.")
}

dir.create(fig2_out, recursive = TRUE, showWarnings = FALSE)
fig2_png <- file.path(fig2_out, "Figure_2_REV1_R.png")
fig2_pdf <- file.path(fig2_out, "Figure_2_REV1_R.pdf")

grDevices::png(
  filename = fig2_png, width = fig2_width, height = fig2_height,
  units = "in", res = 600, type = "cairo", bg = "white"
)
tryCatch(fig2_draw(), finally = grDevices::dev.off())

grDevices::cairo_pdf(
  filename = fig2_pdf, width = fig2_width, height = fig2_height,
  family = fig2_font, bg = "white"
)
tryCatch(fig2_draw(), finally = grDevices::dev.off())

stopifnot(file.exists(fig2_png), file.exists(fig2_pdf))
cat(
  "\nFigure 2 exported from 52 frozen associations (3 derived pairs omitted):\n",
  fig2_png, "\n", fig2_pdf, "\n", sep = ""
)

# In an Rmd, the exported figure can be displayed with:
# knitr::include_graphics(fig2_png)
