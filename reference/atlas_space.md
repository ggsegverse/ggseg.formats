# The coordinate space an atlas's geometry is in

Says what an atlas's *coordinates* mean, so that two atlases can be
checked against each other before being drawn in one scene. `NULL` means
the space is not known, which is the honest answer for an atlas built
before this was recorded – not a licence to assume it matches.

## Usage

``` r
atlas_space(atlas)
```

## Arguments

- atlas:

  A `ggseg_atlas`.

## Value

One of
[`atlas_spaces()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_spaces.md),
or `NULL` when the space is not recorded.

## Details

This describes coordinate payloads only: the meshes of a subcortical
atlas, the deep-nuclei meshes a volume-built cerebellar atlas carries,
and the centerlines of a tract atlas.

It says nothing about a cortical or flatmap atlas, which stores vertex
*indices* into a shared surface rather than coordinates. Those atlases
leave it `NULL`, and a flatmap has no anatomical position to record in
the first place: its surface is unfolded, so it shares no frame with an
anatomical mesh and cannot be brought into one.

2D geometry is likewise out of scope. Those coordinates are display
units arranged for layout; see
[`?ggseg.formats`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg.formats-package.md)
for where each kind of geometry sits.

## See also

[`atlas_spaces()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_spaces.md)
for the vocabulary.

Other atlas accessors:
[`atlas_centerlines()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_centerlines.md),
[`atlas_context()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_context.md),
[`atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core.md),
[`atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_data.md),
[`atlas_display()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_display.md),
[`atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geom.md),
[`atlas_geometry_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geometry_type.md),
[`atlas_hemi()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_hemi.md),
[`atlas_labels()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_labels.md),
[`atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_meshes.md),
[`atlas_name()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_name.md),
[`atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_palette.md),
[`atlas_plot_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_plot_palette.md),
[`atlas_polygons()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_polygons.md),
[`atlas_provenance()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_provenance.md),
[`atlas_region_semantics()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_region_semantics.md),
[`atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.md),
[`atlas_schema_version()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.md),
[`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md),
[`atlas_surface()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_surface.md),
[`atlas_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_type.md),
[`atlas_undrawn()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_undrawn.md),
[`atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_vertices.md),
[`atlas_views()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views.md),
[`atlas_views_empty()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views_empty.md),
[`has_atlas_geometry`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.md),
[`legacy_region_map()`](https://ggsegverse.github.io/ggseg.formats/reference/legacy_region_map.md)

## Examples

``` r
# Not recorded for the bundled atlases built before the field existed.
atlas_space(dk())
#> NULL
```
