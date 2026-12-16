# Get a plottable palette for an atlas

Returns the atlas `palette` when it can tell the atlas's regions apart,
and otherwise a palette of automatically assigned, distinguishable
colours. Use this instead of reading
[`atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_palette.md)
directly whenever the palette is about to be drawn: some atlases are
built from colour lookup tables that give every region the same colour
(often black), and rendering those faithfully produces a solid
silhouette in which no region can be told from its neighbours.

## Usage

``` r
atlas_plot_palette(atlas)
```

## Arguments

- atlas:

  a `ggseg_atlas` object

## Value

Named character vector of colours keyed by label.

## Details

A palette is treated as unusable when every one of the atlas's regions
resolves to a single colour. Contextual geometry – the backdrop a slice
sits on, and the medial wall – is excluded from that judgement and keeps
its conventional grey in the fallback, so backdrop is never mistaken for
a parcel. The atlas says which rows those are, structurally: see
`is_context_label()`. Atlases with a single region, and palettes that
are merely dark but varied, are left untouched: this replaces palettes
that cannot be read, not palettes that are unusual.

Falling back warns, naming the atlas, because the fix belongs in the
atlas's colour lookup table. An atlas carrying no palette at all is a
supported, expected state rather than a broken table, so it falls back
silently.

## See also

[`atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_palette.md)
for the palette exactly as stored.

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
# A well-formed palette comes back untouched
identical(atlas_plot_palette(dk()), atlas_palette(dk()))
#> [1] TRUE
```
