# The atlas types this ecosystem draws

The closed vocabulary `type` takes. It is governed rather than open:
each type names a geometry contract that the plotting packages know how
to read, so a new one is a deliberate addition here, not something a
caller invents.

## Usage

``` r
atlas_types()
```

## Value

Character vector of the valid atlas types.

## Details

Read it rather than writing the strings out: a copied list goes stale
silently, and the omission shows up as a type being rejected for no
reason.

## See also

[`assert_atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/assert_atlas_core.md),
[core_contract](https://ggsegverse.github.io/ggseg.formats/reference/core_contract.md)

## Examples

``` r
atlas_types()
#> [1] "cortical"     "subcortical"  "tract"        "cerebellar"   "white_matter"

atlas_type(dk()) %in% atlas_types()
#> [1] TRUE
```
