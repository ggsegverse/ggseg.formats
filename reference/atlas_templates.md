# Templates this package draws vertex-based atlases on

A vertex-based atlas stores indices, not coordinates, so the indices
only mean something against one named template: the same number points
at different anatomy on a different subject.

## Usage

``` r
atlas_templates()

atlas_surfaces()
```

## Value

A character vector of template names.

## Details

A template is not a surface. `fsaverage5` is a FreeSurfer subject and
SUIT a cerebellar template; each *has* surfaces – pial, white, inflated,
the SUIT flatmap – and those are what a mesh is drawn from. FreeSurfer's
own layout says it: `$SUBJECTS_DIR/fsaverage5/surf/lh.pial` is the
subject, then the surface.

There is one template per structure, so it follows from the atlas type
rather than being recorded on the atlas. Cortical atlases are drawn on
fsaverage5, cerebellar ones on SUIT, hippocampal ones on the HippUnfold
unfolded hippocampus. Atlases that carry their own geometry –
subcortical meshes, tract centerlines – have a coordinate space instead,
see
[`atlas_space()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_space.md).

## See also

[`atlas_template()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.md)
for the template a given atlas is drawn on, and
`ggseg.meshes::available_cortical_surfaces()` for the surfaces of one.

Other mesh spaces:
[`brain_mesh()`](https://ggsegverse.github.io/ggseg.formats/reference/brain_mesh.md),
[`mesh_space()`](https://ggsegverse.github.io/ggseg.formats/reference/mesh_space.md),
[`set_mesh_space()`](https://ggsegverse.github.io/ggseg.formats/reference/set_mesh_space.md)

## Examples

``` r
atlas_templates()
#> [1] "fsaverage5" "suit"       "hippunfold"
```
