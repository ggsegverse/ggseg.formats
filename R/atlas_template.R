#' Templates this package draws vertex-based atlases on
#'
#' A vertex-based atlas stores indices, not coordinates, so the indices only
#' mean something against one named template: the same number points at
#' different anatomy on a different subject.
#'
#' A template is not a surface. `fsaverage5` is a FreeSurfer subject and SUIT
#' a cerebellar template; each *has* surfaces -- pial, white, inflated, the
#' SUIT flatmap -- and those are what a mesh is drawn from. FreeSurfer's own
#' layout says it: `$SUBJECTS_DIR/fsaverage5/surf/lh.pial` is the subject,
#' then the surface.
#'
#' There is one template per structure, so it follows from the atlas type
#' rather than being recorded on the atlas. Cortical atlases are drawn on
#' fsaverage5, cerebellar ones on SUIT, hippocampal ones on the HippUnfold
#' unfolded hippocampus. Atlases that carry their own geometry
#' -- subcortical meshes, tract centerlines -- have a coordinate space
#' instead, see [atlas_space()].
#'
#' @return A character vector of template names.
#' @family mesh spaces
#' @seealso [atlas_template()] for the template a given atlas is drawn on,
#'   and `ggseg.meshes::available_cortical_surfaces()` for the surfaces of
#'   one.
#' @export
#' @examples
#' atlas_templates()
atlas_templates <- function() {
  c("fsaverage5", "suit", "hippunfold")
}


#' The template an atlas's vertex indices point into
#'
#' Vertex-based atlases store indices rather than coordinates, so the
#' template is what makes them mean anything. Returns `NULL` for an atlas
#' whose geometry is coordinates: subcortical and tract atlases carry their
#' own meshes and centerlines and have a space, not a template.
#'
#' @param atlas A `ggseg_atlas` object.
#' @return A single template name, or `NULL` when the atlas carries no
#'   vertices.
#' @family atlas accessors
#' @export
#' @examples
#' atlas_template(dk())
#' atlas_template(aseg())
atlas_template <- function(atlas) {
  atlas <- as_ggseg_atlas(atlas)
  template_of(atlas_slot(atlas, "type"), atlas_slot(atlas, "data"))
}


#' @rdname atlas_template
#' @description `atlas_surface()` is the former name. It called a template a
#'   surface, which collided with the surfaces a template has: passing its
#'   result to a `surface` argument was a category error that read like the
#'   obvious thing to write.
#' @export
atlas_surface <- function(atlas) {
  lifecycle::deprecate_warn(
    "0.0.4.9060",
    "atlas_surface()",
    "atlas_template()"
  )
  atlas_template(atlas)
}


#' @rdname atlas_templates
#' @export
atlas_surfaces <- function() {
  lifecycle::deprecate_warn(
    "0.0.4.9060",
    "atlas_surfaces()",
    "atlas_templates()"
  )
  atlas_templates()
}


#' The template, without coercing or re-validating the atlas
#'
#' One template per structure, so the type names it. A new unfolded anatomy
#' arrives as its own atlas type and gains a branch here, rather than being
#' recorded per atlas.
#'
#' @param type The atlas type.
#' @param data The atlas data container.
#' @return A template name, or `NULL` when the geometry is coordinates.
#' @noRd
template_of <- function(type, data) {
  vertices <- data$vertices
  if (is.null(vertices) || !nrow(vertices)) {
    return(NULL)
  }
  switch(
    type,
    cortical = "fsaverage5",
    cerebellar = "suit",
    hippocampal = "hippunfold",
    NULL
  )
}
