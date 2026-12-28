#' Constructor for ggseg atlas
#'
#' Creates an object of class 'ggseg_atlas' for plotting brain parcellations
#' using ggseg (2D) and ggseg3d (3D).
#'
#' @param atlas atlas short name, length one
#' @param type atlas type: one of `"cortical"`, `"subcortical"`, `"tract"`,
#'   `"cerebellar"`, `"white_matter"` or `"hippocampal"`; see [atlas_types()]
#' @param palette named character vector of colours keyed by label
#' @param provenance optional named list recording how the atlas was built.
#'   Must carry `pipeline` and `created` when supplied; see
#'   [set_atlas_provenance()]. `NULL` for an atlas whose build is unrecorded.
#' @param space coordinate space the atlas's geometry is in, one of
#'   [atlas_spaces()], or `NULL` when it is not known. Records what the
#'   coordinates mean so two atlases can be checked before being drawn
#'   together; see [atlas_space()]. Leave `NULL` for an atlas whose geometry
#'   is vertex indices rather than coordinates.
#' @param core data.frame with required columns hemi, region, label. `label` is
#'   the key the palette and every geometry slot are joined on, so it must be
#'   unique: a duplicated `label` is an error. May contain additional columns
#'   for grouping or metadata (e.g., lobe, network, Brodmann area).
#' @param data a ggseg_atlas_data object created by
#'   [ggseg_data_cortical()], [ggseg_data_subcortical()],
#'   [ggseg_data_tract()], [ggseg_data_cerebellar()],
#'   [ggseg_data_white_matter()] or [ggseg_data_hippocampal()]. Must match
#'   the specified type.
#'
#' @return an object of class 'ggseg_atlas'
#'
#' @section The type vocabulary is closed:
#'
#' `type` accepts the values [atlas_types()] returns, plus the deprecated
#' `"wm"` alias for `"white_matter"`; anything else is rejected. This is
#' deliberate rather than a limitation waiting to be lifted. Between them
#' those types cover the major ways a brain is drawn on a 2D surface, and 3D
#' is covered by meshes.
#'
#' A type is not merely a label: it implies a geometry form, a view vocabulary
#' and a rendering contract that both `ggseg` and `ggseg3d` must implement. An
#' atlas carrying a type no renderer knows how to draw is one that cannot be
#' plotted, so the vocabulary is governed rather than open. The ecosystem is
#' open to adding a type, but adding one is a discussion to raise with the
#' maintainers first, not something a contributing package can do on its own.
#' Atlases *of the existing types* need no such discussion: that path is open,
#' documented, and is how every distributed atlas package was built.
#'
#' @export
#'
#' @examples
#' core <- data.frame(
#'   hemi = c("left", "left"),
#'   region = c("region1", "region2"),
#'   label = c("lh_region1", "lh_region2")
#' )
#' vertices <- data.frame(
#'   label = c("lh_region1", "lh_region2"),
#'   vertices = I(list(c(1L, 2L, 3L), c(4L, 5L, 6L)))
#' )
#' atlas <- ggseg_atlas(
#'   atlas = "test",
#'   type = "cortical",
#'   core = core,
#'   data = ggseg_data_cortical(vertices = vertices)
#' )
ggseg_atlas <- function(
  atlas,
  type,
  core,
  data,
  palette = NULL,
  provenance = NULL,
  space = NULL
) {
  type <- migrate_atlas_type(type)
  type <- match.arg(type, atlas_types())

  validate_ggseg_atlas_inputs(atlas, core, data, type)

  data <- validate_data_labels(data, core, report_2d_coverage = TRUE)

  if (!is.null(palette)) {
    palette <- validate_palette(palette, core)
  }

  provenance <- validate_provenance(provenance)
  space <- validate_space(space)

  new_ggseg_atlas(atlas, type, palette, core, data, provenance, space)
}


#' @rdname ggseg_atlas
#' @export
brain_atlas <- function(atlas, type, core, data, palette = NULL) {
  lifecycle::deprecate_warn(
    "0.1.0",
    "brain_atlas()",
    "ggseg_atlas()"
  )
  ggseg_atlas(
    atlas = atlas,
    type = type,
    core = core,
    data = data,
    palette = palette
  )
}


#' Check ggseg atlas class
#'
#' These functions check both the class tag and structural validity
#' by passing the object through [ggseg_atlas()]. An object that
#' carries the right class but fails validation returns `FALSE`.
#'
#' @param x an object
#' @return logical
#' @seealso [assert_ggseg_atlas()], which aborts with the reason instead of
#'   reducing it to `FALSE`.
#' @name is_ggseg_atlas
#' @export
#' @examples
#' is_ggseg_atlas(dk())
#' is_cortical_atlas(dk())
#' is_subcortical_atlas(aseg())
#' is_tract_atlas(tracula())
is_ggseg_atlas <- function(x) {
  is_atlas_class(x) && validate_ggseg_atlas(x)
}

#' @rdname is_ggseg_atlas
#' @export
is_cortical_atlas <- function(x) {
  inherits(x, "cortical_atlas") && validate_ggseg_atlas(x)
}

#' @rdname is_ggseg_atlas
#' @export
is_subcortical_atlas <- function(x) {
  inherits(x, "subcortical_atlas") && validate_ggseg_atlas(x)
}

#' @rdname is_ggseg_atlas
#' @export
is_tract_atlas <- function(x) {
  inherits(x, "tract_atlas") && validate_ggseg_atlas(x)
}

#' @rdname is_ggseg_atlas
#' @export
is_cerebellar_atlas <- function(x) {
  inherits(x, "cerebellar_atlas") && validate_ggseg_atlas(x)
}

#' @rdname is_ggseg_atlas
#' @export
is_white_matter_atlas <- function(x) {
  inherits(x, "white_matter_atlas") && validate_ggseg_atlas(x)
}

#' @describeIn is_ggseg_atlas Is this a flatmap atlas? The regions of a
#'   flatmap tile one continuous unfolded sheet, so removing a region leaves a
#'   hole in the sheet rather than revealing a backdrop behind it --- which is
#'   why the region verbs demote the unkept regions of a flatmap to context
#'   instead of deleting their geometry.
#' @export
is_flatmap_atlas <- function(x) {
  is_ggseg_atlas(x) && type_is_flatmap(atlas_type(x))
}

#' @rdname is_ggseg_atlas
#' @export
is_hippocampal_atlas <- function(x) {
  inherits(x, "hippocampal_atlas") && validate_ggseg_atlas(x)
}


#' @rdname is_ggseg_atlas
#' @export
is_wm_atlas <- function(x) {
  lifecycle::deprecate_warn(
    "0.1.0",
    "is_wm_atlas()",
    "is_white_matter_atlas()"
  )
  is_white_matter_atlas(x)
}

#' @rdname is_ggseg_atlas
#' @export
is_brain_atlas <- function(x) {
  lifecycle::deprecate_warn(
    "0.1.0",
    "is_brain_atlas()",
    "is_ggseg_atlas()"
  )
  is_ggseg_atlas(x)
}


#' Require a valid ggseg atlas, reporting why it is not
#'
#' The companion to [is_ggseg_atlas()] for code that cannot continue without a
#' valid atlas. The predicate answers a yes/no question and so has nothing to
#' say about *why* an object failed; callers that turned that `FALSE` into an
#' error could only report the class, which is the one thing that was usually
#' fine. `assert_ggseg_atlas()` separates the two failure kinds:
#'
#' * A wrong class is reported as a wrong class.
#' * A `ggseg_atlas` whose parts do not satisfy the schema aborts with the
#'   [ggseg_atlas()] constructor's own diagnostic, chained as the parent error,
#'   so the reader sees the missing column, the duplicated label or the
#'   mismatched data class instead of a message about the class tag.
#'
#' Prefer this wherever a bad atlas would otherwise propagate; keep
#' [is_ggseg_atlas()] for control flow, where signalling is wrong.
#'
#' @param x an object
#' @param arg argument name to report, for use inside another function
#' @param call environment the error is attributed to
#'
#' @return `x`, invisibly, when it is a valid atlas. Aborts otherwise.
#' @export
#' @examples
#' atlas <- assert_ggseg_atlas(dk())
#'
#' # An S7 atlas cannot be constructed invalid, so the invalid case is a
#' # legacy list atlas -- the shape an older release built.
#' broken <- structure(as.list(dk()), class = c("ggseg_atlas", "list"))
#' broken$core$label <- NULL
#' try(assert_ggseg_atlas(broken))
assert_ggseg_atlas <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!is_atlas_class(x)) {
    abort_not_ggseg_atlas(x, arg = arg, call = call)
  }

  stale <- atlas_schema_defect(x, arg)
  if (!is.null(stale)) {
    cli::cli_abort(stale, class = "ggseg.formats_stale_schema", call = call)
  }

  defect <- atlas_structure_defect(x)
  if (!is.null(defect)) {
    cli::cli_abort(
      "{.arg {arg}} is a {.cls ggseg_atlas} with an invalid structure.",
      class = "ggseg.formats_invalid_atlas",
      parent = defect,
      call = call
    )
  }

  invisible(x)
}

#' Check if object is a legacy ggseg3d atlas
#'
#' @param x an object
#' @return logical
#' @export
#' @examples
#' is_ggseg3d_atlas(dk())
is_ggseg3d_atlas <- function(x) {
  is.data.frame(x) && "ggseg_3d" %in% names(x)
}


#' Does this object claim to be an atlas?
#'
#' `TRUE` when `x` carries the `ggseg_atlas` or legacy `brain_atlas` class
#' tag, without the structural revalidation [is_ggseg_atlas()] performs. The
#' two answer different questions, and the difference matters at exactly one
#' kind of boundary: code that has to *repair* an atlas needs to recognise a
#' broken one, which `is_ggseg_atlas()` reports as `FALSE`.
#'
#' Use [is_ggseg_atlas()] to decide whether an atlas can be drawn or saved.
#' Use this to decide whether an object is an atlas at all -- upgrading a
#' published atlas, migrating a legacy one, or reporting why one is rejected.
#'
#' @param x an object
#' @return A logical scalar.
#' @seealso [is_ggseg_atlas()], which also revalidates the structure, and
#'   [assert_ggseg_atlas()], which aborts with the reason.
#' @export
#' @examples
#' is_atlas_class(dk())
#'
#' # A structurally broken atlas still claims to be one, which is what lets
#' # the migration verbs take hold of it.
#' broken <- structure(list(atlas = "x"), class = c("ggseg_atlas", "list"))
#' is_atlas_class(broken)
#' is_ggseg_atlas(broken)
is_atlas_class <- function(x) {
  inherits(x, "ggseg_atlas") || inherits(x, "brain_atlas")
}


#' Check a `core` table against the atlas schema
#'
#' Applies the schema rules [ggseg_atlas()] enforces on `core`, without
#' building an atlas: `core` must be a data.frame carrying `region` and
#' `label`, its `label` must be unique, and its `display` and `hemi` columns
#' must follow [core_contract]. Aborts on the first violation.
#'
#' It exists so an atlas author can check a table they are still assembling --
#' and so a test that mocks the constructor out can hold the pipeline to the
#' same contract the real constructor would, instead of restating the rules
#' and drifting from them.
#'
#' @param core The `core` data.frame to check.
#' @param atlas Atlas name, used only to name the atlas in the error message.
#' @return `invisible(NULL)`; called for the abort.
#'
#' @examples
#' assert_atlas_core(atlas_core(dk()), "dk")
#'
#' bad <- data.frame(region = c("a", "a"), label = c("x", "x"))
#' try(assert_atlas_core(bad, "mine"))
#'
#' @seealso [ggseg_atlas()], [atlas_types()], [core_contract]
#' @export
assert_atlas_core <- function(core, atlas = NA_character_) {
  if (!is.data.frame(core)) {
    cli::cli_abort("{.arg core} must be a data.frame.")
  }

  missing_core <- setdiff(c("region", "label"), names(core))
  if (length(missing_core) > 0) {
    cli::cli_abort(
      "{.arg core} must contain columns: {.field {missing_core}}."
    )
  }

  validate_core_display(core, atlas)
  validate_core_hemi(core, atlas)
  validate_core_label_unique(core, atlas)
  validate_core_context(core, atlas)

  invisible(NULL)
}


#' Structurally revalidate an atlas, without signalling
#'
#' Reports only whether the `ggseg_atlas()` constructor accepts the parts of
#' `x`. Every class predicate (`is_ggseg_atlas()` and friends) goes through
#' here, and renderers call those predicates in their control flow, so this
#' must stay silent and must keep returning a bare logical: the constructor's
#' schema nudges are for the atlas author at build time, not for the user of a
#' published atlas. `assert_ggseg_atlas()` is the signalling counterpart.
#' @keywords internal
#' @noRd
validate_ggseg_atlas <- function(x) {
  is.null(atlas_structure_defect(x))
}


#' The constructor error an atlas's parts raise, or `NULL`
#'
#' Re-runs the `ggseg_atlas()` constructor on the parts of `x` and returns the
#' condition it threw, so a caller can either reduce it to a logical
#' (`validate_ggseg_atlas()`) or re-raise it as the parent of its own error
#' (`assert_ggseg_atlas()`). Messages and warnings are muffled either way;
#' only an error distinguishes a structurally invalid atlas.
#' @keywords internal
#' @noRd
atlas_structure_defect <- function(x) {
  rlang::try_fetch(
    suppressMessages(suppressWarnings({
      ggseg_atlas(
        atlas = atlas_slot(x, "atlas"),
        type = atlas_slot(x, "type"),
        core = atlas_slot(x, "core"),
        data = atlas_slot(x, "data"),
        palette = atlas_slot(x, "palette"),
        provenance = atlas_slot(x, "provenance"),
        space = attr(x, "space", exact = TRUE)
      )
      NULL
    })),
    error = function(cnd) cnd
  )
}


#' Resolve an atlas's 2D geometry to a non-empty sf data frame
#'
#' Used by `as.data.frame.ggseg_atlas()`. Aborts when there is no 2D geometry
#' (or it is empty) and requires sf.
#' @noRd
#' @keywords internal
as_sf_for_data_frame <- function(x) {
  geom <- if (inherits(atlas_slot(x, "data"), "ggseg_atlas_data")) {
    geom_from_data(atlas_slot(x, "data"))
  } else {
    NULL
  }
  has_2d_slot <- !is.null(geom) ||
    inherits(atlas_slot(x, "data"), "sf") ||
    inherits(atlas_slot(x, "data"), "data.frame")
  if (!has_2d_slot) {
    cli::cli_abort("Cannot convert ggseg_atlas to data.frame: no 2D geometry.")
  }
  # The geom slot is an sf-class frame in both representations.
  sf_data <- if (!is.null(geom)) {
    if (inherits(geom, "brain_polygons")) polygons_to_sf(geom) else geom
  } else {
    require_sf("as.data.frame.ggseg_atlas()")
    sf::st_as_sf(atlas_slot(x, "data"))
  }

  if (nrow(sf_data) == 0) {
    cli::cli_abort("Cannot convert ggseg_atlas to data.frame: no 2D geometry.")
  }
  sf_data
}


#' Merge atlas `core` metadata into the sf geometry by label
#'
#' Returns the sf data unchanged when `core` is `NULL`. Preserves an sf-side
#' `hemi` column to fill gaps left by the join.
#' @noRd
#' @keywords internal
merge_core_into_sf <- function(sf_data, core) {
  if (is.null(core)) {
    return(sf_data)
  }
  has_sf_hemi <- "hemi" %in% names(sf_data)
  if (has_sf_hemi) {
    sf_data$.sf_hemi <- sf_data$hemi
  }
  core_cols <- c("hemi", "region")
  if (any(core_cols %in% names(sf_data))) {
    sf_data[core_cols] <- NULL
  }
  result <- merge(sf_data, core, by = "label", all.x = TRUE)
  if (has_sf_hemi) {
    missing <- is.na(result$hemi) & !is.na(result$.sf_hemi)
    if (any(missing)) {
      result$hemi[missing] <- result$.sf_hemi[missing]
    }
    result$.sf_hemi <- NULL
  }
  result
}


#' Infer missing hemispheres from `lh`/`rh` label prefixes (cortical atlases)
#'
#' Rows whose hemisphere cannot be determined are dropped.
#' @noRd
#' @keywords internal
infer_cortical_hemi <- function(result) {
  if (!"hemi" %in% names(result)) {
    result$hemi <- NA_character_
  }
  missing_hemi <- is.na(result$hemi)
  if (any(missing_hemi)) {
    result$hemi[missing_hemi] <- hemi_from_label(
      result$label[missing_hemi],
      default = NA_character_
    )
  }
  still_missing <- is.na(result$hemi)
  if (any(still_missing)) {
    result <- result[!still_missing, , drop = FALSE]
  }
  result
}

#' Resolve per-label fill colours for plotting
#'
#' Palette entries win where present and non-NA; labels with no palette entry
#' (or an `NA` entry) fall back to grey. With no palette at all, qualitative
#' `hcl()` colours are generated across the label set. Pure and deterministic
#' so the colour logic can be tested without a graphics device.
#'
#' Contextual geometry is always grey. A label absent from `core` is anatomical
#' backdrop -- the cortical outline a slice is drawn over -- rather than a
#' region of the atlas, and that is a property of the geometry, not of the
#' palette. Atlas creation returns no palette when it was given no colours, so
#' without this the generated colours would be spread across the backdrop too
#' and it would compete with the regions it sits behind. The generated branch
#' additionally greys the backdrop names the pipelines reserve (`cortex_*`,
#' `unknown`), which some atlases keep inside `core`.
#'
#' @param labels Character vector of region labels (deduplicated internally).
#' @param palette Optional named character vector of colours keyed by label.
#' @param core The atlas's `core` data.frame, which says which labels are
#'   parcels. See `is_context_label()`.
#' @return Named character vector of colours, one per unique label.
#' @noRd
#' @keywords internal
resolve_fill_colors <- function(labels, palette = NULL, core) {
  labels <- unique(labels)
  is_context <- is_context_label(labels, core)

  if (!is.null(palette)) {
    vals <- palette[labels]
    matched <- !is.na(vals) & !is_context
    return(stats::setNames(
      ifelse(matched, vals, context_fill_colour),
      labels
    ))
  }

  fallback_palette(labels, core)
}

#' Draw a single atlas polygon piece on the current device
#'
#' One contiguous region piece, keyed by label × view × group. A piece with a
#' single ring is drawn with [graphics::polygon()]; a piece with holes (multiple
#' `subgroup` rings) is drawn with [graphics::polypath()] using NA-separated
#' rings and the even-odd rule. `dots` overrides the styling defaults so callers
#' can pass e.g. `lwd` or `border` through `plot()`.
#' @noRd
#' @keywords internal
draw_piece <- function(piece, col, dots = list()) {
  rings <- sort(unique(piece$subgroup))
  defaults <- list(col = col, border = "white", lwd = 0.3)

  if (length(rings) == 1L) {
    do.call(
      polygon,
      c(
        list(x = piece$x, y = piece$y),
        utils::modifyList(defaults, dots)
      )
    )
    return(invisible())
  }

  rings_xy <- split(piece[c("x", "y")], piece$subgroup)[as.character(rings)]
  xs <- unlist(
    lapply(rings_xy, function(r) c(r$x, NA_real_)),
    use.names = FALSE
  )
  ys <- unlist(
    lapply(rings_xy, function(r) c(r$y, NA_real_)),
    use.names = FALSE
  )
  do.call(
    polypath,
    c(
      list(x = xs[-length(xs)], y = ys[-length(ys)]),
      utils::modifyList(c(defaults, list(rule = "evenodd")), dots)
    )
  )
  invisible()
}

#' Identify the drawable pieces of a polygon table
#'
#' A piece is one contiguous polygon: a region's rings for a single view. The
#' `view` component keeps a region's per-view instances from being joined.
#' Panel assignment works at this granularity so a piece is never split across
#' two panels.
#' @noRd
#' @keywords internal
piece_keys <- function(flat) {
  paste(flat$label, flat$view, flat$group, sep = "\r")
}

#' Resolve a hemisphere for each polygon row
#'
#' Reads `hemi` from the atlas core, falling back to the `lh_`/`rh_` label
#' prefix for contextual regions that are drawn but hold no core entry. `NA`
#' where neither resolves.
#' @noRd
#' @keywords internal
resolve_plot_hemi <- function(label, core) {
  out <- rep(NA_character_, length(label))
  if (!is.null(core) && all(c("label", "hemi") %in% names(core))) {
    out <- as.character(core$hemi[match(label, core$label)])
  }
  unresolved <- is.na(out)
  out[unresolved] <- hemi_from_label(label[unresolved], default = NA_character_)
  out
}

#' Partition one view's rows into left and right hemisphere panels
#'
#' Hemisphere is the boundary these panels are meant to follow, so it is
#' preferred over the coordinate-gap heuristic, whose threshold is measured
#' against the width of the whole view and so drifts between atlases that look
#' alike. Returns `NULL` — leaving the caller on the gap heuristic — unless the
#' view divides unambiguously: both hemispheres present, their x extents
#' disjoint, and every remaining piece (midline structures, contextual
#' silhouettes) falling wholly inside one of them. Anything spanning the divide
#' blocks the split, so no piece is ever clipped out of both panels. Panel 1 is
#' the leftmost hemisphere on screen, matching the ordering [gap_groups()]
#' produces.
#' @noRd
#' @keywords internal
hemi_cells <- function(hemi, x, piece) {
  side <- ifelse(hemi %in% c("left", "right"), hemi, NA_character_)
  is_left <- !is.na(side) & side == "left"
  is_right <- !is.na(side) & side == "right"
  if (!any(is_left) || !any(is_right)) {
    return(NULL)
  }

  left <- range(x[is_left])
  right <- range(x[is_right])
  if (left[[1L]] <= right[[2L]] && right[[1L]] <= left[[2L]]) {
    return(NULL)
  }

  keys <- unique(piece)
  rows_of <- split(seq_along(x), factor(piece, levels = keys))
  piece_side <- vapply(
    rows_of,
    function(ix) {
      lateral <- unique(side[ix])
      lateral <- lateral[!is.na(lateral)]
      if (length(lateral) == 1L) {
        return(lateral)
      }
      contained_in(range(x[ix]), left, right)
    },
    character(1L)
  )

  if (anyNA(piece_side)) {
    return(NULL)
  }

  leftmost <- if (left[[1L]] < right[[1L]]) "left" else "right"
  unname(ifelse(piece_side[match(piece, keys)] == leftmost, 1L, 2L))
}

#' Name the hemisphere extent that wholly contains a span
#'
#' `NA` when the span straddles the divide or sits in the gap between the two,
#' which is the signal that a hemisphere split would orphan the piece.
#' @noRd
#' @keywords internal
contained_in <- function(span, left, right) {
  if (span[[1L]] >= left[[1L]] && span[[2L]] <= left[[2L]]) {
    return("left")
  }
  if (span[[1L]] >= right[[1L]] && span[[2L]] <= right[[2L]]) {
    return("right")
  }
  NA_character_
}

#' Partition coordinates into groups separated by empty gaps along one axis
#'
#' Returns a contiguous integer group id per element. A break is placed wherever
#' the sorted values jump by more than `gap_frac` of the total span — i.e. an
#' empty band wider than that fraction. Order of the input is preserved.
#' @noRd
#' @keywords internal
gap_groups <- function(values, gap_frac) {
  span <- diff(range(values))
  if (span == 0) {
    return(rep(1L, length(values)))
  }
  o <- order(values)
  breaks <- cumsum(c(0L, diff(values[o]) > gap_frac * span))
  out <- integer(length(values))
  out[o] <- breaks + 1L
  out
}

#' Subdivide an existing grouping by gaps along one axis
#'
#' Splits each current group further wherever `values` has an empty band, and
#' renumbers the result to contiguous ids. Order is preserved.
#' @noRd
#' @keywords internal
refine_by_gaps <- function(cell, values, gap_frac) {
  refined <- integer(length(cell))
  next_id <- 0L
  for (cid in unique(cell)) {
    within <- which(cell == cid)
    sub <- gap_groups(values[within], gap_frac)
    refined[within] <- sub + next_id
    next_id <- next_id + max(sub)
  }
  refined
}

#' Assign each row to a display cell
#'
#' The atlas views are pre-positioned in one coordinate space, but a surface
#' atlas still splits into spatially separate pieces within a view (e.g. the
#' left and right hemispheres, drawn apart with empty space between). Each view
#' is divided by hemisphere where `hemi` makes the division unambiguous, since
#' that is the boundary the panels are meant to follow; views it cannot resolve
#' fall back to gap-splitting along x then y. Returns a cell id per row, with
#' order preserved.
#'
#' @param flat Unnested polygon table with `view`, `x`, `y` columns.
#' @param hemi Optional hemisphere per row, from [resolve_plot_hemi()].
#' @param gap_frac Gap threshold for the fallback heuristic, as a fraction of
#'   the view's total span.
#' @noRd
#' @keywords internal
plot_cells <- function(flat, hemi = NULL, gap_frac = 0.12) {
  ids <- integer(nrow(flat))
  pieces <- piece_keys(flat)
  base <- 0L
  for (v in unique(flat$view)) {
    ix <- which(flat$view == v)
    cell <- NULL
    if (!is.null(hemi)) {
      cell <- hemi_cells(hemi[ix], flat$x[ix], pieces[ix])
    }
    if (is.null(cell)) {
      cell <- rep(1L, length(ix))
      for (axis in c("x", "y")) {
        cell <- refine_by_gaps(cell, flat[[axis]][ix], gap_frac)
      }
    }
    ids[ix] <- cell + base
    base <- base + max(cell)
  }
  ids
}

#' Validate constructor inputs for [ggseg_atlas()]
#'

#' Checks `atlas`, `core`, and `data` for type, required columns, and the
#' expected `ggseg_data_*`/`brain_data_*` class for `type`. Aborts on the first
#' violation; returns invisibly when all checks pass.
#' @noRd
#' @keywords internal
validate_ggseg_atlas_inputs <- function(atlas, core, data, type) {
  if (length(atlas) != 1 || !is.character(atlas)) {
    cli::cli_abort(
      "{.arg atlas} must be a single character string, not {length(atlas)}."
    )
  }

  assert_atlas_core(core, atlas)

  if (
    !inherits(data, "ggseg_atlas_data") &&
      !inherits(data, "brain_atlas_data")
  ) {
    cli::cli_abort(c(
      "{.arg data} must be a {.cls ggseg_atlas_data} object.",
      "i" = "Use {.fn ggseg_data_cortical}, {.fn ggseg_data_subcortical},
      {.fn ggseg_data_tract}, {.fn ggseg_data_cerebellar},
      {.fn ggseg_data_white_matter}, or {.fn ggseg_data_hippocampal}."
    ))
  }

  expected_new <- paste0("ggseg_data_", type)
  expected_old <- paste0("brain_data_", type)
  if (!inherits(data, expected_new) && !inherits(data, expected_old)) {
    cli::cli_abort(c(
      "Atlas type {.val {type}} requires {.cls {expected_new}}.",
      "x" = "Got {.cls {class(data)[1]}}."
    ))
  }

  invisible()
}

#' Repair a legacy spelling of an atlas `type`
#'
#' `wm` was renamed `white_matter` in 0.1.0: the abbreviation reads as jargon
#' next to `tract`, and the distinction a reader most needs to make is exactly
#' the one `wm` hides. No published atlas carried the old spelling -- all 109
#' objects were read to check -- so this exists for a build in progress and
#' for anyone who wrote the string by hand.
#' @noRd
migrate_atlas_type <- function(type) {
  if (!identical(as.character(type), "wm")) {
    return(type)
  }
  lifecycle::deprecate_warn(
    "0.1.0",
    I('`type = "wm"`'),
    I('`type = "white_matter"`')
  )
  "white_matter"
}


#' Abort when `core$label` is not unique
#'
#' `label` is the key the palette and every geometry slot are joined on, so a
#' duplicated label fans one geometry row into several: the same parcel is
#' drawn more than once, which in 3D also breaks semi-transparent compositing.
#' The bundled `aseg` carried such alias rows (`Thalamus` / `Thalamus Proper`)
#' until 0.1.0, and 18 of its 47 meshes were exact duplicates as a result.
#'
#' This is a schema violation rather than schema incompleteness, so it aborts
#' from the constructor, where the atlas author stands and can fix the table.
#' Read paths stay forgiving: legacy conversion collapses alias rows (see
#' `dedupe_legacy_core_labels()`) and ggseg3d de-duplicates defensively at
#' render time, so already-published atlases keep loading and drawing.
#' @noRd
#' @keywords internal
validate_core_label_unique <- function(core, atlas) {
  dupes <- unique(core$label[duplicated(core$label)]) # nolint
  if (length(dupes) == 0) {
    return(invisible())
  }
  cli::cli_abort(
    c(
      "{.arg core$label} must be unique in {.val {atlas}}.",
      "x" = "Duplicated: {.val {dupes}}.",
      "i" = "{.field label} is the key the palette and geometry join on, so a
             duplicate draws the same region more than once.",
      "i" = "Keep one row per {.field label} and move any alias name into
             {.field display}."
    ),
    class = "ggseg.formats_duplicate_labels"
  )
}


#' Collapse duplicated `core$label` rows on a legacy conversion path
#'
#' The constructor rejects duplicated labels, but the legacy atlases
#' [convert_legacy_brain_atlas()] and [as_ggseg_atlas()] exist to migrate are
#' exactly the ones that carry alias rows. Keeping the first row per `label`
#' and warning lets the migration finish with a schema-valid atlas instead of
#' aborting on data the caller cannot edit.
#' @noRd
#' @keywords internal
dedupe_legacy_core_labels <- function(core, atlas = NA_character_) {
  if (is.null(core) || !is.data.frame(core) || !"label" %in% names(core)) {
    return(core)
  }
  dupes <- unique(core$label[duplicated(core$label)]) # nolint
  if (length(dupes) == 0) {
    return(core)
  }
  cli::cli_warn(
    c(
      "Collapsed {length(dupes)} duplicated {.field label} row{?s} while
       converting {.val {atlas}}: {.val {dupes}}.",
      "i" = "The first row of each duplicated {.field label} is kept."
    ),
    class = "ggseg.formats_collapsed_duplicate_labels"
  )
  core[!duplicated(core$label), , drop = FALSE]
}


#' Enforce the `hemi` vocabulary of `core`
#'
#' Unlike `region` and `display`, which are curated per atlas and mean
#' whatever that parcellation needs them to mean, `hemi` answers one question
#' with a closed set of answers. Consumers filter and facet on it, so a fifth
#' spelling is not a stylistic choice but a row that silently disappears from
#' `hemi == "left"`. `NA` is allowed, for structures to which a side does not
#' apply.
#' @noRd
#' @keywords internal
validate_core_hemi <- function(core, atlas) {
  if (!"hemi" %in% names(core)) {
    return(invisible())
  }

  allowed <- atlas_hemis()
  present <- unique(as.character(core$hemi[!is.na(core$hemi)]))
  unexpected <- setdiff(present, allowed)
  if (length(unexpected) == 0) {
    return(invisible())
  }

  cli::cli_abort(
    c(
      "{.arg core$hemi} must be one of {.val {allowed}}, or {.val {NA}}.",
      "x" = "Unexpected in {.val {atlas}}: {.val {unexpected}}.",
      "i" = "{.field hemi} is filtered and facetted on, so an unrecognised
             value drops those rows instead of erroring.",
      "i" = "A finer distinction than side belongs in a column of its own."
    ),
    class = "ggseg.formats_invalid_hemi"
  )
}


#' Enforce the `display` column of `core`
#'
#' `display` holds the curated long-form display name and is part of the `core`
#' schema. It arrived after roughly twenty atlas packages had already been
#' published against the schema without it, so a hard requirement would break
#' every one of them on load. The policy is therefore: required and strictly
#' validated when present -- a malformed `display` is an error, because a
#' half-filled column is worse than none -- and, when absent, a message once per
#' atlas per session. Only the atlas author can add the column, so the signal is
#' raised on construction, where an author stands, and muffled by
#' `validate_ggseg_atlas()`, which every class predicate and renderer reaches.
#' @noRd
#' @keywords internal
validate_core_display <- function(core, atlas) {
  if (!"display" %in% names(core)) {
    rlang::inform(
      cli::format_message(c(
        "i" = "{.arg core} has no {.field display} column.",
        "i" = "{.field display} holds the long-form display name and is part
               of the {.arg core} schema; add it when rebuilding
               {.val {atlas}}.",
        "i" = "See {.fn atlas_display}."
      )),
      class = "ggseg.formats_missing_display",
      .frequency = "once",
      .frequency_id = paste0("ggseg.formats-core-display-", atlas)
    )
    return(invisible())
  }

  if (!is.character(core$display)) {
    cli::cli_abort(
      "{.arg core$display} must be a character vector, not
       {.cls {class(core$display)[1]}}."
    )
  }

  invisible()
}


#' Backdrop names the pipelines reserve for contextual geometry
#'
#' Matched case-insensitively, with or without a hemisphere prefix. This is the
#' only place in the package that looks at a label's name, and it is a
#' build-time lint rather than a drawing rule -- see `is_context_label()` for
#' why a name can never decide what is backdrop.
#' @noRd
#' @keywords internal
reserved_context_names <- function() {
  paste0(
    "^(lh|rh)[_-](unknown|background|medial[_-]?wall)$",
    "|^(unknown|background|medial[_-]?wall)$",
    "|^cortex([_-]|$)"
  )
}


#' Nudge an atlas author whose `core` carries contextual geometry
#'
#' `core` is the list of parcels, and `is_context_label()` reads it as exactly
#' that: a label with geometry but no `core` row is backdrop. An atlas defeats
#' that rule only by putting backdrop inside `core`, where it is then coloured
#' and ordered as a parcel. Two shapes give it away -- a row with no `region`,
#' which says the atlas itself declines to call it a parcel, and a row whose
#' label is one of the names the pipelines reserve for backdrop.
#'
#' The fix belongs to the atlas, not to the code reading it: keep the backdrop
#' geometry and drop its `core` row, which is what the four atlases in this
#' package do. Raised on construction, where an atlas author stands, and
#' muffled by `validate_ggseg_atlas()` so a published atlas never nags its
#' users.
#' @noRd
#' @keywords internal
validate_core_context <- function(core, atlas) {
  no_region <- if ("region" %in% names(core)) {
    core$label[is.na(core$region)]
  } else {
    character(0)
  }
  reserved <- core$label[
    grepl(reserved_context_names(), core$label, ignore.case = TRUE)
  ]
  offenders <- unique(c(no_region, reserved))
  offenders <- offenders[!is.na(offenders)]
  if (length(offenders) == 0) {
    return(invisible())
  }

  rlang::inform(
    cli::format_message(c(
      "i" = "{.arg core} of {.val {atlas}} holds {length(offenders)} row{?s}
             of what looks like contextual geometry rather than a parcel:
             {.val {offenders}}.",
      "i" = "{.field core} is the list of parcels, so backdrop in it is
             coloured and ordered as a parcel.",
      "i" = "Keep the geometry and drop the {.field core} row when rebuilding
             {.val {atlas}}, as {.fn dk} and {.fn aseg} do."
    )),
    class = "ggseg.formats_core_context",
    .frequency = "once",
    .frequency_id = paste0("ggseg.formats-core-context-", atlas)
  )

  invisible()
}


#' Print the header and summary block for a ggseg atlas
#'
#' Emits the title, type, region count, hemispheres, and (when 2D geometry is
#' present) the available views. Side-effecting; returns invisibly.
#' @noRd
#' @keywords internal
print_atlas_summary <- function(x, has_sf) {
  n_regions <- length(stats::na.omit(unique(atlas_slot(x, "core")$region))) # nolint
  hemis <- paste0(unique(atlas_slot(x, "core")$hemi), collapse = ", ") # nolint

  name <- atlas_slot(x, "atlas") # nolint: object_usage_linter.
  cli::cli_h1("{name} ggseg atlas")

  type <- atlas_slot(x, "type") # nolint: object_usage_linter.
  cli::cli_text("{.strong Type: {type}}")
  cli::cli_text("{.strong Regions:} {n_regions}")
  cli::cli_text("{.strong Hemispheres:} {hemis}")

  if (has_sf) {
    views <- paste0(atlas_views(x), collapse = ", ") # nolint
    cli::cli_text("{.strong Views:} {views}")
  }

  invisible()
}

#' Print the palette and rendering-support block for a ggseg atlas
#'
#' Emits palette presence plus ggseg (2D) and ggseg3d (3D) rendering status,
#' noting which 3D geometry slot is available. Side-effecting; returns
#' invisibly.
#' @noRd
#' @keywords internal
print_atlas_rendering <- function(x, data, has_sf, has_3d) {
  # nolint next: object_usage_linter.
  has_palette <- !is.null(atlas_slot(x, "palette"))

  check <- function(val) {
    if (val) {
      cli::col_green(cli::symbol$tick)
    } else {
      cli::col_red(cli::symbol$cross)
    }
  }

  cli::cli_text("{.strong Palette:} {check(has_palette)}")

  # nolint start: object_usage_linter
  render_3d <- if (!is.null(atlas_slot(data, "centerlines"))) {
    # nolint end
    "centerlines"
  } else if (!is.null(atlas_slot(data, "meshes"))) {
    "meshes"
  } else if (!is.null(atlas_slot(data, "vertices"))) {
    "vertices"
  } else {
    "none"
  }
  ggseg_status <- check(has_sf) # nolint: object_usage_linter.
  ggseg3d_status <- check(has_3d) # nolint: object_usage_linter.
  cli::cli_text("{.strong Rendering:} {ggseg_status} ggseg")
  cli::cli_text("             {ggseg3d_status} ggseg3d ({render_3d})")

  invisible()
}


#' Low-level constructor for the atlas class
#'
#' The bare object, with no checking: the `new_*()` half of the
#' constructor/helper/validator trio, where `ggseg_atlas()` is the helper that
#' validates its inputs and `validate_ggseg_atlas()` / `assert_ggseg_atlas()`
#' are the validators. Until now the class had no such function and
#' `ggseg_atlas()` served as both, which left no cheap way to assemble an
#' object already known to be valid -- so four functions did it by hand
#' instead.
#'
#' This is the only place the object is built. `ggseg_atlas()` validates and
#' then calls it; the reshaping verbs call it directly, because they are
#' rebuilding an object that was already valid and only its slots have moved.
#'
#' Those four assembled it independently, with the five slots and the class
#' vector written out four times. Adding `provenance` to `ggseg_atlas()`
#' therefore left all four silently dropping it, and because they called
#' `structure()` rather than `ggseg_atlas()`, auditing the constructor's call
#' sites could not find them -- `atlas_view_gather()` runs on nearly every
#' built atlas and discarded the record on all of them. One constructor means
#' the next slot added cannot go missing the same way.
#'
#' `provenance` is appended only when present, so an atlas without a build
#' record keeps exactly five slots and stays `identical()` to one built before
#' provenance existed.
#' @noRd
new_ggseg_atlas <- function(
  atlas,
  type,
  palette,
  core,
  data,
  provenance = NULL,
  space = NULL
) {
  out <- atlas_class_for_type(type)(
    atlas = atlas,
    core = core,
    data = data,
    palette = palette,
    provenance = provenance,
    space = space,
    schema = atlas_schema_version()
  )
  # S7 runs the validator under the parent while a two-level subclass
  # is still being built.
  out <- S7::validate(out)
  tag_legacy_atlas_classes(out)
}


#' @importFrom stats na.omit
#' @noRd
print_ggseg_atlas <- function(x, n = 10, ...) {
  data <- atlas_slot(x, "data")
  geom <- geom_from_data(data)
  has_sf <- !is.null(geom)
  has_3d <- !is.null(atlas_slot(data, "vertices")) ||
    !is.null(atlas_slot(data, "meshes")) ||
    !is.null(atlas_slot(data, "centerlines"))

  print_atlas_summary(x, has_sf)
  print_atlas_rendering(x, data, has_sf, has_3d)

  cli::cli_rule()

  print_data_head(atlas_slot(x, "core"), n)

  invisible(x)
}


#' @noRd
as_list_ggseg_atlas <- function(x, ...) {
  out <- list(
    atlas = atlas_slot(x, "atlas"),
    type = atlas_slot(x, "type"),
    palette = atlas_slot(x, "palette"),
    core = atlas_slot(x, "core"),
    data = atlas_slot(x, "data")
  )
  # The only list view left once `$`, `[[` and unclass() are gone.
  provenance <- atlas_slot(x, "provenance")
  if (!is.null(provenance)) {
    out$provenance <- provenance
  }
  out
}


#' @noRd
as_data_frame_ggseg_atlas <- function(x, ...) {
  sf_data <- as_sf_for_data_frame(x)

  # merge(), cbind() and `[` each strip a different part of the sf
  # representation, so geometry travels out of band.
  sf_column <- attr(sf_data, "sf_column")
  if (is.null(sf_column)) {
    sf_column <- "geometry"
  }
  geometry <- sf_data[[sf_column]]

  result <- sf_data
  result[[sf_column]] <- NULL
  class(result) <- "data.frame"
  result$.ggseg_row <- seq_len(nrow(result))

  result <- merge_core_into_sf(result, atlas_slot(x, "core"))

  if (atlas_slot(x, "type") == "cortical") {
    result <- infer_cortical_hemi(result)
  }

  # merge.sf moves the geometry column to the end.
  geom_pos <- ncol(result) - 1L

  result$atlas <- atlas_slot(x, "atlas")
  result$type <- atlas_slot(x, "type")

  if (!is.null(atlas_slot(x, "palette"))) {
    result$colour <- unname(atlas_slot(x, "palette")[result$label])
  }

  result <- draw_context_first(result, atlas_slot(x, "core"))

  geometry <- reorder_sfc(geometry, result$.ggseg_row)
  result$.ggseg_row <- NULL
  rownames(result) <- NULL
  attach_sfc(result, geometry, sf_column, after = geom_pos)
}


#' @importFrom graphics mtext par plot.new plot.window polygon polypath
#' @noRd
plot_ggseg_atlas <- function(x, ...) {
  flat <- polygons_unnest(atlas_polygons(x))
  flat <- draw_context_first(flat, atlas_slot(x, "core"))
  fill_colors <- resolve_fill_colors(
    flat$label,
    atlas_plot_palette(x),
    core = atlas_slot(x, "core")
  )
  dots <- list(...)

  # One panel per separate piece, in a near-square grid.
  cell <- plot_cells(flat, resolve_plot_hemi(flat$label, atlas_slot(x, "core")))
  cells <- order_cells_spatially(cell, flat$x)
  ncol <- ceiling(sqrt(length(cells)))
  nrow <- ceiling(length(cells) / ncol)
  cell_tables <- split(flat, cell)

  old_par <- par(
    mfrow = c(nrow, ncol),
    mar = c(0.3, 0.3, 0.3, 0.3),
    oma = c(0, 0, 2, 0)
  )
  on.exit(par(old_par), add = TRUE)

  for (ci in cells) {
    cf <- cell_tables[[as.character(ci)]]
    plot.new()
    plot.window(
      xlim = range(cf$x, na.rm = TRUE),
      ylim = range(cf$y, na.rm = TRUE),
      asp = 1
    )
    # Levels follow first appearance, not alphabetical order.
    piece_id <- piece_keys(cf)
    pieces <- split(cf, factor(piece_id, levels = unique(piece_id)))
    invisible(lapply(pieces, function(piece) {
      draw_piece(piece, fill_colors[[piece$label[[1L]]]], dots)
    }))
  }

  mtext(
    paste(atlas_slot(x, "atlas"), atlas_slot(x, "type"), "atlas"),
    outer = TRUE,
    cex = 1,
    line = 0.5
  )

  invisible(x)
}


#' Order plot panels by their left-to-right position
#'
#' Panel ids come from [plot_cells()], which numbers cells in the order views
#' are encountered in the row table. For `brain_polygons` those rows are nested
#' by `label`, so encounter order depends on which views the first label happens
#' to carry -- it neither follows the atlas layout nor is stable. Ordering by
#' each cell's leftmost x makes the panels read in the order the views are
#' actually laid out, so [atlas_view_reorder()] is honoured.
#' @noRd
#' @keywords internal
order_cells_spatially <- function(cell, x) {
  cells <- unique(cell)
  left <- vapply(
    cells,
    function(ci) min(x[cell == ci], na.rm = TRUE),
    numeric(1)
  )
  cells[order(left, cells)]
}


#' Abort because an object is not a ggseg atlas
#'
#' The single site for the ecosystem's most repeated error. Raises
#' `ggseg.formats_not_atlas` so callers can catch it, and names the
#' conversion the caller needs.
#'
#' @noRd
abort_not_ggseg_atlas <- function(
  x,
  arg = "atlas",
  call = rlang::caller_env(),
  parent = NULL
) {
  cli::cli_abort(
    c(
      "{.arg {arg}} must be a {.cls ggseg_atlas}, not {.cls {class(x)[1]}}.",
      i = "Convert it with {.fn as_ggseg_atlas}."
    ),
    class = "ggseg.formats_not_atlas",
    parent = parent,
    call = call
  )
}


#' Does this atlas type declare itself a flatmap?
#'
#' Read from the class registered for the type now, not from the class frozen
#' into the object: an atlas serialised before a parent was added keeps the
#' hierarchy it was built with, and answering from it would call a published
#' flatmap something else.
#' @noRd
type_is_flatmap <- function(type) {
  cls <- atlas_class_for_type(type)
  while (inherits(cls, "S7_class")) {
    if (identical(cls@name, "flatmap_atlas")) {
      return(TRUE)
    }
    cls <- cls@parent
  }
  FALSE
}
