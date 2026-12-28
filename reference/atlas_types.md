# The atlas types this ecosystem draws

The closed vocabulary `type` takes. It is governed rather than open:
each type names a geometry contract that the plotting packages know how
to read, so a new one is a deliberate addition here, not something a
caller invents.

## Usage

``` r
atlas_types(from_volume = NULL)
```

## Arguments

- from_volume:

  Optionally filter by geometry provenance. `TRUE` returns the types
  delineated on a labelled volume, `FALSE` those built from streamlines
  or surface labels. The default, `NULL`, returns every type.

## Value

Character vector of the valid atlas types.

## Details

Read it rather than writing the strings out: a copied list goes stale
silently, and the omission shows up as a type being rejected for no
reason.

`from_volume` answers where a type's geometry comes from, so a caller
that only handles one provenance can filter rather than restate the
list. `tract` is built from streamlines and `hippocampal` from surface
labels on the HippUnfold template; the rest are delineated on a labelled
volume, which is why a lookup table can describe them and cannot
describe the other two.

## See also

[`assert_atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/assert_atlas_core.md),
[core_contract](https://ggsegverse.github.io/ggseg.formats/reference/core_contract.md)

## Examples

``` r
atlas_types()
#> [1] "cortical"     "subcortical"  "tract"        "cerebellar"   "white_matter"
#> [6] "hippocampal" 

atlas_type(dk()) %in% atlas_types()
#> [1] TRUE

# the types a lookup table can describe
atlas_types(from_volume = TRUE)
#> [1] "cortical"     "subcortical"  "cerebellar"   "white_matter"
```
