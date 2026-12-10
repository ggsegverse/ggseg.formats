# Coordinate spaces an atlas's geometry can be in

The closed vocabulary for
[`atlas_space()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_space.md).
The pipelines put anatomical geometry in `"mni305"`, so a freshly built
atlas reports that; `"mni152"` names a source space an atlas may still
be in if it was built by hand.

## Usage

``` r
atlas_spaces()
```

## Value

A character vector of the accepted spaces.

## See also

[`atlas_space()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_space.md),
which reads the one an atlas records, and
[`atlas_surfaces()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_surfaces.md),
a separate vocabulary for the surface a vertex-indexed atlas is drawn
on.

## Examples

``` r
atlas_spaces()
#> [1] "mni305" "mni152"
```
