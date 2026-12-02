# Put an atlas's contextual geometry first, so it draws behind the parcels

2D geometry is drawn in row order, so contextual geometry has to come
*first* in the table to end up *behind* the parcels it sits under. A
stored geometry table's row order is not guaranteed, so a plotting
package applies this at render time rather than trusting what it was
given.

## Usage

``` r
draw_context_first(geom, core)
```

## Arguments

- geom:

  An sf data.frame, a `brain_polygons` data.frame, or `NULL`.

- core:

  The atlas's `core` data.frame, which says which labels are parcels.
  `NULL` states no parcels and leaves `geom` untouched, which only a
  legacy list-based atlas does.

## Value

`geom` reordered, with its class and columns unchanged. `NULL` if `geom`
is `NULL`.

## Details

Which rows are contextual follows the `core` contract: a label carrying
geometry with no `core` row is backdrop. See
[`atlas_context()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_context.md)
for the labels themselves.

Works on either an sf data.frame (one row per label and view) or a
`brain_polygons` data.frame (one row per label). Both carry a `label`
column, which is all the reordering needs, so it never loads sf.

## Examples

``` r
polygons <- atlas_polygons(aseg())
head(draw_context_first(polygons, atlas_core(aseg()))$label, 3)
#> [1] "cortex"        "Brain-Stem"    "Left-Amygdala"
```
