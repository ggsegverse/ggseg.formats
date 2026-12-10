# Build the SUIT cerebellar atlas
#
# Gives ggseg.formats one bundled atlas of each kind: cortical = dk,
# subcortical = aseg, tract = tracula, cerebellar = suit.
#
# This used to import the finished atlas from ggsegSUIT. That package was
# deprecated into this one (its last commit, 8e39115 on 2026-08-04, says so)
# and is now archived, so the import could not be re-run and suit was the one
# bundled atlas nobody could rebuild -- which is why it alone still carried an
# S7 class vector frozen before `space` existed. The source volume and its
# lookup table are vendored under data-raw/suit_source/ because an archived
# repository is not somewhere to read build inputs from; `data-raw` is
# .Rbuildignore'd, so they add nothing to the package.
#
# The pipeline call is ggsegSUIT's own, so the atlas has the same provenance
# it always had.
#
# Prerequisites:
#   - ggseg.extra
#   - the SUIT MNI-to-SUIT deformation field, which the pipeline downloads
#     and caches on first use
#
# Run with: source("data-raw/make_suit_atlas.R")

devtools::load_all()
library(ggseg.extra) # nolint: library_call_linter. Not a package dependency.
library(dplyr) # nolint: library_call_linter.

source("data-raw/suit_metadata.R")

volume_file <- "data-raw/suit_source/atl-Anatom_space-MNI_dseg.nii"
tsv_file <- "data-raw/suit_source/atl-Anatom.tsv"

for (f in c(volume_file, tsv_file)) {
  if (!file.exists(f)) {
    cli::cli_abort("SUIT source not found: {.path {f}}.")
  }
}

cli::cli_h1("Building the SUIT cerebellar atlas")

tsv <- read.delim(tsv_file, stringsAsFactors = FALSE)
rgb <- col2rgb(tsv$color)
input_lut <- data.frame(
  idx = tsv$index,
  label = tsv$name,
  R = rgb["red", ],
  G = rgb["green", ],
  B = rgb["blue", ],
  stringsAsFactors = FALSE
)

suit_raw <- create_cerebellar_from_volume(
  input_volume = volume_file,
  input_lut = input_lut,
  atlas_name = "suit",
  output_dir = "data-raw/suit",
  skip_existing = FALSE,
  cleanup = FALSE
)

cli::cli_h2("Polishing the flatmap")

# Straight off the volume the flatmap outlines carry the voxel staircase --
# 10,626 points of digitisation, not detail. Simplifying to the `keep` floor
# and smoothing removes it. Raising `keep` is counterproductive here: more
# retained vertices means more staircase survives the smoothing, and 0.40 and
# 0.60 both came out visibly worse AND larger.
#
# The deep nuclei are excluded, so they stay byte-identical to the build this
# atlas has always shipped; only the flatmap moves. The exclusion is asserted
# below, because a pattern matching nothing would be silent.
nuclei_pattern <- "Dentate|Interposed|Fastigial"
stopifnot(
  "the nuclei pattern must match the deep nuclei" = any(grepl(
    nuclei_pattern,
    atlas_labels(suit_raw)
  ))
)
nuclei_before <- atlas_slot(suit_raw, "data")$meshes

suit_raw <- atlas_polish(
  suit_raw,
  keep = 0.25,
  smoothness = 0.7,
  exclude = nuclei_pattern
)

stopifnot(
  "polishing must leave the deep nuclei untouched" = identical(
    nuclei_before,
    atlas_slot(suit_raw, "data")$meshes
  )
)

cli::cli_h2("Restoring the published join keys")

# The source names the vermis as a hemisphere of its own (`Vermis_VI`), and the
# pipeline normalises that affix into the label, giving `midline_VI`. The
# published atlas spells those labels `vermis_VI`, and a label is the key users
# join their data on ecosystem-wide, so the upstream spelling is restored --
# through atlas_relabel(), which renames core, palette and geometry together
# rather than leaving them disagreeing. `hemi` keeps the vocabulary's
# `midline`, which is what the vermis anatomically is.
midline <- grep("^midline_", atlas_labels(suit_raw), value = TRUE)
suit_raw <- atlas_relabel(
  suit_raw,
  stats::setNames(sub("^midline_", "vermis_", midline), midline)
)

cli::cli_h2("Merging metadata")

# The volume's lookup table carries the parcel keys only, so the long-form
# `display` column comes from suit_metadata.R. `region` is taken off the label
# rather than from the pipeline, which lowercases it ("i iv" for "I_IV").
suit_core <- atlas_core(suit_raw)
suit_core$region <- sub("^(left|right|vermis)_", "", suit_core$label)
hit <- match(suit_core$region, suit_metadata$region)
stopifnot("every SUIT region must have a metadata row" = !anyNA(hit))
suit_core$display <- suit_metadata$display[hit]

# One write through the setter, so the validator sees the finished core rather
# than each intermediate state.
suit <- set_atlas_core(
  suit_raw,
  suit_core[, c("hemi", "region", "label", "display")]
)

cli::cli_alert_info("Regions: {nrow(atlas_core(suit))}")
print(suit)

usethis::use_data(suit, overwrite = TRUE)
cli::cli_alert_success(
  "Saved to {.file data/suit.rda}. Run {.file data-raw/make_sysdata.R} next."
)
