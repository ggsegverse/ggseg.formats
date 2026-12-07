# Report data rows that match no atlas row

An anti-join over every key, so a row counts as matched only if the
whole combination exists. A left join drops the rest, and dropping a
value the caller asked to plot is worth saying out loud.

[`join_atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/join_atlas_data.md)
calls this itself. Use it directly when a package joins atlas geometry
its own way – a ggplot2 layer resolving keys once at setup and joining
once per panel, say – so every package in the ecosystem reports an
unmatched row in the same words and under the same condition class,
`"ggseg_unmatched_data"`.

## Usage

``` r
warn_unmatched_atlas_data(data, atlas_data, keys, arg = "data")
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

## Value

`invisible(NULL)`, called for the warning.

## See also

[`join_atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/join_atlas_data.md),
[`resolve_join_keys()`](https://ggsegverse.github.io/ggseg.formats/reference/resolve_join_keys.md)

## Examples

``` r
atlas <- atlas_core(dk())
values <- data.frame(region = c("insula", "nowhere"), p = c(1, 2))
try(warn_unmatched_atlas_data(values, atlas, keys = "region"))
#> Warning: 1 row of `data` matched no atlas row, and is not drawn.
#> ℹ Unmatched region:
#>   region nowhere
```
