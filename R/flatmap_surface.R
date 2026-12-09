#' Reference surfaces this package draws vertex-based atlases on
#'
#' A vertex-based atlas stores indices, not coordinates, so the indices only
#' mean something against one named surface: the same number points at
#' different anatomy on a different mesh.
#'
#' There is one surface per structure, so the surface follows from the atlas
#' type rather than being recorded on the atlas. Cortical atlases are drawn
#' on fsaverage5, cerebellar ones on the bundled SUIT flatmap. Atlases that
#' carry their own geometry -- subcortical meshes, tract centerlines -- have
#' a coordinate space instead, see [atlas_space()].
#'
#' @return A character vector of surface names.
#' @family mesh spaces
#' @seealso [atlas_surface()] for the surface a given atlas is drawn on.
#' @export
#' @examples
#' atlas_surfaces()
atlas_surfaces <- function() {
  c("fsaverage5", "suit")
}


#' The reference surface an atlas's vertex indices point into
#'
#' Vertex-based atlases store indices rather than coordinates, so the surface
#' is what makes them mean anything. Returns `NULL` for an atlas whose
#' geometry is coordinates: subcortical and tract atlases carry their own
#' meshes and centerlines and have a space, not a surface.
#'
#' @param atlas A `ggseg_atlas` object.
#' @return A single surface name, or `NULL` when the atlas carries no
#'   vertices.
#' @family atlas accessors
#' @export
#' @examples
#' atlas_surface(dk())
#' atlas_surface(aseg())
atlas_surface <- function(atlas) {
  atlas <- as_ggseg_atlas(atlas)
  surface_of(atlas_slot(atlas, "type"), atlas_slot(atlas, "data"))
}


#' The surface, without coercing or re-validating the atlas
#'
#' One flatmap per structure, so the type names the surface. A new unfolded
#' anatomy -- a hippocampal flatmap, say -- arrives as its own atlas type
#' and gains a branch here, rather than being recorded per atlas.
#'
#' @param type The atlas type.
#' @param data The atlas data container.
#' @return A surface name, or `NULL` when the geometry is coordinates.
#' @noRd
surface_of <- function(type, data) {
  vertices <- data$vertices
  if (is.null(vertices) || !nrow(vertices)) {
    return(NULL)
  }
  switch(type, cortical = "fsaverage5", cerebellar = "suit", NULL)
}
