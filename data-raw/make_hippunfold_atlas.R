# Build the HippUnfold hippocampal subfield atlas
#
# Gives ggseg.formats one bundled atlas of each kind: cortical = dk,
# subcortical = aseg, tract = tracula, cerebellar = suit, hippocampal =
# hippunfold.
#
# The inputs are HippUnfold's own BigBrain-derived subfield labels on the
# 0p5mm unfolded template, vendored under data-raw/hippunfold_source/ (see its
# README for the pinned upstream commits).
#
# Prerequisites:
#   - ggseg.extra with create_hippocampal_from_gifti()
#
# Run with: source("data-raw/make_hippunfold_atlas.R")

devtools::load_all()
library(ggseg.extra) # nolint

source("data-raw/hippunfold_metadata.R")

source_dir <- "data-raw/hippunfold_source"
label_files <- file.path(
  source_dir,
  sprintf("hemi-%s_den-0p5mm_label-hipp_subfields.label.gii", c("L", "R"))
)
for (f in label_files) {
  if (!file.exists(f)) {
    cli::cli_abort("HippUnfold source not found: {.path {f}}.")
  }
}

# The polygons are drawn on ggseg.extra's copy of the unfolded sheet; the
# vendored copy here is the pinned provenance. They must be the same file,
# or the vertex order the README promises is not the one that was used.
stopifnot(
  "ggseg.extra's unfolded sheet must match the vendored one" = identical(
    unname(tools::md5sum(file.path(
      source_dir,
      "tpl-avg_space-unfold_den-0p5mm_midthickness.surf.gii"
    ))),
    unname(tools::md5sum(hippunfold_flatmap_path()))
  )
)

cli::cli_h1("Building the HippUnfold hippocampal atlas")

hippunfold_raw <- create_hippocampal_from_gifti(
  label_files,
  atlas_name = "hippunfold",
  output_dir = "data-raw/hippunfold",
  skip_existing = FALSE,
  cleanup = FALSE
)

cli::cli_h2("Simplifying the outlines")

# The 0.5 mm triangulation leaves a fine stair along every subfield border
# that simplification removes without visible loss. Smoothing is left off:
# the sheet is a rectangle, and smoothing rounds its corners away.
hippunfold_raw <- atlas_polish(hippunfold_raw, keep = 0.25, smoothness = 0)

cli::cli_h2("Merging metadata")

hip_core <- atlas_core(hippunfold_raw)
hit <- match(hip_core$region, hippunfold_metadata$region)
stopifnot("every subfield must have a metadata row" = !anyNA(hit))
hip_core$display <- hippunfold_metadata$display[hit]

hippunfold <- set_atlas_core(
  hippunfold_raw,
  hip_core[, c("hemi", "region", "label", "display")]
)

cli::cli_alert_info("Regions: {nrow(atlas_core(hippunfold))}")
print(hippunfold)

usethis::use_data(hippunfold, overwrite = TRUE)
cli::cli_alert_success(
  "Saved to {.file data/hippunfold.rda}.
   Run {.file data-raw/make_sysdata.R} next."
)
