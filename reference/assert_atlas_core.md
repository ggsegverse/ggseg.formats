# Check a `core` table against the atlas schema

Applies the schema rules
[`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
enforces on `core`, without building an atlas: `core` must be a
data.frame carrying `region` and `label`, its `label` must be unique,
and its `display` and `hemi` columns must follow
[core_contract](https://ggsegverse.github.io/ggseg.formats/reference/core_contract.md).
Aborts on the first violation.

## Usage

``` r
assert_atlas_core(core, atlas = NA_character_)
```

## Arguments

- core:

  The `core` data.frame to check.

- atlas:

  Atlas name, used only to name the atlas in the error message.

## Value

`invisible(NULL)`; called for the abort.

## Details

It exists so an atlas author can check a table they are still assembling
– and so a test that mocks the constructor out can hold the pipeline to
the same contract the real constructor would, instead of restating the
rules and drifting from them.

## See also

[`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md),
[`atlas_types()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_types.md),
[core_contract](https://ggsegverse.github.io/ggseg.formats/reference/core_contract.md)

## Examples

``` r
assert_atlas_core(atlas_core(dk()), "dk")

bad <- data.frame(region = c("a", "a"), label = c("x", "x"))
try(assert_atlas_core(bad, "mine"))
#> ℹ `core` has no display column.
#> ℹ display holds the long-form display name and is part of the `core` schema;
#>   add it when rebuilding "mine".
#> ℹ See `atlas_display()`.
#> This message is displayed once per session.
#> Error in validate_core_label_unique(core, atlas) : 
#>   `core$label` must be unique in "mine".
#> ✖ Duplicated: "x".
#> ℹ label is the key the palette and geometry join on, so a duplicate draws the
#>   same region more than once.
#> ℹ Keep one row per label and move any alias name into display.
```
