#' Get brain surface mesh
#'
#' Retrieves a brain surface mesh for the specified hemisphere. This package
#' bundles the inflated fsaverage5 surface and no other. `pial`, `white`,
#' `smoothwm`, `orig`, `midthickness`, `semi-inflated` and `sphere` come from
#' [ggseg.meshes::get_cortical_mesh()], which cannot be called from here --
#' ggseg.meshes imports this package, so the dependency only runs one way.
#'
#' @param hemisphere `"lh"` or `"rh"`
#' @param surface Surface type. `"inflated"`, the default, is the only one
#'   bundled here; pass any other through `brain_meshes`, or fetch it from
#'   [ggseg.meshes::get_cortical_mesh()].
#' @param brain_meshes Optional user-supplied mesh data. Accepts either
#'   `list(lh = list(vertices, faces), rh = ...)` or the legacy
#'   `list(lh_inflated = list(vertices, faces), ...)` format.
#'
#' @return A list with `vertices` (data.frame with x, y, z) and `faces`
#'   (data.frame with i, j, k), or NULL if the mesh is not available. The face
#'   indices of the bundled inflated surfaces are **0-based** (0 to
#'   `nrow(vertices) - 1`), matching [get_cerebellar_mesh()]. Per-region
#'   subcortical meshes from [ggseg_data_subcortical()] are 1-based instead, and
#'   a user-supplied `brain_meshes` is returned exactly as given, so a consumer
#'   must not assume a single base across mesh sources.
#' @export
#' @examples
#' mesh <- get_brain_mesh("lh")
#' head(mesh$vertices)
get_brain_mesh <- function(
  hemisphere = c("lh", "rh"),
  surface = "inflated",
  brain_meshes = NULL
) {
  hemisphere <- match.arg(hemisphere)

  if (!is.null(brain_meshes)) {
    mesh <- brain_meshes[[hemisphere]]
    if (is.null(mesh)) {
      mesh <- brain_meshes[[paste(hemisphere, surface, sep = "_")]]
    }
    return(mesh)
  }

  if (surface == "inflated") {
    return(brain_mesh_inflated[[hemisphere]])
  }

  cli::cli_abort(c(
    "{.pkg ggseg.formats} bundles only the {.val inflated} surface, not
     {.val {surface}}.",
    "i" = "Use {.run ggseg.meshes::get_cortical_mesh()} for the other
           fsaverage5 surfaces, or pass {.arg brain_meshes}."
  ))
}


#' Get SUIT cerebellar surface mesh
#'
#' Retrieves the shared SUIT cerebellar surface mesh used for vertex-based
#' cerebellar atlas rendering. The mesh contains 28,935 original surface
#' vertices plus 1,078 additional vertices forming a cap over the
#' peduncular surface (where the cerebellum meets the brainstem). The cap
#' vertices (indices 28,935--30,012) are duplicates of the boundary loop
#' and a centroid, designed to render as an opaque grey wall when not
#' assigned to any atlas region.
#'
#' @return A list with `vertices` (data.frame with x, y, z) and `faces`
#'   (data.frame with i, j, k, 0-based indices).
#' @export
#' @examples
#' mesh <- get_cerebellar_mesh()
#' nrow(mesh$vertices)
get_cerebellar_mesh <- function() {
  cerebellar_mesh_suit
}


#' Get HippUnfold hippocampal surface mesh
#'
#' Retrieves the shared hippocampal midthickness mesh a hippocampal atlas's
#' vertex indices point into: the HippUnfold `0p5mm` template surface run on
#' the MNI152NLin2009cAsym template, one mesh per hemisphere. Vertex order is
#' the one HippUnfold uses for every surface of that density, including the
#' unfolded one, so an index means the same place on the folded and the flat
#' hippocampus.
#'
#' @param hemisphere `"lh"` or `"rh"`
#' @return A list with `vertices` (data.frame with x, y, z) and `faces`
#'   (data.frame with i, j, k, 0-based indices).
#' @export
#' @examples
#' mesh <- get_hippocampal_mesh("lh")
#' nrow(mesh$vertices)
get_hippocampal_mesh <- function(hemisphere = c("lh", "rh")) {
  hemisphere <- match.arg(hemisphere)
  hippocampal_mesh_hippunfold[[hemisphere]]
}
