# Get atlas meshes for 3D rendering

Returns meshes data joined with core region info and palette colours.
Used for subcortical and tract atlases.

## Usage

``` r
atlas_meshes(atlas)
```

## Arguments

- atlas:

  a ggseg_atlas object

## Value

data.frame with meshes ready for 3D rendering

## See also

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
[`atlas_name()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_name.md),
[`atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_palette.md),
[`atlas_plot_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_plot_palette.md),
[`atlas_polygons()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_polygons.md),
[`atlas_provenance()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_provenance.md),
[`atlas_region_semantics()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_region_semantics.md),
[`atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.md),
[`atlas_schema_version()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.md),
[`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md),
[`atlas_space()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_space.md),
[`atlas_template()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.md),
[`atlas_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_type.md),
[`atlas_undrawn()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_undrawn.md),
[`atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_vertices.md),
[`atlas_views()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views.md),
[`atlas_views_empty()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views_empty.md),
[`has_atlas_geometry`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.md),
[`legacy_region_map()`](https://ggsegverse.github.io/ggseg.formats/reference/legacy_region_map.md)

## Examples

``` r
meshes <- atlas_meshes(aseg())
head(meshes)
#> ── <ggseg_meshes> data: 6 × 7 ──────────────────────────────────────────────────
#>                    label vertices faces
#> 1 Left-Cerebellum-Cortex    10618 21228
#> 2          Left-Thalamus     1864  3724
#> 3           Left-Caudate     1512  3028
#> 4           Left-Putamen     1998  3992
#> 5          Left-Pallidum      723  1442
#> 6             Brain-Stem     4608  9212
```
