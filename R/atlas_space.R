#' Coordinate spaces an atlas's geometry can be in
#'
#' The closed vocabulary for [atlas_space()]. The pipelines put anatomical
#' geometry in `"mni305"`, so a freshly built atlas reports that; `"mni152"`
#' names a source space an atlas may still be in if it was built by hand.
#' @return A character vector of the accepted spaces.
#' @seealso [atlas_space()], which reads the one an atlas records, and
#'   [atlas_surfaces()], a separate vocabulary for the surface a vertex-indexed
#'   atlas is drawn on.
#' @export
#' @examples
#' atlas_spaces()
atlas_spaces <- function() {
  c("mni305", "mni152")
}


#' The coordinate space an atlas's geometry is in
#'
#' Says what an atlas's *coordinates* mean, so that two atlases can be checked
#' against each other before being drawn in one scene. `NULL` means the space
#' is not known, which is the honest answer for an atlas built before this was
#' recorded -- not a licence to assume it matches.
#'
#' @details
#' Coordinate payloads only, which means subcortical meshes and tract
#' centerlines. Cortical and cerebellar atlases store vertex *indices* into a
#' shared surface, so they report [atlas_surface()] instead and leave this
#' `NULL`; the frame their mesh sits in is recorded on the mesh, by
#' [get_mesh_space()].
#'
#' 2D geometry is out of scope — those coordinates are display units arranged
#' for layout. See `?ggseg.formats` for where each kind of geometry sits.
#'
#' @param atlas A `ggseg_atlas`.
#' @return One of [atlas_spaces()], or `NULL` when the space is not recorded.
#' @family atlas accessors
#' @seealso [atlas_spaces()] for the vocabulary.
#' @export
#' @examples
#' # NULL for a cortical atlas: it holds vertex indices, not coordinates.
#' atlas_space(dk())
atlas_space <- function(atlas) {
  atlas <- as_ggseg_atlas(atlas)
  # An atlas serialised before this property existed carries no such
  # attribute, and S7::prop() errors on it rather than returning NULL.
  attr(atlas, "space", exact = TRUE)
}


#' Check a coordinate space against the vocabulary
#' @noRd
validate_space <- function(space) {
  if (is.null(space)) {
    return(NULL)
  }
  if (!is.character(space) || length(space) != 1L || is.na(space)) {
    cli::cli_abort(c(
      "{.arg space} must be a single string, or {.code NULL} when unknown.",
      "i" = "Accepted: {.val {atlas_spaces()}}."
    ))
  }
  if (!space %in% atlas_spaces()) {
    cli::cli_abort(c(
      "{.arg space} must be one of {.val {atlas_spaces()}}, not
       {.val {space}}.",
      "i" = "Use {.code NULL} when the space is not known."
    ))
  }
  space
}
