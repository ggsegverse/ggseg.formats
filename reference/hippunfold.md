# HippUnfold hippocampal subfield atlas

The hippocampal subfield atlas HippUnfold assigns by default, drawn on
the HippUnfold unfolded hippocampus: subiculum, CA1, CA2, CA3 and CA4
per hemisphere. The two unfolded sheets share one template and are
stored side by side, left then right, both in HippUnfold's orientation.

## Usage

``` r
hippunfold()
```

## Value

A `ggseg_atlas` object with components:

- atlas:

  Character. Atlas name ("hippunfold")

- type:

  Character. Atlas type ("hippocampal")

- palette:

  Named character vector of colours for each region

- data:

  A `ggseg_data_hippocampal` object containing:

  geom

  :   A `brain_polygons` table for 2D rendering

  vertices

  :   Vertex indices for each subfield

## Details

Subfields carry vertex indices into the per-hemisphere HippUnfold
midthickness meshes (see
[`get_hippocampal_mesh()`](https://ggsegverse.github.io/ggseg.formats/reference/get_hippocampal_mesh.md)).
The 2D geometry is stored in the sf-optional polygon (`geom`)
representation, so the atlas renders with ggseg without requiring sf
installed.

## Core columns

`core` carries one row per atlas region with the columns `hemi`,
`region`, `label` and `names`, plus the atlas's own grouping column.
`label` is the stable atlas identifier and the key the palette and the
geometry are keyed on; `region` is a short, hemisphere-free key derived
from it; `names` is the curated long-form display name, spelled out to
read well in a figure legend.

`region` held the long-form name until version 0.1.0. `names` is not a
record of those old values – use
[`legacy_region_map()`](https://ggsegverse.github.io/ggseg.formats/reference/legacy_region_map.md)
to translate them.

## References

DeKraker J, Haast RAM, Yousif MD, et al. (2022). Automated hippocampal
unfolding for morphometry and subfield segmentation with HippUnfold.
eLife, 11:e77945.
[doi:10.7554/eLife.77945](https://doi.org/10.7554/eLife.77945)

## See also

[`dk()`](https://ggsegverse.github.io/ggseg.formats/reference/dk.md) for
cortical parcellation,
[`aseg()`](https://ggsegverse.github.io/ggseg.formats/reference/aseg.md)
for subcortical structures,
[`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.md)
for the cerebellum,
[`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
for the atlas class constructor

Other ggseg_atlases:
[`aseg()`](https://ggsegverse.github.io/ggseg.formats/reference/aseg.md),
[`dk()`](https://ggsegverse.github.io/ggseg.formats/reference/dk.md),
[`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.md),
[`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.md)

## Examples

``` r
hippunfold()
#> 
#> ── hippunfold ggseg atlas ──────────────────────────────────────────────────────
#> Type: hippocampal
#> Regions: 5
#> Hemispheres: left, right
#> Views: flatmap
#> Palette: ✔
#> Rendering: ✔ ggseg
#> ✔ ggseg3d (vertices)
#> ────────────────────────────────────────────────────────────────────────────────
#>     hemi    region           label   display
#> 1   left subiculum  left_Subiculum subiculum
#> 2   left       ca1        left_CA1       CA1
#> 3   left       ca2        left_CA2       CA2
#> 4   left       ca3        left_CA3       CA3
#> 5   left       ca4        left_CA4       CA4
#> 6  right subiculum right_Subiculum subiculum
#> 7  right       ca1       right_CA1       CA1
#> 8  right       ca2       right_CA2       CA2
#> 9  right       ca3       right_CA3       CA3
#> 10 right       ca4       right_CA4       CA4
atlas_regions(hippunfold())
#>  [1] "subiculum" "ca1"       "ca2"       "ca3"       "ca4"       "subiculum"
#>  [7] "ca1"       "ca2"       "ca3"       "ca4"      
```
