# Check ggseg atlas class

These functions check both the class tag and structural validity by
passing the object through
[`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md).
An object that carries the right class but fails validation returns
`FALSE`.

## Usage

``` r
is_ggseg_atlas(x)

is_cortical_atlas(x)

is_subcortical_atlas(x)

is_tract_atlas(x)

is_cerebellar_atlas(x)

is_white_matter_atlas(x)

is_flatmap_atlas(x)

is_hippocampal_atlas(x)

is_wm_atlas(x)

is_brain_atlas(x)
```

## Arguments

- x:

  an object

## Value

logical

## Functions

- `is_flatmap_atlas()`: Is this a flatmap atlas? The regions of a
  flatmap tile one continuous unfolded sheet, so removing a region
  leaves a hole in the sheet rather than revealing a backdrop behind it
  — which is why the region verbs demote the unkept regions of a flatmap
  to context instead of deleting their geometry.

## See also

[`assert_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/assert_ggseg_atlas.md),
which aborts with the reason instead of reducing it to `FALSE`.

## Examples

``` r
is_ggseg_atlas(dk())
#> [1] TRUE
is_cortical_atlas(dk())
#> [1] TRUE
is_subcortical_atlas(aseg())
#> [1] TRUE
is_tract_atlas(tracula())
#> [1] TRUE
```
