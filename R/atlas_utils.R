#' Extract the region column of an atlas
#'
#' @param atlas brain atlas
#' @return The `region` column of `core`, unchanged: one element per `core`
#'   row, in `core` row order, with repeats and `NA`s retained. It is therefore
#'   row-aligned with [atlas_labels()] and [atlas_display()]. Use `unique()` for
#'   the distinct set. A zero-length character vector when the atlas carries no
#'   `region` column.
#' @examples
#' atlas_regions(dk())
#' atlas_regions(aseg())
#'
#' @export
#' @family atlas accessors
atlas_regions <- function(atlas) {
  UseMethod("atlas_regions")
}

#' @export
atlas_regions.ggseg_atlas <- function(atlas) {
  get_col(atlas_slot(atlas, "core"), "region")
}

#' @export
atlas_regions.brain_atlas <- function(atlas) {
  get_col(atlas_slot(atlas, "core"), "region")
}

#' @export
atlas_regions.data.frame <- function(atlas) {
  get_col(atlas, "region")
}

#' Extract the label column of an atlas
#'
#' @param atlas brain atlas
#' @return The `label` column of `core`, unchanged: one element per `core` row,
#'   in `core` row order, with repeats and `NA`s retained. It is therefore
#'   row-aligned with [atlas_regions()] and [atlas_display()]. Use `unique()`
#'   for the distinct set. A zero-length character vector when the atlas
#'   carries no `label` column.
#' @examples
#' atlas_labels(dk())
#' atlas_labels(aseg())
#'
#' @export
#' @family atlas accessors
atlas_labels <- function(atlas) {
  UseMethod("atlas_labels")
}

#' @export
atlas_labels.ggseg_atlas <- function(atlas) {
  get_col(atlas_slot(atlas, "core"), "label")
}

#' @export
atlas_labels.brain_atlas <- function(atlas) {
  get_col(atlas_slot(atlas, "core"), "label")
}

#' @export
atlas_labels.data.frame <- function(atlas) {
  get_col(atlas, "label")
}


#' Extract the hemisphere column of an atlas
#'
#' `hemi` records which side of the brain a row sits on, as one of `"left"`,
#' `"right"` or `"midline"`, or `NA` where a side does not apply. It is a
#' closed vocabulary, enforced at construction, because it is what consumers
#' filter and facet on.
#'
#' @param atlas brain atlas
#' @return The `hemi` column of `core`, unchanged: one element per `core` row,
#'   in `core` row order, with repeats and `NA`s retained. A zero-length
#'   character vector when the atlas carries no `hemi` column.
#' @examples
#' unique(atlas_hemi(dk()))
#' unique(atlas_hemi(suit()))
#'
#' @export
#' @seealso [atlas_regions()], [atlas_labels()], [atlas_display()]
#' @family atlas accessors
atlas_hemi <- function(atlas) {
  UseMethod("atlas_hemi")
}

#' @export
atlas_hemi.ggseg_atlas <- function(atlas) {
  get_col(atlas_slot(atlas, "core"), "hemi")
}

#' @export
atlas_hemi.brain_atlas <- function(atlas) {
  get_col(atlas_slot(atlas, "core"), "hemi")
}

#' @export
atlas_hemi.data.frame <- function(atlas) {
  get_col(atlas, "hemi")
}


#' Extract the display-name column of an atlas
#'
#' The `display` column of `core` holds the long-form, human-readable name of
#' each region, as against the short key in `region` and the atlas identifier
#' in `label`. For the atlases bundled here it is also the `region` value
#' shipped before the 0.1.0 re-keying, which is what makes that re-keying
#' recoverable; see [legacy_region_map()].
#'
#' @param atlas brain atlas
#' @return The `display` column of `core`, unchanged: one element per `core`
#'   row, in `core` row order, with repeats and `NA`s retained. It is therefore
#'   row-aligned with [atlas_regions()] and [atlas_labels()]. Use `unique()` for
#'   the distinct set. A zero-length character vector when the atlas carries no
#'   `display` column.
#' @examples
#' atlas_display(dk())
#' atlas_display(aseg())
#'
#' @export
#' @seealso [atlas_regions()], [atlas_labels()], [legacy_region_map()]
#' @family atlas accessors
atlas_display <- function(atlas) {
  UseMethod("atlas_display")
}

#' @export
atlas_display.ggseg_atlas <- function(atlas) {
  get_col(atlas_slot(atlas, "core"), "display")
}

#' @export
atlas_display.brain_atlas <- function(atlas) {
  get_col(atlas_slot(atlas, "core"), "display")
}

#' @export
atlas_display.data.frame <- function(atlas) {
  get_col(atlas, "display")
}


#' @param x A brain atlas.
#' @rdname atlas_regions
#' @export
brain_regions <- function(x) {
  lifecycle::deprecate_warn(
    "0.1.0",
    "brain_regions()",
    "atlas_regions()"
  )
  atlas_regions(x)
}

#' @param x A brain atlas.
#' @rdname atlas_labels
#' @export
brain_labels <- function(x) {
  lifecycle::deprecate_warn(
    "0.1.0",
    "brain_labels()",
    "atlas_labels()"
  )
  atlas_labels(x)
}


#' Detect atlas type
#' @param atlas brain atlas object
#' @return Character string: one of the values [atlas_types()] returns.
#' @seealso [set_atlas_type()] to set the type.
#' @examples
#' atlas_type(dk())
#' atlas_type(aseg())
#' atlas_type(tracula())
#'
#' @export
#' @family atlas accessors
atlas_type <- function(atlas) {
  UseMethod("atlas_type")
}

#' @export
atlas_type.ggseg_atlas <- function(atlas) {
  guess_type(atlas)
}

#' @export
atlas_type.brain_atlas <- function(atlas) {
  guess_type(atlas)
}


# Atlas manipulation functions ----

#' Manipulate brain atlas regions, views and drawings
#'
#' Four groups of pipe-friendly verbs, each acting on a different thing. Which
#' group a verb belongs to is the first thing to know about it, because two of
#' the groups read alike and do not behave alike.
#'
#' - [region_manipulation]: which regions the atlas has.
#' - [view_manipulation]: which views exist, and where they sit.
#' - [drawing_manipulation]: which regions are drawn inside a view. These add
#'   no views and remove nothing from `core`: the region stays, its depiction
#'   in some view goes --- though a view left drawing nothing goes with it.
#' - [atlas_core_add()]: metadata columns on `core`.
#'
#' All of them return a new `ggseg_atlas`.
#'
#' @seealso [region_manipulation], [view_manipulation],
#'   [drawing_manipulation], [atlas_core_add()]
#' @name atlas_manipulation
#' @family atlas manipulations
NULL


#' Change which regions an atlas has
#'
#' Verbs that modify the regions `core` declares, and the geometry that does
#' or does not belong to them:
#'
#' - `atlas_region_remove()`: completely remove regions
#' - `atlas_region_keep()`: keep only matching regions
#'
#' The two are not mirror images. `atlas_region_remove()` always takes the
#' matched regions' geometry with them, whatever the atlas type: removing a
#' cortical parcel does leave a hole, and that is what was asked for.
#' `atlas_region_keep()` instead demotes the unkept regions of a cortical
#' atlas or a flatmap to context, because there the regions are the surface
#' and deleting all but a few would delete the brain. See its own entry below.
#' - `atlas_region_rename()`: rename regions in core
#' - `atlas_region_contextual()`: keep geometry but remove from core/palette
#' - `atlas_context_remove()`: drop all contextual geometry
#' - `atlas_region_op()`: combine two regions' geometry with a boolean op
#'   (difference / intersection / union / symdifference)
#'
#' To drop a region's drawing in some views while keeping the region itself,
#' see [drawing_manipulation].
#'
#' @template atlas
#' @template pattern
#' @template match_on
#' @template ignore_case
#' @param replacement For `atlas_region_rename()`: replacement string or
#'   function.
#'
#' @return Modified `ggseg_atlas` object
#'
#' @examples
#' # Regions are named by the atlas, so take them from it rather than
#' # spelling them out here, where they would go stale unnoticed.
#' first_region <- atlas_regions(dk())[1]
#' dk() |> atlas_region_remove(first_region, match_on = "region")
#'
#' @seealso [atlas_manipulation] for the other groups
#' @name region_manipulation
#' @export
#' @family atlas manipulations
atlas_region_remove <- function(
  atlas,
  pattern,
  match_on = c("label", "region"),
  ignore.case = TRUE # nolint: object_name_linter.
) {
  match_on <- match.arg(match_on)
  check_region_pattern(pattern)

  if (is_atlas_sf(atlas)) {
    return(verb_via_polygons(
      atlas,
      atlas_region_remove,
      pattern = pattern,
      match_on = match_on,
      ignore.case = ignore.case
    ))
  }

  match_col <- atlas_slot(atlas, "core")[[match_on]]
  keep_mask <- !grepl(pattern, match_col, ignore.case = ignore.case)
  keep_mask[is.na(match_col)] <- TRUE

  geom <- geom_from_data(atlas_slot(atlas, "data"))
  if (!region_pattern_selects(atlas, pattern, match_on, ignore.case)) {
    warn_no_region_match(pattern, "Nothing was removed.", atlas)
    return(atlas)
  }

  labels_to_remove <- atlas_slot(atlas, "core")$label[!keep_mask]

  new_core <- atlas_slot(atlas, "core")[keep_mask, , drop = FALSE]
  new_palette <- atlas_slot(atlas, "palette")[
    !names(atlas_slot(atlas, "palette")) %in% labels_to_remove
  ]

  # Drop geometry by the labels the pattern resolved to, not by the pattern
  # itself: under `match_on = "region"` the pattern was never meant to be read
  # against a label, and grepping it there deleted geometry whose region had
  # not matched at all -- leaving core intact and the atlas silently undrawn.
  new_geom <- if (identical(match_on, "region")) {
    geom_drop_labels(geom, labels_to_remove)
  } else {
    geom_drop_pattern(geom, pattern, ignore.case)
  }
  new_data <- rebuild_data_with_geom(
    atlas_slot(atlas, "data"),
    new_geom,
    keep_row = function(label) !label %in% labels_to_remove
  )

  ggseg_atlas(
    atlas = atlas_slot(atlas, "atlas"),
    type = atlas_slot(atlas, "type"),
    palette = new_palette,
    core = new_core,
    data = new_data,
    provenance = atlas_slot(atlas, "provenance"),
    space = attr(atlas, "space", exact = TRUE)
  )
}


#' @describeIn region_manipulation Keep geometry for visual context but remove
#'   from core, palette, and 3D data. Context geometries render grey and don't
#'   appear in legends. Contextual rows are moved behind the remaining core
#'   regions so focus regions draw on top where they overlap in projection.
#'   Operates on whichever 2D representation the atlas carries (`sf` and/or
#'   `polygons`), keeping both in sync, and needs no `sf` for a polygon atlas.
#' @export
#' @family atlas manipulations
atlas_region_contextual <- function(
  atlas,
  pattern,
  match_on = c("label", "region"),
  ignore.case = TRUE # nolint: object_name_linter.
) {
  match_on <- match.arg(match_on)
  check_region_pattern(pattern)

  if (is_atlas_sf(atlas)) {
    return(verb_via_polygons(
      atlas,
      atlas_region_contextual,
      pattern = pattern,
      match_on = match_on,
      ignore.case = ignore.case
    ))
  }

  match_col <- atlas_slot(atlas, "core")[[match_on]]
  keep_mask <- !grepl(pattern, match_col, ignore.case = ignore.case)
  keep_mask[is.na(match_col)] <- TRUE

  # Core-only on purpose: this demotes a core region.
  if (all(keep_mask)) {
    warn_no_region_match(pattern, "No region was made contextual.", atlas)
    return(atlas)
  }

  labels_to_remove <- atlas_slot(atlas, "core")$label[!keep_mask]

  new_core <- atlas_slot(atlas, "core")[keep_mask, , drop = FALSE]
  new_palette <- atlas_slot(atlas, "palette")[
    !names(atlas_slot(atlas, "palette")) %in% labels_to_remove
  ]

  # Context draws behind core: 2D geometry renders in row order.
  new_geom <- draw_context_first(
    geom_from_data(atlas_slot(atlas, "data")),
    new_core
  )
  new_data <- rebuild_data_with_geom(
    atlas_slot(atlas, "data"),
    new_geom,
    keep_row = function(label) !label %in% labels_to_remove
  )

  validate_data_labels(new_data, new_core, report_2d_coverage = FALSE)

  new_ggseg_atlas(
    atlas_slot(atlas, "atlas"),
    atlas_slot(atlas, "type"),
    new_palette,
    new_core,
    new_data,
    atlas_slot(atlas, "provenance"),
    space = attr(atlas, "space", exact = TRUE)
  )
}


#' @describeIn region_manipulation Combine two sets of region geometry with a
#'   vector boolean operation (per view), writing the result to a new region
#'   `into`. `x` and `y` are patterns matched against `match_on`; within each
#'   view their matching geometries are unioned, then combined via `action`:
#'   `"difference"` (x minus y, e.g. punching white matter out of a cortex
#'   silhouette), `"intersection"`, `"union"`, or `"symdifference"`. Inputs are
#'   left in place; any existing `into` geometry is replaced. With a `colour`,
#'   `into` becomes a legended core region; otherwise it stays contextual
#'   (grey) and is drawn behind the core regions. Boolean ops need a geometry
#'   engine, so this is the one manipulation helper that always requires `sf`
#'   installed; a polygon-only atlas is rehydrated for the operation and the
#'   result is returned in polygon form.
#' @param x,y For `atlas_region_op()`: patterns selecting the two operands,
#'   or a selector such as [context()] or [regions()].
#' @param action For `atlas_region_op()`: the boolean operation to apply.
#' @param into For `atlas_region_op()`: label for the result region.
#' @param colour For `atlas_region_op()`: optional fill for `into`. When
#'   supplied, `into` is registered in core and palette; when `NULL`, the
#'   result is contextual geometry only.
#' @export
#' @family atlas manipulations
atlas_region_op <- function(
  atlas,
  x,
  y,
  action = c("difference", "intersection", "union", "symdifference"),
  into = NULL,
  match_on = c("label", "region"),
  colour = NULL
) {
  action <- match.arg(action)
  match_on <- match.arg(match_on)
  if (is.null(into) || !is.character(into) || length(into) != 1) {
    cli::cli_abort("{.arg into} must be a single label for the result region.")
  }

  resolved <- region_op_sf_data(atlas_slot(atlas, "data"))
  sf_data <- resolved$sf_data
  was_polygon_only <- resolved$was_polygon_only

  x_labels <- region_op_labels(
    resolve_label_pattern(x, atlas),
    atlas_slot(atlas, "core"),
    sf_data,
    match_on
  )
  y_labels <- region_op_labels(
    resolve_label_pattern(y, atlas),
    atlas_slot(atlas, "core"),
    sf_data,
    match_on
  )

  # Boolean geometry ops need GEOS via sf; no pure-polygon equivalent.
  require_sf("atlas_region_op()")

  result <- region_op_result(sf_data, x_labels, y_labels, action, into)
  if (is.null(result) || nrow(result) == 0) {
    cli::cli_abort("{.arg action} produced no geometry for {.val {into}}.")
  }

  new_sf <- rbind(sf_data[sf_data$label != into, , drop = FALSE], result)

  meta <- add_op_region_meta(
    atlas_slot(atlas, "core"),
    atlas_slot(atlas, "palette"),
    into,
    colour
  )
  new_core <- atlas_slot(meta, "core")
  new_palette <- atlas_slot(meta, "palette")

  # Context regions (not in core) draw behind core regions; keep that order.
  new_sf <- draw_context_first(new_sf, new_core)

  # Back to polygons so a polygon-only atlas keeps its representation.
  new_geom <- if (was_polygon_only) sf_to_polygons(new_sf) else new_sf
  new_data <- rebuild_data_with_geom(atlas_slot(atlas, "data"), new_geom)
  validate_data_labels(new_data, new_core, report_2d_coverage = FALSE)
  new_ggseg_atlas(
    atlas_slot(atlas, "atlas"),
    atlas_slot(atlas, "type"),
    new_palette,
    new_core,
    new_data,
    atlas_slot(atlas, "provenance"),
    space = attr(atlas, "space", exact = TRUE)
  )
}


#' @describeIn region_manipulation Drop all contextual sf geometry — every
#'   sf row whose `label` is not present in `core`. Covers labels marked
#'   via [atlas_region_contextual()] plus pipeline-generated outlines
#'   (`cortex_`, `Background`, `unknown`). Remaining views are re-packed
#'   via [atlas_view_gather()] so the plot focuses tightly on the
#'   labelled regions.
#' @export
#' @family atlas manipulations
atlas_context_remove <- function(atlas) {
  if (is.null(data_sf(atlas_slot(atlas, "data")))) {
    if (is.null(data_poly(atlas_slot(atlas, "data")))) {
      return(atlas)
    }
    new_poly <- polygons_keep_labels(
      data_poly(atlas_slot(atlas, "data")),
      atlas_slot(atlas, "core")$label
    )
    return(atlas_view_gather(set_atlas_polygons(atlas, new_poly)))
  }

  require_sf("atlas_context_remove()")
  keep_mask <- data_sf(atlas_slot(atlas, "data"))$label %in%
    atlas_slot(atlas, "core")$label
  new_sf <- data_sf(atlas_slot(atlas, "data"))[keep_mask, , drop = FALSE]

  new_data <- rebuild_atlas_data(atlas, new_sf)
  atlas_view_gather(rebuild_atlas(atlas, new_data))
}


#' @describeIn region_manipulation Rename regions matching a pattern. Only
#'   ever writes to the `region` column, never to `label`. `match_on` chooses
#'   the rows: those whose `label` (the default) or `region` matches
#'   `pattern`. The edit is always made to the region text those rows already
#'   have. A string `replacement` is substituted for `pattern` wherever the
#'   region contains it, so `atlas_region_rename(atlas, "Left-", "")` strips
#'   the prefix from regions that still carry it. A function `replacement`
#'   receives the regions of the matching rows and returns the new ones, which
#'   is how to set a region outright for a label:
#'   `atlas_region_rename(atlas, "^Brain-Stem$", \(region) "brainstem")`. A
#'   pattern that matches no row, and a string that changes nothing because
#'   the pattern is in the labels but not in their regions, are each reported
#'   with a warning.
#' @export
#' @family atlas manipulations
atlas_region_rename <- function(
  atlas,
  pattern,
  replacement,
  match_on = c("label", "region"),
  ignore.case = TRUE # nolint: object_name_linter.
) {
  match_on <- match.arg(match_on)
  check_region_pattern(pattern)

  new_core <- atlas_slot(atlas, "core")
  match_values <- new_core[[match_on]]
  match_mask <- grepl(pattern, match_values, ignore.case = ignore.case)
  match_mask[is.na(match_values)] <- FALSE

  if (!any(match_mask)) {
    warn_no_region_match(pattern, "No region was renamed.", atlas)
    return(atlas)
  }

  regions <- new_core$region[match_mask]

  if (is.function(replacement)) {
    new_core$region[match_mask] <- replacement(regions)
  } else {
    renamed <- gsub(pattern, replacement, regions, ignore.case = ignore.case)
    warn_rename_changed_nothing(regions, renamed, pattern, match_on)
    new_core$region[match_mask] <- renamed
  }

  ggseg_atlas(
    atlas = atlas_slot(atlas, "atlas"),
    type = atlas_slot(atlas, "type"),
    palette = atlas_slot(atlas, "palette"),
    core = new_core,
    data = atlas_slot(atlas, "data"),
    provenance = atlas_slot(atlas, "provenance"),
    space = attr(atlas, "space", exact = TRUE)
  )
}


#' @describeIn region_manipulation Keep only matching regions. Non-matching
#'   regions always leave core, palette and the 3D payload; what becomes of
#'   their 2D geometry depends on the atlas. On a cortical atlas or a flatmap
#'   ([is_flatmap_atlas()]) the parcels are the surface, so an unkept one stays
#'   as context --- grey, out of the legend, drawn behind the kept regions ---
#'   and the brain keeps its outline. Every other type draws discrete
#'   structures
#'   over a backdrop of its own, so an unkept structure's geometry goes with
#'   it and only the kept structures and the backdrop are drawn. Genuine
#'   context rows, whose labels were never in core, survive either way.
#' @export
#' @family atlas manipulations
atlas_region_keep <- function(
  atlas,
  pattern,
  match_on = c("label", "region"),
  ignore.case = TRUE # nolint: object_name_linter.
) {
  match_on <- match.arg(match_on)
  check_region_pattern(pattern)

  match_col <- atlas_slot(atlas, "core")[[match_on]]
  keep_mask <- grepl(pattern, match_col, ignore.case = ignore.case)
  keep_mask[is.na(match_col)] <- FALSE

  if (!any(keep_mask)) {
    # Cannot no-op: keeping nothing leaves an atlas with no regions.
    warn_no_region_match(
      pattern,
      "The atlas has been left with no regions.",
      atlas
    )
  }

  labels_to_keep <- atlas_slot(atlas, "core")$label[keep_mask]

  new_core <- atlas_slot(atlas, "core")[keep_mask, , drop = FALSE]
  new_palette <- atlas_slot(atlas, "palette")[
    names(atlas_slot(atlas, "palette")) %in% labels_to_keep
  ]

  geom <- geom_from_data(atlas_slot(atlas, "data"))
  # Cortical parcels and a flatmap's regions are the surface itself, so an
  # unkept one is demoted to context (grey, unlegended, drawn behind) rather
  # than deleted, which would leave a hole. Every other type draws discrete
  # structures over a backdrop of its own, so its geometry goes with it.
  new_geom <- if (is_cortical_atlas(atlas) || is_flatmap_atlas(atlas)) {
    draw_context_first(geom, new_core)
  } else {
    geom_drop_labels(
      geom,
      setdiff(atlas_slot(atlas, "core")$label, labels_to_keep)
    )
  }

  new_data <- rebuild_data_with_geom(
    atlas_slot(atlas, "data"),
    new_geom,
    keep_row = function(label) label %in% labels_to_keep
  )

  ggseg_atlas(
    atlas = atlas_slot(atlas, "atlas"),
    type = atlas_slot(atlas, "type"),
    palette = new_palette,
    core = new_core,
    data = new_data,
    provenance = atlas_slot(atlas, "provenance"),
    space = attr(atlas, "space", exact = TRUE)
  )
}


#' Join additional metadata columns to an atlas's core
#'
#' Adds columns to `core`, never rows: `data` must hold unique values of `by`.
#' Use it to carry a classification --- a lobe, a network, a study's own
#' grouping --- alongside the atlas's own metadata.
#'
#' @template atlas
#' @param data A data.frame with metadata to join.
#' @param by Column(s) to join by. Default `"region"`.
#'
#' @return Modified `ggseg_atlas` object
#'
#' @examples
#' lobes <- data.frame(region = atlas_regions(dk())[1:2], network = c("a", "b"))
#' atlas_core_add(dk(), lobes)
#'
#' @seealso [atlas_manipulation] for the other groups
#' @export
#' @family atlas manipulations
atlas_core_add <- function(atlas, data, by = "region") {
  if (anyDuplicated(do.call(paste, c(data[by], sep = "\r")))) {
    cli::cli_abort(c(
      "{.arg data} must have unique {.field {by}} values.",
      "i" = "Adding to atlas core may only add columns, never rows."
    ))
  }
  check_core_column_names(setdiff(names(data), by))

  new_core <- df_left_join(atlas_slot(atlas, "core"), data, by = by)

  ggseg_atlas(
    atlas = atlas_slot(atlas, "atlas"),
    type = atlas_slot(atlas, "type"),
    palette = atlas_slot(atlas, "palette"),
    core = new_core,
    data = atlas_slot(atlas, "data"),
    provenance = atlas_slot(atlas, "provenance"),
    space = attr(atlas, "space", exact = TRUE)
  )
}


# Atlas view manipulation ----

#' Get available views in atlas
#'
#' @param atlas A `ggseg_atlas` object
#' @return Character vector of view names, or NULL if no sf data
#' @examples
#' atlas_views(aseg())
#' atlas_views(tracula())
#'
#' @export
#' @family atlas accessors
atlas_views <- function(atlas) {
  if (!is_atlas_class(atlas)) {
    abort_not_ggseg_atlas(atlas)
  }
  views_from_data(atlas_slot(atlas, "data"))
}


#' @rdname atlas_views
#' @export
#' @family atlas accessors
brain_views <- function(atlas) {
  lifecycle::deprecate_warn(
    "0.1.0",
    "brain_views()",
    "atlas_views()"
  )
  atlas_views(atlas)
}


#' Change which views an atlas has, and where they sit
#'
#' Verbs that act on views as objects:
#'
#' - `atlas_view_remove()`: remove entire views
#' - `atlas_view_keep()`: keep only matching views
#' - `atlas_view_reorder()`: change view order
#' - `atlas_view_gather()`: reposition views to close gaps
#'
#' None of these changes what is drawn inside a view. For that --- dropping a
#' region's depiction in some views while the region itself stays --- see
#' [drawing_manipulation].
#'
#' @template atlas
#' @param views View names to act on. Matched whole and case-insensitively
#'   against the atlas's own views, so a name has to be one
#'   [atlas_views()] reports. Give them as a character vector, or in one
#'   string separated by `"|"`; the two are equivalent. Names that match no
#'   view are warned about and otherwise ignored.
#' @param match How `views` is read. `"exact"`, the default, takes each name
#'   as a whole view name. `"pattern"` takes `views` as a regular expression
#'   instead, matched as a substring --- `"axial"` then reaches `axial_1` and
#'   `axial_2` as well. Prefer `"exact"`: a name that happens to sit inside
#'   another view's name silently takes both views with it under
#'   `"pattern"`, and `"axial_1"` would reach an `axial_10` if an atlas ever
#'   had one. Anchor the term yourself (`"^axial_1$"`) when that matters. A
#'   term that is not a valid regular expression is refused by name rather
#'   than surfacing as a bare regex-compilation error.
#' @param order For `atlas_view_reorder()`: character vector of desired
#'   view order. Unspecified views appended at end.
#' @param gap Proportional gap between views (default 0.15 = 15% of max width).
#'
#' @return Modified `ggseg_atlas` object
#'
#' @examples
#' # Views are named by the atlas, so ask it rather than naming one here.
#' dk() |> atlas_view_keep(atlas_views(dk())[1])
#'
#' @seealso [atlas_manipulation] for the other groups
#' @name view_manipulation
#' @export
#' @family atlas manipulations
atlas_view_remove <- function(atlas, views, match = c("exact", "pattern")) {
  match <- match.arg(match)
  available <- views_from_data(atlas_slot(atlas, "data"))
  warn_unmatched_views(views, available, match = match)
  matched <- match_views(views, available, match)

  if (is.null(data_sf(atlas_slot(atlas, "data")))) {
    if (is.null(data_poly(atlas_slot(atlas, "data")))) {
      cli::cli_warn("Atlas has no 2D geometry, nothing to remove")
      return(atlas)
    }
    new_poly <- polygons_filter_view(
      data_poly(atlas_slot(atlas, "data")),
      matched,
      keep = FALSE
    )
    if (is.null(new_poly)) {
      cli::cli_warn("All views removed, 2D geometry will be NULL")
    }
    return(atlas_view_gather(set_atlas_polygons(atlas, new_poly)))
  }

  require_sf("atlas_view_remove()")
  keep_mask <- !data_sf(atlas_slot(atlas, "data"))$view %in% matched
  new_sf <- data_sf(atlas_slot(atlas, "data"))[keep_mask, , drop = FALSE]

  if (nrow(new_sf) == 0) {
    cli::cli_warn("All views removed, sf data will be NULL")
    new_sf <- NULL
  }

  new_data <- rebuild_atlas_data(atlas, new_sf)
  atlas_view_gather(rebuild_atlas(atlas, new_data))
}


#' @describeIn view_manipulation Keep only views matching pattern.
#'   Remaining views are re-packed via [atlas_view_gather()] so the layout
#'   stays tight, as [atlas_view_remove()] does.
#' @export
#' @family atlas manipulations
atlas_view_keep <- function(atlas, views, match = c("exact", "pattern")) {
  match <- match.arg(match)
  available <- views_from_data(atlas_slot(atlas, "data"))
  warn_unmatched_views(views, available, match = match)
  matched <- match_views(views, available, match)

  if (is.null(data_sf(atlas_slot(atlas, "data")))) {
    if (is.null(data_poly(atlas_slot(atlas, "data")))) {
      cli::cli_warn("Atlas has no 2D geometry, nothing to keep")
      return(atlas)
    }
    new_poly <- polygons_filter_view(
      data_poly(atlas_slot(atlas, "data")),
      matched,
      keep = TRUE
    )
    if (is.null(new_poly)) {
      cli::cli_warn("No views matched, 2D geometry will be NULL")
      return(set_atlas_polygons(atlas, new_poly))
    }
    return(atlas_view_gather(set_atlas_polygons(atlas, new_poly)))
  }

  require_sf("atlas_view_keep()")
  keep_mask <- data_sf(atlas_slot(atlas, "data"))$view %in% matched
  new_sf <- data_sf(atlas_slot(atlas, "data"))[keep_mask, , drop = FALSE]

  if (nrow(new_sf) == 0) {
    cli::cli_warn("No views matched, sf data will be NULL")
    new_sf <- NULL
  }

  new_data <- rebuild_atlas_data(atlas, new_sf)
  kept <- rebuild_atlas(atlas, new_data)
  if (is.null(new_sf)) {
    return(kept)
  }
  atlas_view_gather(kept)
}


#' Change which regions are drawn inside a view
#'
#' Verbs that prune depictions, each by a different criterion:
#'
#' - `atlas_prune_region()`: by name
#' - `atlas_prune_small()`: by absolute area
#' - `atlas_prune_weak()`: by area as a share of the region's best view
#'
#' None of these adds a view, and none removes a region from `core`: the
#' region stays and is still legended, while its depiction in some view goes.
#' A view can still disappear as a consequence --- `atlas_prune_weak()` drops
#' a view that keeps no region, and the other two drop a view whose last
#' remaining geometry they removed.
#'
#' `atlas_prune_small()` and `atlas_prune_weak()` are the same
#' operation asked two ways, an absolute area against a share of the region's
#' largest appearance, with one difference that decides between them:
#' `atlas_prune_weak()` keeps every region in at least one view, while
#' `atlas_prune_small()` with the default `scope = "region"` can take a
#' region's geometry out of every view, leaving it legended but drawn nowhere
#' --- and the higher the threshold, the more regions that happens to. Check
#' [atlas_undrawn()] after raising `min_area`.
#'
#' For views as objects, see [view_manipulation]; to remove a region from the
#' atlas altogether, [region_manipulation].
#'
#' @template atlas
#' @template match_on
#' @template views
#' @template match
#' @template ignore_case
#' @template pattern
#' @param min_area For `atlas_prune_small()`: minimum area to keep.
#'   What it applies to depends on `scope`; with the default
#'   `scope = "region"` context geometries are never removed.
#'
#' @return Modified `ggseg_atlas` object
#'
#' @examples
#' dk() |> atlas_prune_small(min_area = 10)
#'
#' @seealso [atlas_manipulation] for the other groups
#' @name drawing_manipulation
#' @export
#' @family atlas manipulations
atlas_prune_region <- function(
  atlas,
  pattern,
  match_on = c("label", "region"),
  views = NULL,
  match = c("exact", "pattern"),
  ignore.case = TRUE # nolint: object_name_linter.
) {
  match_on <- match.arg(match_on)
  match <- match.arg(match)
  check_region_pattern(pattern)
  views <- resolve_view_scope(views, atlas, match)

  if (!region_pattern_selects(atlas, pattern, match_on, ignore.case)) {
    warn_no_region_match(pattern, "Nothing was pruned.", atlas)
    return(atlas)
  }

  if (is.null(data_sf(atlas_slot(atlas, "data")))) {
    return(prune_region_poly(atlas, pattern, match_on, views, ignore.case))
  }

  require_sf("atlas_prune_region()")

  if (match_on == "region") {
    match_col <- atlas_slot(atlas, "core")$region
    hit <- grepl(pattern, match_col, ignore.case = ignore.case) &
      !is.na(match_col)
    labels_to_remove <- atlas_slot(atlas, "core")$label[hit]
    is_match <- data_sf(atlas_slot(atlas, "data"))$label %in% labels_to_remove
  } else {
    is_match <- grepl(
      pattern,
      data_sf(atlas_slot(atlas, "data"))$label,
      ignore.case = ignore.case
    )
  }

  if (!is.null(views)) {
    is_match <- is_match & data_sf(atlas_slot(atlas, "data"))$view %in% views
  }

  is_match[is.na(data_sf(atlas_slot(atlas, "data"))$label)] <- FALSE
  new_sf <- data_sf(atlas_slot(atlas, "data"))[!is_match, , drop = FALSE]

  if (nrow(new_sf) == 0) {
    cli::cli_warn("All region geometries removed, sf data will be NULL")
    new_sf <- NULL
  }

  new_data <- rebuild_atlas_data(atlas, new_sf)
  atlas_view_gather(rebuild_atlas(atlas, new_data))
}


#' @describeIn drawing_manipulation Remove geometry below a minimum area
#'   threshold. With `scope = "region"` (the default) a label's whole geometry
#'   in a view is removed when its combined area is too small, and context
#'   geometries (labels not in core) are never removed. With
#'   `scope = "piece"` individual disconnected pieces are removed while the
#'   rest of the region stays -- use this to clear stray specks left by
#'   volumetric projection. A region's largest piece anywhere in the atlas is
#'   always kept, so no region disappears -- a speck in one view goes when
#'   the same region is drawn properly in another. Context is cleaned too.
#'   Optionally scope to specific views. Views are re-packed via
#'   [atlas_view_gather()] in case any view shrank. Here `pattern` is
#'   optional and restricts removal to the labels it matches; it also takes
#'   a function of the atlas returning a pattern, so [context()] and
#'   [regions()] can be passed unevaluated.
#'   Matching here is always case-insensitive -- this verb takes no
#'   `ignore.case`.
#' @param scope Whether `min_area` applies to a label's whole geometry in a
#'   view (`"region"`, the default) or to each disconnected piece
#'   (`"piece"`).
#' @param exclude For `atlas_prune_small()`: optional regex sparing the
#'   labels it matches from removal. Only one of `pattern` and `exclude` may
#'   be given. Useful with `scope = "piece"`, where a thin structure such as
#'   a cortical ribbon has legitimately small pieces that should not be
#'   treated as specks.
#' @param labels `r lifecycle::badge("deprecated")` Renamed to `pattern`.
#' @export
#' @family atlas manipulations
atlas_prune_small <- function(
  atlas,
  min_area,
  views = NULL,
  scope = c("region", "piece"),
  pattern = NULL,
  exclude = NULL,
  match = c("exact", "pattern"),
  labels = lifecycle::deprecated()
) {
  pattern <- resolve_renamed_arg(
    new = pattern,
    old = labels,
    fn = "atlas_prune_small",
    from = "labels",
    to = "pattern",
    when = "0.0.4.9070"
  )
  scope <- match.arg(scope)
  match <- match.arg(match)
  views <- resolve_view_scope(views, atlas, match)
  pattern <- resolve_label_pattern(pattern, atlas)
  exclude <- resolve_label_pattern(exclude, atlas)

  if (!is.null(pattern) && !is.null(exclude)) {
    cli::cli_abort(
      "Specify only one of {.arg pattern} or {.arg exclude}, not both."
    )
  }

  if (identical(scope, "piece")) {
    return(remove_small_pieces(atlas, min_area, views, pattern, exclude))
  }

  if (is.null(data_sf(atlas_slot(atlas, "data")))) {
    if (is.null(data_poly(atlas_slot(atlas, "data")))) {
      cli::cli_warn("Atlas has no 2D geometry, nothing to remove")
      return(atlas)
    }
    res <- polygons_remove_small(
      data_poly(atlas_slot(atlas, "data")),
      min_area,
      core = atlas_slot(atlas, "core"),
      views = views,
      pattern = pattern,
      exclude = exclude
    )
    if (res$n_removed > 0) {
      cli::cli_alert_info(
        "Removed {res$n_removed} geometr{?y/ies} below area {min_area}"
      )
    }
    return(atlas_view_gather(set_atlas_polygons(atlas, res$polygons)))
  }

  require_sf("atlas_prune_small()")
  areas <- as.numeric(sf::st_area(data_sf(atlas_slot(atlas, "data"))$geometry))
  is_context <- is.na(data_sf(atlas_slot(atlas, "data"))$label) |
    !data_sf(atlas_slot(atlas, "data"))$label %in%
      atlas_slot(atlas, "core")$label
  is_small <- areas < min_area & !is_context

  if (!is.null(views)) {
    is_small <- is_small & data_sf(atlas_slot(atlas, "data"))$view %in% views
  }
  is_small <- scope_drop_to_labels(
    is_small,
    data_sf(atlas_slot(atlas, "data"))$label,
    pattern,
    exclude
  )

  n_removed <- sum(is_small)
  if (n_removed > 0) {
    cli::cli_alert_info(
      "Removed {n_removed} geometr{?y/ies} below area {min_area}"
    )
  }

  new_sf <- data_sf(atlas_slot(atlas, "data"))[!is_small, , drop = FALSE]
  new_data <- rebuild_atlas_data(atlas, new_sf)
  atlas_view_gather(rebuild_atlas(atlas, new_data))
}


#' @describeIn drawing_manipulation Keep each region only in the views that show
#'   it well.
#'
#'   A slice or projection slab catches a structure in cross-section as readily
#'   as along its length, so most regions leave a sliver in most views. That
#'   leaves every panel cluttered and every region drawn several times over. A
#'   region is kept only where it is substantially represented: in any view
#'   holding at least `threshold` of the area it reaches in its best view.
#'
#'   Regions are compared as a whole, across all the labels that share a
#'   `region` in `core`, so bilateral structures stay together -- assigning
#'   left and right independently splits pairs across panels, which reads as
#'   an error rather than a choice. Every region is guaranteed to survive in
#'   at least one view, and context geometry (labels absent from `core`, such
#'   as a cortical outline) is never touched.
#'
#'   Single-hemisphere views are the awkward case: a sagittal panel cuts one
#'   hemisphere while axial and coronal panels show both, so on raw area it
#'   loses every comparison and empties out. Such views are detected from the
#'   hemispheres actually present in each view and their areas scaled to
#'   match, so they compete fairly. Pass `weights` to override.
#'
#'   What it costs. The shares are spread rather than clustered, so no
#'   threshold separates slivers from substance: on the bundled [aseg()] the
#'   median depiction outside a region's best view still holds 56% of it.
#'   Raising `threshold` buys a less crowded figure by dropping depictions
#'   that are anatomically real, and [atlas_undrawn()] will not report the
#'   loss, because every region is kept somewhere. Look at the views.
#' @param threshold For `atlas_prune_weak()`: minimum share, between 0 and 1,
#'   of a region's best-view area that a view must hold to keep drawing it.
#'   Higher values are more aggressive.
#' @param weights For `atlas_prune_weak()`: optional named numeric vector of
#'   per-view multipliers applied before comparing areas. Overrides the
#'   automatic hemisphere-coverage weighting for the views named.
#' @export
atlas_prune_weak <- function(
  atlas,
  threshold = 0.5,
  weights = NULL
) {
  check_prune_threshold(threshold)

  if (is.null(geom_from_data(atlas_slot(atlas, "data")))) {
    cli::cli_warn("Atlas has no 2D geometry, nothing to select")
    return(atlas)
  }
  polygons <- atlas_polygons(atlas)

  flat <- polygons_unnest(polygons)
  flat <- flat[flat$label %in% atlas_slot(atlas, "core")$label, , drop = FALSE]
  if (!nrow(flat)) {
    cli::cli_warn("Atlas has no core geometry, nothing to select")
    return(atlas)
  }

  view_names <- atlas_views(atlas)
  keep <- prune_weak_matrix(atlas, flat, view_names, threshold, weights)
  atlas <- apply_prune_weak(atlas, keep, view_names)

  cli::cli_alert_info(
    "Regions drawn per view: \\
     {paste(view_names, colSums(keep), sep = '=', collapse = ', ')}"
  )

  atlas_view_gather(atlas)
}


#' @describeIn drawing_manipulation Deprecated. Use `atlas_prune_weak()`: the
#'   old name read as the verb for choosing which views an atlas keeps, which
#'   is [atlas_view_keep()], and not for choosing which views draw a region.
#' @export
atlas_view_select <- function(
  atlas,
  threshold = 0.5,
  weights = NULL
) {
  lifecycle::deprecate_warn(
    "0.1.0",
    "atlas_view_select()",
    "atlas_prune_weak()"
  )
  atlas_prune_weak(atlas, threshold = threshold, weights = weights)
}


#' @describeIn drawing_manipulation Deprecated. Use `atlas_prune_region()`:
#'   the old name read as a verb on views, when it removes no view --- the
#'   region stays in `core` and only its depiction in the named views goes.
#'   For removing views themselves see [atlas_view_remove()].
#' @export
atlas_view_remove_region <- function(
  atlas,
  pattern,
  match_on = c("label", "region"),
  views = NULL,
  match = c("exact", "pattern"),
  ignore.case = TRUE # nolint: object_name_linter.
) {
  lifecycle::deprecate_warn(
    "0.1.0",
    "atlas_view_remove_region()",
    "atlas_prune_region()"
  )
  atlas_prune_region(
    atlas,
    pattern = pattern,
    match_on = match_on,
    views = views,
    match = match,
    ignore.case = ignore.case
  )
}


#' @describeIn drawing_manipulation Deprecated. Use `atlas_prune_small()`: the
#'   old name read as a verb on views, when it removes no view. Note the
#'   near-namesake in ggseg.extra, `atlas_view_remove_sparse()`, which really
#'   does drop views; the two were a letter apart in intent and are not any
#'   more.
#' @export
atlas_view_remove_small <- function(
  atlas,
  min_area,
  views = NULL,
  scope = c("region", "piece"),
  pattern = NULL,
  exclude = NULL,
  match = c("exact", "pattern"),
  labels = lifecycle::deprecated()
) {
  lifecycle::deprecate_warn(
    "0.1.0",
    "atlas_view_remove_small()",
    "atlas_prune_small()"
  )
  pattern <- resolve_renamed_arg(
    new = pattern,
    old = labels,
    fn = "atlas_view_remove_small",
    from = "labels",
    to = "pattern",
    when = "0.0.4.9070"
  )
  atlas_prune_small(
    atlas,
    min_area = min_area,
    views = views,
    scope = scope,
    pattern = pattern,
    exclude = exclude,
    match = match
  )
}


#' @describeIn view_manipulation Reposition remaining views to close gaps
#'   after view removal.
#' @export
#' @family atlas manipulations
atlas_view_gather <- function(atlas, gap = 0.15) {
  sf_data <- data_sf(atlas_slot(atlas, "data"))
  if (is.null(sf_data)) {
    return(gather_without_sf(atlas, gap))
  }
  if (!inherits(sf_data, "sf") || nrow(sf_data) == 0) {
    return(atlas)
  }

  new_sf <- reposition_views(
    sf_data,
    type = atlas_slot(atlas, "type"),
    gap = gap
  )
  # nocov start: reposition_views always returns sf for non-empty sf input;
  # this guards a broken contract and cannot be reached in normal use.
  if (is.null(new_sf) || !inherits(new_sf, "sf")) {
    return(atlas)
  }
  # nocov end
  new_data <- rebuild_atlas_data(atlas, new_sf)
  rebuild_atlas(atlas, new_data)
}


#' @describeIn view_manipulation Reorder views and reposition. Views not
#'   in `order` are appended at end.
#' @export
#' @family atlas manipulations
atlas_view_reorder <- function(atlas, order, gap = 0.15) {
  available <- views_from_data(atlas_slot(atlas, "data"))
  unmatched <- setdiff(order, available)
  if (length(unmatched) > 0 && length(available) > 0) {
    cli::cli_warn(c(
      "{.arg order} names no view in this atlas: {.val {unmatched}}.",
      "i" = "Available views: {.val {available}}."
    ))
  }
  if (is.null(data_sf(atlas_slot(atlas, "data")))) {
    return(view_reorder_poly(atlas, order, gap))
  }

  sf_data <- data_sf(atlas_slot(atlas, "data"))
  current_views <- unique(sf_data$view)

  missing_from_order <- setdiff(current_views, order)
  if (length(missing_from_order) > 0) {
    order <- c(order, missing_from_order)
  }

  order <- order[order %in% current_views]

  if (length(order) == 0) {
    cli::cli_warn("No matching views found in order specification")
    return(atlas)
  }

  group_order <- view_reorder_group_order(
    sf_data,
    order,
    atlas_slot(atlas, "type")
  )

  new_sf <- reposition_views(
    sf_data,
    type = atlas_slot(atlas, "type"),
    gap = gap,
    group_order = group_order
  )
  new_data <- rebuild_atlas_data(atlas, new_sf)
  rebuild_atlas(atlas, new_data)
}


#' @noRd
warn_rename_changed_nothing <- function(regions, renamed, pattern, match_on) {
  unchanged <- identical(regions, renamed)
  if (length(regions) == 0 || !unchanged) {
    return(invisible())
  }
  cli::cli_warn(c(
    "No region was renamed.",
    "i" = "{.val {pattern}} matches {length(regions)} row{?s} on
      {.field {match_on}}, but none of their regions contain it.",
    "i" = "Pass a function as {.arg replacement} to set those regions
      outright, or {.code match_on = \"region\"} to match the region text."
  ))
}


#' Warn that a pattern selected nothing
#'
#' The region verbs are pattern-driven, so a typo or a pattern written for a
#' different parcellation selects nothing and the call does nothing. Silence
#' there is indistinguishable from success, which is how dead
#' `atlas_region_remove("corpuscallosum")` calls survived in published
#' cerebellar documentation. `atlas_simplify()` in ggseg.extra has warned in
#' the same situation for some time; this is the same courtesy.
#' @noRd
warn_no_region_match <- function(
  pattern,
  consequence,
  atlas = NULL,
  call = rlang::caller_env()
) {
  cli::cli_warn(
    c(
      "No regions matched {.val {pattern}}.",
      "i" = consequence,
      legacy_region_hint(atlas, pattern)
    ),
    call = call
  )
}


#' Abort on a pattern the regex engine cannot compile
#'
#' A label is a plausible thing to pass as `pattern`, and atlas labels hold
#' regex metacharacters: `lh_V5-MT+_L` (Brainnetome) compiles but matches
#' nothing, while an unbalanced bracket does not compile at all and surfaces
#' as a bare TRE error naming neither the argument nor the way out.
#' @noRd
check_region_pattern <- function(pattern, call = rlang::caller_env()) {
  check_pattern_arg(
    pattern,
    arg = "pattern",
    hint = "To match labels literally, wrap them with {.fn labels_to_pattern}.",
    call = call
  )
}


#' Refuse a pattern argument that is not a regular expression
#'
#' Shared by the region verbs and the view verbs, which both take a regex and
#' both used to fail differently: a region verb named the argument and the way
#' out, while a view verb let the bare TRE error through -- "invalid regular
#' expression 'axial_['" names neither `views` nor `match`, and reads like an
#' internal fault rather than a typo in the call.
#'
#' @param pattern The user's pattern.
#' @param arg Name of the argument it arrived in, for the message.
#' @param hint The way out, as a cli string.
#' @noRd
check_pattern_arg <- function(
  pattern,
  arg = "pattern",
  hint = NULL,
  call = rlang::caller_env()
) {
  ok <- tryCatch(
    {
      grepl(pattern, "", ignore.case = TRUE)
      TRUE
    },
    error = function(cnd) FALSE,
    warning = function(cnd) FALSE
  )
  if (!ok) {
    cli::cli_abort(
      c(
        "{.arg {arg}} is not a valid regular expression: {.val {pattern}}.",
        "i" = hint
      ),
      call = call
    )
  }
  invisible(pattern)
}


#' Whether a pattern selects any label in the atlas
#'
#' Geometry carries labels core does not -- context outlines like `cortex_` --
#' so a pattern that hits neither has selected nothing. Scoped to the atlas as
#' a whole, never to the views being operated on: a label absent from one view
#' is an ordinary per-view prune, not a mistake.
#' @noRd
region_pattern_selects <- function(
  atlas,
  pattern,
  match_on,
  ignore.case = TRUE # nolint: object_name_linter.
) {
  match_col <- atlas_slot(atlas, "core")[[match_on]]
  hit <- grepl(pattern, match_col, ignore.case = ignore.case)
  if (any(hit & !is.na(match_col))) {
    return(TRUE)
  }
  geom_matches_pattern(
    geom_from_data(atlas_slot(atlas, "data")),
    pattern,
    ignore.case
  )
}


#' Hint that a pattern looks like a pre-0.1.0 region name
#'
#' `region` was re-keyed to short, hemisphere-free identifiers in 0.1.0, so a
#' pattern carried over from older code matches nothing. Without this the only
#' symptom is a blank figure. Matched against the recorded 0.0.4 region names
#' rather than against `names`, which is the curated display name and need not
#' resemble what 0.0.4 shipped.
#' @noRd
legacy_region_hint <- function(atlas, pattern) {
  if (
    is.null(atlas) ||
      length(atlas_slot(atlas, "atlas")) != 1 ||
      is.na(atlas_slot(atlas, "atlas"))
  ) {
    return(character(0))
  }
  # nolint next: object_usage_linter.
  legacy <- .legacy_regions[[atlas_slot(atlas, "atlas")]]
  if (is.null(legacy)) {
    return(character(0))
  }
  hit <- grepl(pattern, legacy$legacy_region, ignore.case = TRUE)
  if (!any(hit)) {
    return(character(0))
  }
  # nolint start: object_usage_linter. Used in the cli template below.
  matched <- utils::head(unique(legacy$legacy_region[hit]), 3)
  current <- utils::head(
    stats::na.omit(unique(
      atlas_slot(atlas, "core")$region[match(
        legacy$label[hit],
        atlas_slot(atlas, "core")$label
      )]
    )),
    3
  )
  # nolint end
  c(
    "!" = cli::format_inline(
      "It matches the long-form {.field region} {.val {matched}}, which this
       atlas used before ggseg.formats 0.1.0, where {.field region} is now
       {.val {current}}."
    ),
    "i" = cli::format_inline(
      "Use {.fn legacy_region_map} for the full mapping."
    )
  )
}


#' @noRd
get_col <- function(x, type) {
  type <- match.arg(type, c("label", "region", "display", "hemi"))
  if (!type %in% names(x)) {
    return(character(0))
  }
  x[[type]]
}

#' @noRd
#' @keywords internal
guess_type <- function(x) {
  if ("type" %in% names(x) && !is.na(atlas_slot(x, "type")[1])) {
    return(unique(atlas_slot(x, "type")))
  }

  cli::cli_warn("Atlas type not set, attempting to guess type.")

  # Modern atlases keep 2D geometry in `$data`; fall back for legacy.
  views <- if (inherits(atlas_slot(x, "data"), "ggseg_atlas_data")) {
    views_from_data(atlas_slot(x, "data"))
  } else if (!is.null(atlas_slot(x, "sf"))) {
    atlas_slot(x, "sf")$view
  } else if ("view" %in% names(x)) {
    x$view
  } else {
    character(0)
  }

  if (any(grepl("medial|lateral", views))) {
    "cortical"
  } else {
    "subcortical"
  }
}


#' sf geometry for a region op, rehydrating a polygon-only atlas
#' Returns a list with the sf geometry and `was_polygon_only` (whether the
#' atlas had no native sf and was rehydrated from polygons).
#' @noRd
#' @keywords internal
region_op_sf_data <- function(data) {
  sf_data <- data_sf(data)
  was_polygon_only <- is.null(sf_data)
  if (was_polygon_only) {
    poly <- data_poly(data)
    if (is.null(poly)) {
      cli::cli_abort("Atlas has no 2D geometry to operate on.")
    }
    sf_data <- polygons_to_sf(poly)
  }
  list(sf_data = sf_data, was_polygon_only = was_polygon_only)
}


#' Map a boolean action to its sf combiner
#' @noRd
#' @keywords internal
region_op_combine <- function(action) {
  switch(
    action,
    difference = sf::st_difference,
    intersection = sf::st_intersection,
    union = function(a, b) sf::st_union(c(a, b)),
    symdifference = sf::st_sym_difference
  )
}


#' Apply a boolean region op within a single view
#'
#' `op` bundles the loop-invariant inputs assembled by [atlas_region_op()]:
#' `sf_data`, `geom_col`, `x_labels`, `y_labels`, `combine`, `action`,
#' `template`, `into`. Returns a one-row sf result for view `v`, or `NULL` when
#' there is no `x` geometry in the view or the op yields empty geometry.
#' @noRd
#' @keywords internal
region_op_view <- function(v, op) {
  in_view <- op$sf_data$view == v
  gx <- op$sf_data[[op$geom_col]][in_view & op$sf_data$label %in% op$x_labels]
  gy <- op$sf_data[[op$geom_col]][in_view & op$sf_data$label %in% op$y_labels]
  if (length(gx) == 0) {
    return(NULL)
  }
  gx <- sf::st_union(sf::st_make_valid(gx))
  geom <- if (length(gy) > 0) {
    op$combine(gx, sf::st_union(sf::st_make_valid(gy)))
  } else if (op$action == "intersection") {
    gx[0]
  } else {
    gx
  }
  geom <- sf::st_make_valid(geom)
  if (length(geom) == 0 || all(sf::st_is_empty(geom))) {
    return(NULL)
  }
  row <- op$template[1, , drop = FALSE]
  row$label <- op$into
  row$view <- v
  geom <- sf::st_union(geom)
  sf::st_crs(geom) <- sf::st_crs(op$sf_data)
  sf::st_geometry(row) <- geom
  row
}


#' Add a result region to `core`/`palette` when a colour is given
#' @noRd
#' @keywords internal
add_op_region_meta <- function(core, palette, into, colour) {
  if (is.null(colour)) {
    return(list(core = core, palette = palette))
  }
  if (!into %in% core$label) {
    core_row <- core[1, , drop = FALSE]
    core_row[] <- NA
    core_row$label <- into
    for (col in intersect(c("region", "display"), names(core_row))) {
      core_row[[col]] <- into
    }
    core <- rbind(core, core_row)
  }
  palette[[into]] <- colour
  list(core = core, palette = palette)
}


#' Gather an atlas that has no sf geometry
#'
#' Repositions the polygon representation when present; otherwise warns. Used
#' by [atlas_view_gather()]. Returns the (possibly unchanged) atlas.
#' @noRd
#' @keywords internal
gather_without_sf <- function(atlas, gap) {
  poly <- data_poly(atlas_slot(atlas, "data"))
  if (!is.null(poly)) {
    new_poly <- reposition_polygons(
      poly,
      type = atlas_slot(atlas, "type"),
      gap = gap
    )
    return(set_atlas_polygons(atlas, new_poly))
  }
  cli::cli_warn("Atlas has no 2D geometry")
  atlas
}


#' @param group_order Optional explicit left-to-right ordering of the
#'   view (or hemi+view) groups. When `NULL`, groups are ordered by their
#'   current centroid x so the packed layout is independent of row order
#'   (and therefore identical for sf and polygon representations).
#' @keywords internal
#' @noRd
reposition_views <- function(
  sf_obj,
  type = NULL,
  gap = 0.15,
  group_order = NULL
) {
  if (!inherits(sf_obj, "sf") && !inherits(sf_obj, "data.frame")) {
    return(sf_obj)
  }
  if (is.null(sf_obj) || nrow(sf_obj) == 0) {
    return(sf_obj)
  }

  require_sf("reposition_views()")

  if (inherits(sf_obj$geometry, "sfc_GEOMETRY")) {
    sf_obj <- sf::st_cast(sf_obj, "MULTIPOLYGON")
  }

  group_key <- sf_obj$view

  if (identical(type, "cortical")) {
    hemi <- hemi_from_label(sf_obj$label)
    group_key <- paste(hemi, sf_obj$view)
  }

  groups <- order_view_groups(
    group_key,
    group_order,
    centroid_x = function(g) {
      bbox <- sf::st_bbox(sf_obj$geometry[group_key == g])
      unname((bbox[["xmin"]] + bbox[["xmax"]]) / 2)
    }
  )

  view_data <- lapply(groups, function(g) {
    center_view_geometry(sf_obj[group_key == g, ])
  })

  view_data <- pack_views_horizontally(view_data, gap)

  result <- do.call(rbind, view_data)
  sf::st_as_sf(result)
}


#' Rebuild an atlas data object around a single new 2D geometry
#'
#' Stores `geom` (an sf or `brain_polygons` object, or NULL) in the unified
#' `geom` slot, preserving the 3D payload and clearing any legacy `sf` /
#' `polygons` slots so no redundant representation lingers.
#' @keywords internal
#' @noRd
rebuild_data_with_geom <- function(data, geom, keep_row = NULL) {
  filt <- function(df) {
    if (is.null(df) || is.null(keep_row)) {
      return(df)
    }
    df[keep_row(df$label), , drop = FALSE]
  }
  if (
    !is.null(atlas_slot(data, "vertices")) &&
      !is.null(atlas_slot(data, "meshes"))
  ) {
    ggseg_data_cerebellar(
      geom = geom,
      vertices = filt(atlas_slot(data, "vertices")),
      meshes = filt(atlas_slot(data, "meshes"))
    )
  } else if (!is.null(atlas_slot(data, "vertices"))) {
    if (inherits(data, "ggseg_data_cerebellar")) {
      ggseg_data_cerebellar(
        geom = geom,
        vertices = filt(atlas_slot(data, "vertices"))
      )
    } else if (inherits(data, "ggseg_data_hippocampal")) {
      ggseg_data_hippocampal(
        geom = geom,
        vertices = filt(atlas_slot(data, "vertices"))
      )
    } else {
      ggseg_data_cortical(
        geom = geom,
        vertices = filt(atlas_slot(data, "vertices"))
      )
    }
  } else if (!is.null(atlas_slot(data, "meshes"))) {
    if (inherits(data, "ggseg_data_white_matter")) {
      ggseg_data_white_matter(
        geom = geom,
        meshes = filt(atlas_slot(data, "meshes"))
      )
    } else {
      ggseg_data_subcortical(
        geom = geom,
        meshes = filt(atlas_slot(data, "meshes"))
      )
    }
  } else if (!is.null(atlas_slot(data, "centerlines"))) {
    ggseg_data_tract(
      geom = geom,
      centerlines = filt(atlas_slot(data, "centerlines"))
    )
  } else {
    new_data <- data
    new_data$geom <- geom
    new_data$sf <- NULL
    new_data$polygons <- NULL
    new_data
  }
}

#' @keywords internal
#' @noRd
rebuild_atlas_data <- function(atlas, new_sf) {
  rebuild_data_with_geom(atlas_slot(atlas, "data"), new_sf)
}

#' Swap in new polygon geometry on a polygon-only atlas
#'
#' Used by the sf-free view helpers. Stores `new_polygons` in the unified
#' `geom` slot and leaves the 3D payload untouched; `new_polygons` may be NULL
#' when all geometry was removed.
#' @noRd
#' @keywords internal
set_atlas_polygons <- function(atlas, new_polygons) {
  rebuild_atlas(
    atlas,
    rebuild_data_with_geom(atlas_slot(atlas, "data"), new_polygons)
  )
}

#' @noRd
#' @keywords internal
rebuild_atlas <- function(atlas, new_data) {
  validate_data_labels(
    new_data,
    atlas_slot(atlas, "core"),
    report_2d_coverage = FALSE
  )

  new_ggseg_atlas(
    atlas_slot(atlas, "atlas"),
    atlas_slot(atlas, "type"),
    atlas_slot(atlas, "palette"),
    atlas_slot(atlas, "core"),
    new_data,
    atlas_slot(atlas, "provenance"),
    space = attr(atlas, "space", exact = TRUE)
  )
}


#' Classify hemisphere from an `lh_`/`rh_` label prefix
#'
#' Shared by the reposition/reorder helpers, which group cortical geometry by
#' hemisphere. Labels matching neither prefix get `default`.
#' @noRd
#' @keywords internal
hemi_from_label <- function(label, default = "") {
  out <- rep(default, length(label))
  out[grepl("^lh[_.]", label)] <- "left"
  out[grepl("^rh[_.]", label)] <- "right"
  out
}


#' Resolve an `atlas_region_op()` operand pattern to labels
#'
#' Region matches use the core `region` column; label matches grep the sf
#' labels directly. Extracted from [atlas_region_op()].
#' @noRd
#' @keywords internal
region_op_labels <- function(pattern, core, sf_data, match_on) {
  if (match_on == "region") {
    hit <- grepl(pattern, core$region, ignore.case = TRUE) &
      !is.na(core$region)
    core$label[hit]
  } else {
    unique(grep(pattern, sf_data$label, ignore.case = TRUE, value = TRUE))
  }
}


#' Build the combined-geometry rows for an `atlas_region_op()`
#'
#' Bundles the loop-invariant op inputs and runs `region_op_view()` across
#' every view, returning the row-bound sf result (or NULL when empty).
#' Extracted from [atlas_region_op()].
#' @noRd
#' @keywords internal
region_op_result <- function(sf_data, x_labels, y_labels, action, into) {
  op <- list(
    sf_data = sf_data,
    geom_col = attr(sf_data, "sf_column"),
    x_labels = x_labels,
    y_labels = y_labels,
    combine = region_op_combine(action),
    action = action,
    template = sf_data[sf_data$label %in% x_labels, , drop = FALSE][
      0,
      ,
      drop = FALSE
    ],
    into = into
  )
  result_rows <- lapply(unique(sf_data$view), region_op_view, op)
  do.call(rbind, result_rows)
}


#' Remove region geometry from a polygon-only atlas
#'
#' The sf-free branch of [atlas_prune_region()]: resolves labels to
#' drop, removes them from the polygon representation, and re-packs views.
#' @noRd
#' @keywords internal
prune_region_poly <- function(
  atlas,
  pattern,
  match_on,
  views,
  ignore.case = TRUE # nolint: object_name_linter.
) {
  if (is.null(data_poly(atlas_slot(atlas, "data")))) {
    cli::cli_warn("Atlas has no 2D geometry, nothing to remove")
    return(atlas)
  }
  poly_labels <- data_poly(atlas_slot(atlas, "data"))$label
  if (match_on == "region") {
    hit <- grepl(
      pattern,
      atlas_slot(atlas, "core")$region,
      ignore.case = ignore.case
    ) &
      !is.na(atlas_slot(atlas, "core")$region)
    drop_labels <- atlas_slot(atlas, "core")$label[hit]
  } else {
    drop_labels <- poly_labels[
      grepl(pattern, poly_labels, ignore.case = ignore.case)
    ]
  }
  new_poly <- polygons_remove_region(
    data_poly(atlas_slot(atlas, "data")),
    drop_labels,
    views = views
  )
  if (is.null(new_poly)) {
    cli::cli_warn("All region geometries removed, 2D geometry will be NULL")
  }
  atlas_view_gather(set_atlas_polygons(atlas, new_poly))
}


#' Reorder views on a polygon-only atlas
#'
#' The sf-free branch of [atlas_view_reorder()]: warns when no requested view
#' matches, then reorders and re-packs the polygon representation.
#' @noRd
#' @keywords internal
view_reorder_poly <- function(atlas, order, gap) {
  if (is.null(data_poly(atlas_slot(atlas, "data")))) {
    cli::cli_warn("Atlas has no 2D geometry")
    return(atlas)
  }
  current_views <- unique(
    polygons_unnest(data_poly(atlas_slot(atlas, "data")))[["view"]]
  )

  # Omitted views are appended, so an empty result means none exist.
  order <- c(order, setdiff(current_views, order))
  order <- order[order %in% current_views]
  if (length(order) == 0) {
    cli::cli_warn("No matching views found in order specification")
    return(atlas)
  }

  new_poly <- reorder_polygons(
    data_poly(atlas_slot(atlas, "data")),
    order,
    type = atlas_slot(atlas, "type"),
    gap = gap
  )
  set_atlas_polygons(atlas, new_poly)
}


#' Expand a requested view order into reposition group keys
#'
#' For cortical atlases the packed groups are hemi+view, so each requested
#' view expands into its present hemispheres in left/right order. Other types
#' use the view order as-is. Extracted from [atlas_view_reorder()].
#' @noRd
#' @keywords internal
view_reorder_group_order <- function(sf_data, order, type) {
  if (!identical(type, "cortical")) {
    return(order)
  }
  hemi <- hemi_from_label(sf_data$label)
  unlist(lapply(order, function(v) {
    hemis <- intersect(
      c("left", "right", ""),
      unique(hemi[sf_data$view == v])
    )
    paste(hemis, v)
  }))
}


#' Read the view names off an atlas data object
#'
#' The payload half of [atlas_views()], split out so [guess_type()] can read
#' views off a list that is not yet classed as an atlas.
#' @noRd
#' @keywords internal
views_from_data <- function(data) {
  if (!is.null(data_sf(data))) {
    return(unique(data_sf(data)$view))
  }
  if (!is.null(data_poly(data))) {
    return(unique(polygons_unnest(data_poly(data))[["view"]]))
  }
  NULL
}


#' Warn about requested views that match nothing in the atlas
#'
#' The view verbs build one regex by `|`-joining `views`, so a request that is
#' half wrong still matches overall: `c("coronal_3", "axial_3")` on an atlas
#' with no `coronal_3` succeeds on `axial_3` alone and the invalid half goes
#' unreported. Each element is therefore checked on its own, and elements that
#' are themselves alternations are split first.
#'
#' @param views The user's requested views (character, possibly alternations).
#' @param available The view names the atlas actually has.
#' @param arg Name of the argument to blame in the warning.
#' @return `invisible(NULL)`, called for the warning.
#' @noRd
#' @keywords internal
warn_unmatched_views <- function(
  views,
  available,
  arg = "views",
  match = "exact"
) {
  if (length(views) == 0 || length(available) == 0) {
    return(invisible(NULL))
  }
  wanted <- split_view_names(views)
  if (identical(match, "pattern")) {
    lapply(wanted, check_view_pattern, arg = arg)
    hit <- vapply(
      wanted,
      function(w) any(grepl(w, available, ignore.case = TRUE)),
      logical(1)
    )
  } else {
    hit <- tolower(wanted) %in% tolower(available)
  }
  unmatched <- unique(wanted[!hit])
  if (length(unmatched) == 0) {
    return(invisible(NULL))
  }
  cli::cli_warn(c(
    "{.arg {arg}} matched no view in this atlas: {.val {unmatched}}.",
    "i" = "Available views: {.val {available}}."
  ))
  invisible(NULL)
}


#' A view scope resolved to the atlas's own view names
#'
#' `NULL` means every view, and has to survive as `NULL` rather than becoming
#' "all of them": the verbs read it as "do not scope at all". Anything else is
#' resolved here, once, so the internals downstream mask rows with `%in%`
#' instead of each running its own match.
#' @noRd
resolve_view_scope <- function(views, atlas, match = "exact") {
  if (is.null(views)) {
    return(NULL)
  }
  available <- views_from_data(atlas_slot(atlas, "data"))
  warn_unmatched_views(views, available, match = match)
  match_views(views, available, match)
}


#' A `views` argument as a flat vector of names
#'
#' `"a|b"` and `c("a", "b")` are the same request, so both collapse to the
#' same vector before anything is matched.
#' @noRd
split_view_names <- function(views) {
  wanted <- unlist(strsplit(as.character(views), "|", fixed = TRUE))
  wanted[nzchar(wanted)]
}


#' Refuse a view pattern that is not a regular expression
#'
#' Checked per term rather than on the joined alternation, so the message
#' names the term the caller wrote instead of the `|`-joined string the
#' matcher builds out of it.
#' @noRd
check_view_pattern <- function(pattern, arg = "views") {
  check_pattern_arg(
    pattern,
    arg = arg,
    hint = "To take view names literally, use {.code match = \"exact\"}.",
    call = rlang::caller_env(4)
  )
}


#' The atlas's own view names that a `views` argument picks out
#'
#' Resolving the request against the atlas before any row is touched keeps
#' one notion of what matched: the callers mask rows with `%in%` on the
#' result, so a view either matched or it did not, and the backends cannot
#' disagree about it.
#' @noRd
match_views <- function(views, available, match = "exact", arg = "views") {
  if (length(views) == 0 || length(available) == 0) {
    return(character(0))
  }
  available <- as.character(available)
  if (identical(match, "pattern")) {
    lapply(split_view_names(views), check_view_pattern, arg = arg)
    pattern <- paste(as.character(views), collapse = "|")
    return(grep(pattern, available, ignore.case = TRUE, value = TRUE))
  }
  available[tolower(available) %in% tolower(split_view_names(views))]
}


#' Centre a single view's geometry on the origin
#'
#' Shifts a view's sf rows so their bounding-box centre sits at `(0, 0)`,
#' the per-group step of `reposition_views()`.
#' @noRd
#' @keywords internal
center_view_geometry <- function(df) {
  bbox <- sf::st_bbox(df$geometry)
  center_x <- (bbox["xmin"] + bbox["xmax"]) / 2
  center_y <- (bbox["ymin"] + bbox["ymax"]) / 2
  df$geometry <- df$geometry - c(center_x, center_y)
  df
}


#' Pack origin-centred views left-to-right with a proportional gap
#'
#' Takes the centred per-view sf data from `reposition_views()` and offsets
#' each so the views sit side by side, top-aligned, separated by `gap` times
#' the widest view's width.
#' @noRd
#' @keywords internal
pack_views_horizontally <- function(view_data, gap) {
  ranges <- lapply(view_data, function(df) {
    coords <- sf::st_coordinates(df$geometry)
    list(x_range = range(coords[, 1]), y_range = range(coords[, 2]))
  })

  widths <- vapply(ranges, function(r) diff(r$x_range), numeric(1))
  half_widths <- vapply(ranges, function(r) max(abs(r$x_range)), numeric(1))
  max_height <- max(vapply(ranges, function(r) max(abs(r$y_range)), numeric(1)))
  gap_size <- max(widths) * gap

  x_left <- cumsum(c(0, widths + gap_size))[seq_along(view_data)]
  x_offsets <- x_left + half_widths
  Map(
    function(view, x_offset) {
      view$geometry <- view$geometry + c(x_offset, max_height)
      view
    },
    view_data,
    x_offsets
  )
}


#' Scale each view by how much of the brain it can possibly show
#'
#' A view that cuts a single hemisphere can never match a bilateral view on
#' area, so on raw comparison it loses every region. Weight each view by the
#' reciprocal of the hemisphere share it covers, measured from the geometry
#' itself rather than assumed from the view's name.
#' @noRd
view_hemisphere_weights <- function(atlas, flat, view_names, weights) {
  hemi <- atlas_slot(atlas, "core")$hemi[match(
    flat$label,
    atlas_slot(atlas, "core")$label
  )]
  lateral <- hemi %in% c("left", "right")
  n_hemi <- vapply(
    view_names,
    function(v) {
      seen <- unique(hemi[lateral & flat$view == v])
      max(length(seen), 1L)
    },
    integer(1)
  )
  auto <- max(n_hemi) / n_hemi

  if (!is.null(weights)) {
    if (is.null(names(weights))) {
      cli::cli_abort("{.arg weights} must be a named numeric vector.")
    }
    unknown <- setdiff(names(weights), view_names)
    if (length(unknown)) {
      cli::cli_abort("Unknown view{?s} in {.arg weights}: {.val {unknown}}.")
    }
    auto[names(weights)] <- weights
  }

  auto
}


#' Remove disconnected pieces below an area threshold
#'
#' Piece-level counterpart of [atlas_prune_small()]. sf atlases are
#' routed through the polygon representation, which is where piece geometry is
#' explicit, and converted back afterwards.
#' @noRd
#' @keywords internal
remove_small_pieces <- function(
  atlas,
  min_area,
  views = NULL,
  pattern = NULL,
  exclude = NULL
) {
  if (
    is.null(data_poly(atlas_slot(atlas, "data"))) &&
      is.null(data_sf(atlas_slot(atlas, "data")))
  ) {
    cli::cli_warn("Atlas has no 2D geometry, nothing to remove")
    return(atlas)
  }

  was_sf <- is.null(data_poly(atlas_slot(atlas, "data")))
  work <- if (was_sf) as_polygon_atlas(atlas) else atlas

  res <- polygons_remove_small_pieces(
    data_poly(atlas_slot(work, "data")),
    min_area,
    views = views,
    pattern = pattern,
    exclude = exclude
  )
  if (res$n_removed > 0) {
    cli::cli_alert_info(
      "Removed {res$n_removed} piece{?s} below area {min_area}"
    )
  }

  out <- atlas_view_gather(set_atlas_polygons(work, res$polygons))
  if (was_sf) as_sf_atlas(out) else out
}


#' Validate the `threshold` argument of [atlas_prune_weak()]
#' @noRd
check_prune_threshold <- function(threshold) {
  if (
    !rlang::is_scalar_double(threshold) && !rlang::is_scalar_integer(threshold)
  ) {
    cli::cli_abort("{.arg threshold} must be a single number.")
  }
  if (threshold < 0 || threshold > 1) {
    cli::cli_abort("{.arg threshold} must be between 0 and 1.")
  }
  invisible(threshold)
}


#' Resolve a renamed argument, warning when the old name is used
#' @noRd
resolve_renamed_arg <- function(
  new,
  old,
  fn,
  from,
  to,
  when,
  call = rlang::caller_env(),
  user_env = rlang::caller_env(2)
) {
  force(user_env)
  if (!lifecycle::is_present(old) || is.null(old)) {
    return(new)
  }
  if (!is.null(new)) {
    cli::cli_abort(
      c(
        "Pass either {.arg {to}} or the deprecated {.arg {from}}, not both.",
        "i" = "{.arg {from}} was renamed to {.arg {to}}."
      ),
      call = call
    )
  }
  lifecycle::deprecate_warn(
    when = when,
    what = paste0(fn, "(", from, ")"),
    with = paste0(fn, "(", to, ")"),
    user_env = user_env
  )
  old
}


#' Decide, per label and view, whether that label is drawn there
#'
#' Labels are compared within their `core$region`, so a bilateral structure's
#' left and right sides are selected together rather than competing.
#' @return Logical matrix, labels by views.
#' @noRd
# `flat` is core geometry only, so a context-only view has no column.
area_with_empty_views <- function(area_by_view, view_names) {
  empty <- setdiff(view_names, colnames(area_by_view))
  if (length(empty) > 0) {
    area_by_view <- cbind(
      area_by_view,
      matrix(
        0,
        nrow = nrow(area_by_view),
        ncol = length(empty),
        dimnames = list(rownames(area_by_view), empty)
      )
    )
  }
  area_by_view[, view_names, drop = FALSE]
}


prune_weak_matrix <- function(atlas, flat, view_names, threshold, weights) {
  areas <- polygon_geometry_areas(flat)

  area_by_view <- tapply(areas$area, list(areas$label, areas$view), sum)
  area_by_view <- area_with_empty_views(area_by_view, view_names)
  area_by_view[is.na(area_by_view)] <- 0

  weights <- view_hemisphere_weights(atlas, flat, view_names, weights)

  region <- atlas_slot(atlas, "core")$region[match(
    rownames(area_by_view),
    atlas_slot(atlas, "core")$label
  )]
  region[is.na(region)] <- rownames(area_by_view)[is.na(region)]

  region_area <- rowsum(area_by_view, region)
  region_area <- sweep(region_area, 2, weights, `*`)
  region_keep <- region_area >= threshold * apply(region_area, 1, max)

  keep <- region_keep[region, , drop = FALSE] & area_by_view > 0
  dimnames(keep) <- dimnames(area_by_view)

  # A sagittal plane is one-sided, so a label can have no geometry.
  empty <- rowSums(keep) == 0
  for (i in which(empty)) {
    keep[i, which.max(area_by_view[i, ])] <- TRUE
  }

  keep
}


#' Drop each label from the views its prune matrix rules out
#' @noRd
apply_prune_weak <- function(atlas, keep, view_names) {
  # One call per view: each re-packs coordinates and revalidates.
  for (view in view_names) {
    drop_labels <- rownames(keep)[!keep[, view]]
    # TRE will not compile much past 2500 alternation branches.
    batches <- split(drop_labels, ceiling(seq_along(drop_labels) / 500L))
    for (batch in batches) {
      atlas <- atlas_prune_region(
        atlas,
        labels_to_pattern(batch),
        match_on = "label",
        views = view
      )
    }
  }

  # Removing every region leaves the view behind, drawing only context.
  empty_views <- view_names[colSums(keep) == 0]
  if (length(empty_views)) {
    atlas <- atlas_view_remove(atlas, empty_views)
  }
  atlas
}


#' Names an added core column may not take
#'
#' `atlas_core_add()` lets an author carry richer classifications -- a
#' `network`, a `lobe` -- and those travel into the frame a plot is built
#' from. A few names cannot survive the trip:
#'
#' * `x`, `y`, `group` and `subgroup` are ggplot2's own. `ggseg` assigns
#'   `group` per polygon feature, so an atlas column of that name is
#'   overwritten at draw time and the classification is simply lost.
#' * `PANEL` and `flipped_aes` are ggplot2 internals, with the same problem.
#'
#' A clash with a *caller's* data column is ordinary and handled by
#' [join_atlas_data()]; this is the narrower case of a name the plotting
#' machinery owns outright.
#' @param nms Column names being added.
#' @param call Environment to blame.
#' @return `invisible(nms)`, called for the error.
#' @noRd
check_core_column_names <- function(nms, call = rlang::caller_env()) {
  reserved <- c("x", "y", "group", "subgroup", "PANEL", "flipped_aes")
  clashing <- intersect(nms, reserved)
  if (length(clashing) == 0) {
    return(invisible(nms))
  }
  cli::cli_abort(
    c(
      "{.arg data} adds {length(clashing)} column{?s} the plotting packages
       own: {.field {clashing}}.",
      "x" = "{cli::qty(length(clashing))}{.fn ggseg::geom_brain} sets
       {?it/them} per polygon, so the classification would be overwritten at
       draw time rather than drawn.",
      "i" = "Give {cli::qty(length(clashing))}{?it/them} a name of
       {?its/their} own, for example {.field {paste0(\"atlas_\", clashing)}}."
    ),
    class = "ggseg_reserved_core_column",
    call = call
  )
}
