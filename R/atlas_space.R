#' Coordinate spaces an atlas's geometry can be in
#'
#' The closed vocabulary for [atlas_space()]. `"mni305"` is the space the
#' creation pipelines put anatomical geometry in, so a freshly built atlas
#' reports that; the other entries name a source space an atlas may still be
#' in if it was built before the pipelines converted, or by hand.
#' @return A character vector of the accepted spaces.
#' @seealso [atlas_space()], which reads the one an atlas records.
#' @export
#' @examples
#' atlas_spaces()
atlas_spaces <- function() {
  c("mni305", "mni152", "suit")
}


#' The coordinate space an atlas's geometry is in
#'
#' Says what an atlas's *coordinates* mean, so that two atlases can be checked
#' against each other before being drawn in one scene. `NULL` means the space
#' is not known, which is the honest answer for an atlas built before this was
#' recorded -- not a licence to assume it matches.
#'
#' @details
#' This describes coordinate payloads only: the meshes of a subcortical atlas,
#' the deep-nuclei meshes a volume-built cerebellar atlas carries, and the
#' centerlines of a tract atlas.
#'
#' It says nothing about a cortical or flatmap atlas, which stores vertex
#' *indices* into a shared surface rather than coordinates. Those atlases
#' leave it `NULL`, and a flatmap has no anatomical position to record in the
#' first place: its surface is unfolded, so it shares no frame with an
#' anatomical mesh and cannot be brought into one.
#'
#' 2D geometry is likewise out of scope. Those coordinates are display units
#' arranged for layout; see `?ggseg.formats` for where each kind of geometry
#' sits.
#'
#' @param atlas A `ggseg_atlas`.
#' @return One of [atlas_spaces()], or `NULL` when the space is not recorded.
#' @family atlas accessors
#' @seealso [atlas_spaces()] for the vocabulary.
#' @export
#' @examples
#' # Not recorded for the bundled atlases built before the field existed.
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
