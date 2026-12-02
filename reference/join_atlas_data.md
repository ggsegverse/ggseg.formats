# Join a caller's data onto an atlas

One join for the whole ecosystem, so `ggseg`, `ggseg3d` and anything
else plotting an atlas treat a caller's data the same way.

Keys come from
[`resolve_join_keys()`](https://ggsegverse.github.io/ggseg.formats/reference/resolve_join_keys.md).
Rows of `data` that match no atlas row are reported rather than dropped
in silence, and a column the atlas already defines is kept under a
prefixed name instead of being overwritten or suffixed.

## Usage

``` r
join_atlas_data(
  data,
  atlas_data,
  keys = resolve_join_keys(data, atlas_data, arg = arg, call = call),
  arg = "data",
  call = rlang::caller_env()
)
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

- keys:

  Columns to join by. Resolved with
  [`resolve_join_keys()`](https://ggsegverse.github.io/ggseg.formats/reference/resolve_join_keys.md)
  when left alone; pass it explicitly when the caller has already
  settled them.

- arg:

  Name of the argument to blame in an error.

- call:

  Environment to blame in an error.

## Value

`atlas_data` with `data`'s columns joined on, and any shadowed atlas
column renamed to `atlas_<name>`.

## Details

Atlases may carry richer classifications than the contract requires –
[`dk()`](https://ggsegverse.github.io/ggseg.formats/reference/dk.md) has
`lobe`,
[`aseg()`](https://ggsegverse.github.io/ggseg.formats/reference/aseg.md)
has `structure`, and an author can add their own with
[`atlas_core_add()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core_add.md).
Those names (`network`, `group`, `name`) are also the names a caller's
own data tends to use, so a clash is ordinary rather than exotic.

When one happens the caller's column keeps the plain name, because the
caller's data is the subject of the plot, and the atlas's moves to
`atlas_<name>` so nothing is lost. A warning says so, with what to
rename to keep the atlas's column under its own name.

The unmatched check is an anti-join over every key in use. Testing one
key passes a row whose `region` exists but whose `hemi` is wrong.

## See also

[`resolve_join_keys()`](https://ggsegverse.github.io/ggseg.formats/reference/resolve_join_keys.md),
[`brain_join_keys()`](https://ggsegverse.github.io/ggseg.formats/reference/brain_join_keys.md)

## Examples

``` r
atlas <- atlas_core(dk())
values <- data.frame(
  region = c("insula", "precuneus"),
  p = c(0.1, 0.9)
)
joined <- join_atlas_data(values, atlas)
head(joined[c("label", "region", "p")])
#> # A tibble: 6 × 3
#>   label                      region                      p
#>   <chr>                      <chr>                   <dbl>
#> 1 lh_bankssts                bankssts                   NA
#> 2 lh_caudalanteriorcingulate caudalanteriorcingulate    NA
#> 3 lh_caudalmiddlefrontal     caudalmiddlefrontal        NA
#> 4 lh_corpuscallosum          corpuscallosum             NA
#> 5 lh_cuneus                  cuneus                     NA
#> 6 lh_entorhinal              entorhinal                 NA
```
