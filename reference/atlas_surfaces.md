# Reference surfaces this package draws vertex-based atlases on

A vertex-based atlas stores indices, not coordinates, so the indices
only mean something against one named surface: the same number points at
different anatomy on a different mesh.

## Usage

``` r
atlas_surfaces()
```

## Value

A character vector of surface names.

## Details

There is one surface per structure, so the surface follows from the
atlas type rather than being recorded on the atlas. Cortical atlases are
drawn on fsaverage5, cerebellar ones on the bundled SUIT flatmap.
Atlases that carry their own geometry – subcortical meshes, tract
centerlines – have a coordinate space instead, see
[`atlas_space()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_space.md).

## See also

[`atlas_surface()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_surface.md)
for the surface a given atlas is drawn on.

Other mesh spaces:
[`brain_mesh()`](https://ggsegverse.github.io/ggseg.formats/reference/brain_mesh.md),
[`mesh_space()`](https://ggsegverse.github.io/ggseg.formats/reference/mesh_space.md),
[`set_mesh_space()`](https://ggsegverse.github.io/ggseg.formats/reference/set_mesh_space.md)

## Examples

``` r
atlas_surfaces()
#> [1] "fsaverage5" "suit"      
```
