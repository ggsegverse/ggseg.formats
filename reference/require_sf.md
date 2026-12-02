# Require the sf package, for a function that hands back an sf object

`sf` is in Suggests, so any function returning an `sf` object has to say
so rather than fail later. The rule this enforces is that a function
handing the user an sf object requires sf to be installed: an
`sf`-classed object built without it looks right and then loses its
geometry the first time it is subset, because sf's own `[`,
[`cbind()`](https://rdrr.io/r/base/cbind.html) and
[`merge()`](https://rdrr.io/r/base/merge.html) methods are the only ones
that preserve the representation.

## Usage

``` r
require_sf(what, alternative = NULL)
```

## Arguments

- what:

  Character naming the calling function or operation, used in the error
  message.

- alternative:

  A sentence naming the sf-free route, shown as the second bullet. It is
  processed for inline markup, so a function reference such as
  `{.fn geom_brain}` renders. Package authors pass their own package's
  route; the default names this package's. `NULL` takes the default.

## Value

Invisible `TRUE` if sf is installed; aborts otherwise.

## Details

Exported because the plotting packages need the same rule for the same
reason – `brain_join()` and `reposition_brain()` in ggseg both return sf
objects – and a second copy of it would drift.

Call it after the argument checks, so a malformed atlas reports what is
wrong with it rather than reporting a missing optional dependency.

## See also

Other sf-optional helpers:
[`attach_sfc()`](https://ggsegverse.github.io/ggseg.formats/reference/attach_sfc.md),
[`reorder_sfc()`](https://ggsegverse.github.io/ggseg.formats/reference/reorder_sfc.md)

## Examples

``` r
# Succeeds when sf is installed, aborts with the pointer when it is not.
if (rlang::is_installed("sf")) {
  require_sf("my_function()")
}
```
