# Coordinate spaces an atlas's geometry can be in

The closed vocabulary for
[`atlas_space()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_space.md).
`"mni305"` is the space the creation pipelines put anatomical geometry
in, so a freshly built atlas reports that; the other entries name a
source space an atlas may still be in if it was built before the
pipelines converted, or by hand.

## Usage

``` r
atlas_spaces()
```

## Value

A character vector of the accepted spaces.

## See also

[`atlas_space()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_space.md),
which reads the one an atlas records.

## Examples

``` r
atlas_spaces()
#> [1] "mni305" "mni152" "suit"  
```
