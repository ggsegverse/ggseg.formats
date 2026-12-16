# Get atlas vertices for 3D rendering

Returns vertices data joined with core region info and palette colours.
Used for cortical atlases with vertex-based rendering.

## Usage

``` r
atlas_vertices(atlas)
```

## Arguments

- atlas:

  a ggseg_atlas object

## Value

data.frame with vertices ready for 3D rendering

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
[`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md),
[`atlas_space()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_space.md),
[`atlas_template()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.md),
[`atlas_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_type.md),
[`atlas_undrawn()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_undrawn.md),
[`atlas_views()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views.md),
[`atlas_views_empty()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views_empty.md),
[`has_atlas_geometry`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.md),
[`legacy_region_map()`](https://ggsegverse.github.io/ggseg.formats/reference/legacy_region_map.md)

## Examples

``` r
verts <- atlas_vertices(dk())
head(verts)
#> ── <ggseg_vertices> data: 6 × 7 ────────────────────────────────────────────────
#> Vertices per region: 48 –232
#>                        label    vertices hemi                  region
#> 1                lh_bankssts <int [126]> left                bankssts
#> 2 lh_caudalanteriorcingulate  <int [67]> left caudalanteriorcingulate
#> 3     lh_caudalmiddlefrontal <int [232]> left     caudalmiddlefrontal
#> 4          lh_corpuscallosum <int [198]> left          corpuscallosum
#> 5                  lh_cuneus <int [102]> left                  cuneus
#> 6              lh_entorhinal  <int [48]> left              entorhinal
#>                             display         lobe  colour
#> 1 banks of superior temporal sulcus     temporal #196428
#> 2         caudal anterior cingulate    cingulate #7D64A0
#> 3             caudal middle frontal      frontal #641900
#> 4                   corpus callosum white matter #784632
#> 5                            cuneus    occipital #DC1464
#> 6                        entorhinal     temporal #DC140A
```
