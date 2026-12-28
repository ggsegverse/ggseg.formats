# Get HippUnfold hippocampal surface mesh

Retrieves the shared hippocampal midthickness mesh a hippocampal atlas's
vertex indices point into: the HippUnfold `0p5mm` template surface run
on the MNI152NLin2009cAsym template, one mesh per hemisphere. Vertex
order is the one HippUnfold uses for every surface of that density,
including the unfolded one, so an index means the same place on the
folded and the flat hippocampus.

## Usage

``` r
get_hippocampal_mesh(hemisphere = c("lh", "rh"))
```

## Arguments

- hemisphere:

  `"lh"` or `"rh"`

## Value

A list with `vertices` (data.frame with x, y, z) and `faces` (data.frame
with i, j, k, 0-based indices).

## Examples

``` r
mesh <- get_hippocampal_mesh("lh")
nrow(mesh$vertices)
#> [1] 7262
```
