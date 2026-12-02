# The columns to join a caller's data onto an atlas by

Resolves the join keys once, so every plotting package agrees on them.
`label` is the canonical key: it is unique within an atlas, and it is
what palettes are keyed on. When the caller's data carries it, it is
used **alone**.

Without `label`, `region` and `hemi` are used. `region` is deliberately
one-to-many — in
[`dk()`](https://ggsegverse.github.io/ggseg.formats/reference/dk.md) all
35 regions name a left and a right row — so one value per region reaches
both hemispheres, and adding `hemi` narrows it to one.

## Usage

``` r
resolve_join_keys(data, atlas_data, arg = "data", call = rlang::caller_env())
```

## Arguments

- data:

  The caller's data.

- atlas_data:

  Atlas rows to join onto, as
  [`atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core.md),
  [`atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_vertices.md)
  or
  [`atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_meshes.md)
  return them.

- arg:

  Name of the argument to blame in an error.

- call:

  Environment to blame in an error.

## Value

Character vector of column names to join by.

## Details

Taking `label` alone rather than alongside `region` matters when the two
disagree. Joining by both makes a row with the right `label` and a stale
`region` match nothing, and
[`dplyr::left_join()`](https://dplyr.tidyverse.org/reference/mutate-joins.html)
then drops it. Since `label` identifies the row by itself, the other
keys can only remove matches, never refine them.

## See also

[`join_atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/join_atlas_data.md),
[`brain_join_keys()`](https://ggsegverse.github.io/ggseg.formats/reference/brain_join_keys.md)

## Examples

``` r
atlas <- atlas_core(dk())

# label wins on its own
resolve_join_keys(data.frame(label = "lh_insula", p = 1), atlas)
#> [1] "label"

# without it, region and hemi
resolve_join_keys(data.frame(region = "insula", hemi = "left", p = 1), atlas)
#> [1] "region" "hemi"  
```
