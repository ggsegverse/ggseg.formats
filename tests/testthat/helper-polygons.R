make_polygon <- function(coords = c(0, 0, 1, 0, 1, 1, 0, 0)) {
  sf::st_polygon(list(matrix(coords, ncol = 2, byrow = TRUE)))
}

make_polygon2 <- function() {
  coords <- c(2, 0, 3, 0, 3, 1, 2, 0)
  sf::st_polygon(list(matrix(coords, ncol = 2, byrow = TRUE)))
}

# The bundled atlases now ship as brain_polygons.
dk_sf_atlas <- function() {
  as_sf_atlas(dk())
}

dk_sf_geom <- function() atlas_geom(dk_sf_atlas())


# Representation-agnostic fixture geometry --------------------------------
# A spec is a list of ring entries.
ring <- function(label, view, coords) {
  list(label = label, view = view, coords = coords)
}

ring_square <- function(label, view, x_off, y_off, size = 1) {
  ring(
    label,
    view,
    c(
      x_off,
      y_off,
      x_off + size,
      y_off,
      x_off + size,
      y_off + size,
      x_off,
      y_off
    )
  )
}

rings_as_sf <- function(spec) {
  sf::st_sf(
    label = vapply(spec, `[[`, character(1), "label"),
    view = vapply(spec, `[[`, character(1), "view"),
    geometry = sf::st_sfc(lapply(spec, function(r) {
      sf::st_polygon(list(matrix(r$coords, ncol = 2, byrow = TRUE)))
    }))
  )
}

rings_as_polygons <- function(spec) {
  flat <- do.call(
    rbind,
    lapply(spec, function(r) {
      m <- matrix(r$coords, ncol = 2, byrow = TRUE)
      data.frame(
        label = r$label,
        view = r$view,
        x = m[, 1],
        y = m[, 2],
        group = 1,
        subgroup = 1
      )
    })
  )
  polygons_renest(as_tbl(flat))
}

rings_as_geom <- function(spec, polygons = FALSE) {
  if (polygons) rings_as_polygons(spec) else rings_as_sf(spec)
}


# Two labels differing only in case, plus a context outline.
make_case_atlas <- function(polygons = TRUE) {
  spec <- list(
    ring_square("lh_Area_1", "axial_1", 0, 0),
    ring_square("lh_area_1", "axial_1", 2, 0),
    ring_square("lh_other", "axial_1", 4, 0),
    ring_square("Cortex", "axial_1", 6, 0),
    ring_square("lh_Area_1", "axial_2", 10, 0),
    ring_square("lh_area_1", "axial_2", 12, 0),
    ring_square("lh_other", "axial_2", 14, 0),
    ring_square("Cortex", "axial_2", 16, 0)
  )
  core <- data.frame(
    hemi = c("left", "left", "left"),
    region = c("Area_1", "area_1", "Other_other"),
    label = c("lh_Area_1", "lh_area_1", "lh_other"),
    display = c("Area 1", "area 1", "Other other")
  )
  ggseg_atlas(
    atlas = "test",
    type = "cortical",
    core = core,
    palette = setNames(c("#FF0000", "#00FF00", "#0000FF"), core$label),
    data = ggseg_data_cortical(geom = rings_as_geom(spec, polygons))
  )
}

case_geom_labels <- function(x) {
  geom <- atlas_geom(x)
  if (inherits(geom, "brain_polygons")) {
    polygons_unnest(geom)$label
  } else {
    geom$label
  }
}


# Two-region core plus matching brain_polygons geometry.
type_fixture_core <- function() {
  data.frame(
    hemi = c("left", "right"),
    region = c("cst", "cst"),
    label = c("cst_left", "cst_right"),
    display = c("cst_left", "cst_right"),
    stringsAsFactors = FALSE
  )
}

type_fixture_geom <- function() {
  rings_as_polygons(list(
    ring_square("cst_left", "lateral", x_off = 0, y_off = 0),
    ring_square("cst_right", "lateral", x_off = 2, y_off = 0)
  ))
}

wm_geom_atlas <- function() {
  ggseg_atlas(
    atlas = "demo_wm_2d",
    type = "white_matter",
    core = type_fixture_core(),
    data = ggseg_data_white_matter(geom = type_fixture_geom())
  )
}

# Pre-3.0.0 shape: core beside separate sf/vertices/meshes slots.
legacy_structure_atlas <- function(type) {
  structure(
    list(
      atlas = paste0("legacy_", type),
      type = type,
      palette = NULL,
      core = type_fixture_core(),
      sf = type_fixture_geom(),
      vertices = NULL,
      meshes = NULL,
      provenance = NULL
    ),
    class = c("brain_atlas", "list")
  )
}


hippocampal_atlas_fixture <- function(polygons = FALSE) {
  spec <- list(
    ring("left_CA1", "flatmap", c(0, 0, 1, 0, 1, 1, 0, 0)),
    ring("right_CA1", "flatmap", c(2, 0, 3, 0, 3, 1, 2, 0))
  )
  vertices <- data.frame(label = c("left_CA1", "right_CA1"))
  vertices$vertices <- list(0L:2L, 0L:2L)
  ggseg_atlas(
    atlas = "hip",
    type = "hippocampal",
    core = data.frame(
      hemi = c("left", "right"),
      region = c("CA1", "CA1"),
      label = c("left_CA1", "right_CA1"),
      display = c("CA1", "CA1")
    ),
    data = ggseg_data_hippocampal(
      geom = rings_as_geom(spec, polygons),
      vertices = vertices
    )
  )
}
