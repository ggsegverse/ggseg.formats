#' @section Where the coordinates sit:
#' No atlas stores world coordinates,
#' and nothing in an atlas is meant to be measured.
#' Each kind of geometry sits in its own frame.
#'
#' * 2D geometry ([atlas_geom()]) is in display units, not millimetres.
#'   Every view is centred on its own bounding box and the views are then
#'   packed side by side, so `x` and `y` describe a layout rather than
#'   anatomy. Cortical views come from an orthographic projection of an
#'   inflated surface; the rest from a rasterised voxel projection, where one
#'   unit is one voxel of the source volume.
#' * Subcortical meshes, and the deep-nuclei meshes a volume-built cerebellar
#'   atlas carries ([atlas_meshes()]), keep the source volume's own world
#'   millimetres. They are deliberately left where the volume put them.
#' * Tract centerlines ([atlas_centerlines()]) are translated onto their own
#'   collective centroid, and that translation is not kept anywhere in the
#'   atlas, so it cannot be undone from the object.
#' * Cortical, cerebellar and hippocampal surface geometry
#'   ([atlas_vertices()]) is vertex
#'   indices into a shared surface, not coordinates at all.
#'
#' The consequence worth knowing is that a frame belongs to one atlas.
#' Two atlases of different types need not line up in a single scene,
#' and a tract atlas will not line up against a reference surface.
#' Nothing in the ecosystem draws either combination today,
#' so this is a limit on what the coordinates mean,
#' not a fault you can currently see in a plot.
#'
#' Orientation is a different matter and is not slack:
#' handedness is checked when an atlas is built,
#' and a mirrored atlas is a bug.
#' See `?ggseg.extra` for what the atlases are for,
#' and why a 3D plot draws a reference surface rather than the brain the
#' parcellation came from.
#'
#' @keywords internal
#' @rawNamespace if (getRversion() < "4.3.0") importFrom("S7", "@")
"_PACKAGE"
