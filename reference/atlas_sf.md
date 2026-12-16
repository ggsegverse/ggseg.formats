# Get atlas data for 2D rendering

Returns sf data joined with core region info and palette colours. This
is the interception point used by ggseg for plotting: it always returns
sf geometry, converting from the polygon representation when needed.

## Usage

``` r
atlas_sf(atlas)
```

## Arguments

- atlas:

  a ggseg_atlas object

## Value

sf data.frame ready for plotting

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
[`atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_meshes.md),
[`atlas_name()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_name.md),
[`atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_palette.md),
[`atlas_plot_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_plot_palette.md),
[`atlas_polygons()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_polygons.md),
[`atlas_provenance()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_provenance.md),
[`atlas_region_semantics()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_region_semantics.md),
[`atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.md),
[`atlas_schema_version()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.md),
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
sf_data <- atlas_sf(dk())
head(sf_data)
#> Simple feature collection with 6 features and 7 fields
#> Geometry type: MULTIPOLYGON
#> Dimension:     XY
#> Bounding box:  xmin: 56.80552 ymin: 6.160607 xmax: 1624.928 ymax: 78.74529
#> CRS:           NA
#>          label     view hemi region display lobe                       geometry
#> 181 lh_unknown inferior <NA>   <NA>    <NA> <NA> MULTIPOLYGON (((60.04165 58...
#> 182 lh_unknown  lateral <NA>   <NA>    <NA> <NA> MULTIPOLYGON (((306.684 22....
#> 183 lh_unknown   medial <NA>   <NA>    <NA> <NA> MULTIPOLYGON (((561.4976 69...
#> 184 rh_unknown inferior <NA>   <NA>    <NA> <NA> MULTIPOLYGON (((1130.029 65...
#> 185 rh_unknown  lateral <NA>   <NA>    <NA> <NA> MULTIPOLYGON (((1376.877 14...
#> 186 rh_unknown   medial <NA>   <NA>    <NA> <NA> MULTIPOLYGON (((1539.089 20...
#>     colour
#> 181   <NA>
#> 182   <NA>
#> 183   <NA>
#> 184   <NA>
#> 185   <NA>
#> 186   <NA>
```
