#' Attach an `sfc` column and class a data frame as `sf`, without sf
#'
#' `merge()`, `cbind()` and `[` dispatch to sf's own methods only when the sf
#' namespace is loaded. Without it each strips a different part of the sf
#' representation: `merge()` loses the class, the `sf_column` attribute and the
#' column's own `sfc` class; `cbind()` loses the class and the attribute;
#' subsetting loses the column's class. Attribute-space work therefore happens
#' with the geometry detached and this is the one place that puts it back.
#'
#' `agr` is a named factor over the non-geometry columns with sf's three levels
#' and no values set, which is what `st_as_sf()` produces for a frame carrying
#' no attribute-geometry relationships.
#' @param x a data.frame, without its geometry column.
#' @param geometry an `sfc`, in `x`'s row order.
#' @param sf_column name to give the geometry column.
#' @param after insert the column after this many other columns, so the result
#'   keeps the column order callers already see. `NULL` appends.
#' @return `x` with `geometry` attached, classed as `sf`.
#' @seealso [reorder_sfc()] to permute the geometry alongside a reordered
#'   attribute table.
#' @family sf-optional helpers
#' @export
#' @examples
#' atlas <- dk()
#' sf_data <- atlas_sf(atlas)
#' geometry <- sf_data$geometry
#'
#' # Attribute-space work with the geometry detached, then reattached.
#' attrs <- sf_data
#' attrs$geometry <- NULL
#' class(attrs) <- "data.frame"
#' attrs$keep <- attrs$label %in% atlas_labels(atlas)[1:5]
#'
#' rebuilt <- attach_sfc(attrs, geometry)
#' class(rebuilt)
#' inherits(rebuilt$geometry, "sfc")
attach_sfc <- function(x, geometry, sf_column = "geometry", after = NULL) {
  x[[sf_column]] <- geometry
  if (!is.null(after)) {
    # Index rather than head()/tail(): tail(others, -0) drops every column
    # instead of keeping them, so after = 0 would lose the frame.
    others <- setdiff(names(x), sf_column)
    before <- others[seq_len(after)]
    x <- x[c(before, sf_column, setdiff(others, before))]
  }
  attrs <- setdiff(names(x), sf_column)
  attr(x, "agr") <- stats::setNames(
    factor(
      rep(NA_character_, length(attrs)),
      levels = c("constant", "aggregate", "identity")
    ),
    attrs
  )
  attr(x, "sf_column") <- sf_column
  class(x) <- c("sf", setdiff(class(x), "sf"))
  x
}


#' Reorder an `sfc` without sf
#'
#' Subsetting drops the `sfc` class without sf loaded. A permutation does not
#' change the geometry set, so `bbox`, `crs`, `precision` and `n_empty` stay
#' valid and the attributes are reattached unchanged.
#'
#' `i` must be a permutation or a repetition of row positions, not a subset: a
#' selection that drops geometries leaves `bbox` and `n_empty` describing rows
#' that are no longer present.
#' @param geometry an `sfc`.
#' @param i row positions, in the order wanted.
#' @return `geometry` in the order given by `i`, still an `sfc`.
#' @seealso [attach_sfc()] to put the result back on a data frame.
#' @family sf-optional helpers
#' @export
#' @examples
#' geometry <- atlas_sf(dk())$geometry
#' reversed <- reorder_sfc(geometry, rev(seq_along(geometry)))
#' inherits(reversed, "sfc")
reorder_sfc <- function(geometry, i) {
  keep <- attributes(geometry)
  out <- unclass(geometry)[i]
  attributes(out) <- keep
  out
}


#' Require the sf package, for a function that hands back an sf object
#'
#' `sf` is in Suggests, so any function returning an `sf` object has to say so
#' rather than fail later. The rule this enforces is that a function handing
#' the user an sf object requires sf to be installed: an `sf`-classed object
#' built without it looks right and then loses its geometry the first time it
#' is subset, because sf's own `[`, `cbind()` and `merge()` methods are the
#' only ones that preserve the representation.
#'
#' Exported because the plotting packages need the same rule for the same
#' reason -- `brain_join()` and `reposition_brain()` in ggseg both return sf
#' objects -- and a second copy of it would drift.
#'
#' Call it after the argument checks, so a malformed atlas reports what is
#' wrong with it rather than reporting a missing optional dependency.
#'
#' @param what Character naming the calling function or operation, used in the
#'   error message.
#' @param alternative A sentence naming the sf-free route, shown as the second
#'   bullet. It is processed for inline markup, so a function reference such as
#'   `{.fn geom_brain}` renders. Package authors pass their own package's
#'   route; the default names this package's. `NULL` takes the default.
#' @return Invisible `TRUE` if sf is installed; aborts otherwise.
#' @family sf-optional helpers
#' @export
#' @examples
#' # Succeeds when sf is installed, aborts with the pointer when it is not.
#' if (rlang::is_installed("sf")) {
#'   require_sf("my_function()")
#' }
require_sf <- function(what, alternative = NULL) {
  if (has_sf()) {
    return(invisible(TRUE))
  }
  cli::cli_abort(c(
    "{what} requires the {.pkg sf} package, which is not installed.",
    "i" = "Install with {.run install.packages(\"sf\")}.",
    "i" = alternative %||%
      "Or use the polygon format instead; see {.fn as_polygon_atlas}."
  ))
}


#' Test whether sf is available without raising
#'
#' @return Logical.
#' @keywords internal
#' @noRd
has_sf <- function() {
  rlang::is_installed("sf")
}
