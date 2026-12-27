# Build the bundled HippUnfold hippocampal meshes
#
# Reads the HippUnfold midthickness surfaces for the MNI152NLin2009cAsym
# template, one per hemisphere, from data-raw/hippunfold_source/ (see its
# README for provenance). These are the meshes a hippocampal atlas's vertex
# indices point into, so like the inflated cortical meshes they must never
# silently change: a rebuild is compared against what is bundled.
#
# Prerequisites:
#   - gifti package
#
# Run with: source("data-raw/make_hippocampal_mesh.R")

rlang::check_installed("gifti")

source_dir <- "data-raw/hippunfold_source"

read_midthickness <- function(hemi) {
  file <- file.path(
    source_dir,
    paste0(
      "tpl-MNI152NLin2009cAsym_hemi-",
      hemi,
      "_space-T1w_den-0p5mm_label-hipp_midthickness.surf.gii"
    )
  )
  gii <- gifti::readgii(file)
  vertices <- as.data.frame(gii$data$pointset)
  names(vertices) <- c("x", "y", "z")
  faces <- as.data.frame(gii$data$triangle)
  names(faces) <- c("i", "j", "k")
  list(vertices = vertices, faces = faces)
}

hippocampal_mesh_hippunfold <- list(
  lh = read_midthickness("L"),
  rh = read_midthickness("R")
)

existing <- new.env()
load("R/sysdata.rda", envir = existing)

bundled <- existing$hippocampal_mesh_hippunfold
if (!is.null(bundled)) {
  for (hemi in names(bundled)) {
    stopifnot(
      identical(
        as.matrix(bundled[[hemi]]$faces),
        as.matrix(hippocampal_mesh_hippunfold[[hemi]]$faces)
      ),
      isTRUE(all.equal(
        bundled[[hemi]]$vertices,
        hippocampal_mesh_hippunfold[[hemi]]$vertices,
        tolerance = 1e-6
      ))
    )
  }
  cli::cli_alert_success("Rebuilt meshes are identical to the bundled ones")
}

for (hemi in names(hippocampal_mesh_hippunfold)) {
  mesh <- hippocampal_mesh_hippunfold[[hemi]]
  cli::cli_alert_info(
    "{hemi}: {nrow(mesh$vertices)} vertices, {nrow(mesh$faces)} faces"
  )
}

# Carry every other sysdata object through by name: the bundled atlases are
# dot-prefixed, so a plain ls() would drop them.
keep <- setdiff(
  ls(existing, all.names = TRUE),
  "hippocampal_mesh_hippunfold"
)
for (nm in keep) {
  assign(nm, get(nm, envir = existing))
}

to_save <- c("hippocampal_mesh_hippunfold", keep)
do.call(
  usethis::use_data,
  c(
    lapply(to_save, as.name),
    list(internal = TRUE, overwrite = TRUE, compress = "xz")
  )
)

reloaded <- new.env()
load("R/sysdata.rda", envir = reloaded)
stopifnot(all(
  ls(existing, all.names = TRUE) %in% ls(reloaded, all.names = TRUE)
))
cli::cli_alert_success(
  "Wrote R/sysdata.rda with {length(ls(reloaded, all.names = TRUE))} objects"
)
