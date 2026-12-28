# Create hippocampal atlas data

Creates a data object for hippocampal atlases. Hippocampal atlases use
polygons from the HippUnfold unfolded hippocampal surface for 2D
rendering and vertex indices into the per-hemisphere HippUnfold
midthickness mesh (see
[`get_hippocampal_mesh()`](https://ggsegverse.github.io/ggseg.formats/reference/get_hippocampal_mesh.md))
for 3D rendering. The two hemispheres share one unfolded template, so a
label's hemisphere comes from the atlas core, not from its vertex
indices.

## Usage

``` r
ggseg_data_hippocampal(geom = NULL, vertices = NULL, ...)
```

## Arguments

- geom:

  2D geometry for rendering, stored in the single `geom` slot: either an
  sf data.frame (columns `label`, `view`, `geometry`) or a
  `brain_polygons` data.frame (see
  [`sf_to_polygons()`](https://ggsegverse.github.io/ggseg.formats/reference/sf_to_polygons.md)).
  The class of `geom` determines the rendering path used downstream.

- vertices:

  data.frame with columns label and vertices (list-column of integer
  vectors). Each vector contains 0-based vertex indices into the
  HippUnfold midthickness surface of the label's hemisphere.

- ...:

  Captures a deprecated `sf` argument: if supplied it is converted to
  the polygon representation via
  [`sf_to_polygons()`](https://ggsegverse.github.io/ggseg.formats/reference/sf_to_polygons.md)
  and a deprecation warning is issued. Prefer passing 2D geometry via
  `geom`.

## Value

An object of class c("ggseg_data_hippocampal", "ggseg_atlas_data")

## Examples

``` r
data <- ggseg_data_hippocampal(
  vertices = data.frame(
    label = c("left_CA1", "left_CA2"),
    vertices = I(list(c(1L, 2L, 3L), c(4L, 5L, 6L)))
  )
)
```
