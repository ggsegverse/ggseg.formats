# Pure-R polygon view operations ----

#' Determine the left-to-right ordering of view groups for repositioning
#'
#' When `group_order` is supplied (e.g. by reorder) it wins, filtered to the
#' groups actually present. Otherwise groups are ordered by their current
#' centroid x (ties broken by group name), which depends only on coordinates —
#' not on row order — so sf and `brain_polygons` inputs pack identically.
#'
#' @param group_key Per-row group assignment (view, or hemi+view).
#' @param group_order Optional explicit ordering, or NULL.
#' @param centroid_x Function mapping a group value to its centroid x.
#' @return Character vector of group values in left-to-right order.
#' @noRd
#' @keywords internal
order_view_groups <- function(group_key, group_order, centroid_x) {
  if (!is.null(group_order)) {
    return(group_order[group_order %in% group_key])
  }
  uniq <- unique(group_key)
  cx <- vapply(uniq, centroid_x, numeric(1))
  uniq[order(cx, uniq)]
}


#' Unnest a brain_polygons to its flat coordinate table
#' @noRd
#' @keywords internal
polygons_unnest <- function(polygons) {
  df_unnest(as_tbl(polygons), "geometry")
}


#' Re-nest a flat coordinate table back into brain_polygons
#'
#' Puts the canonical columns first, keeps any extra columns, and nests by
#' `label`. Returns NULL for an empty table so callers can treat "all geometry
#' removed" as no 2D data.
#' @noRd
#' @keywords internal
polygons_renest <- function(flat) {
  if (is.null(flat) || nrow(flat) == 0) {
    return(NULL)
  }
  canonical <- c("label", "view", polygon_coord_columns())
  flat <- flat[, unique(c(canonical, names(flat))), drop = FALSE]
  out <- df_nest(as_tbl(flat), "label", "geometry")
  structure(out, class = unique(c("brain_polygons", class(out))))
}


#' Narrow a drop mask to the labels a prune was scoped to
#'
#' `pattern` prunes only what it matches; `exclude` prunes everything it does
#' not. One rule, used by every scope, so a prune cannot honour the scoping
#' arguments under one `scope` and ignore them under another.
#' @noRd
#' @keywords internal
scope_drop_to_labels <- function(drop, label, pattern = NULL, exclude = NULL) {
  if (is.null(pattern) && is.null(exclude)) {
    return(drop)
  }
  in_scope <- if (!is.null(pattern)) {
    grepl(pattern, label, ignore.case = TRUE)
  } else {
    !grepl(exclude, label, ignore.case = TRUE)
  }
  drop & in_scope
}


#' Keep only the given labels
#' @noRd
#' @keywords internal
polygons_keep_labels <- function(polygons, keep) {
  flat <- polygons_unnest(polygons)
  polygons_renest(flat[flat$label %in% keep, , drop = FALSE])
}


#' Drop a resolved set of labels
#' @noRd
#' @keywords internal
polygons_drop_labels <- function(polygons, drop) {
  flat <- polygons_unnest(polygons)
  polygons_renest(flat[!flat$label %in% drop, , drop = FALSE])
}


#' Drop labels matching a regex pattern
#' @noRd
#' @keywords internal
polygons_drop_pattern <- function(
  polygons,
  pattern,
  ignore.case = TRUE # nolint: object_name_linter.
) {
  flat <- polygons_unnest(polygons)
  drop <- grepl(pattern, flat$label, ignore.case = ignore.case)
  polygons_renest(flat[!drop, , drop = FALSE])
}


#' Filter geometry to a resolved set of view names (keep or remove them)
#' @noRd
#' @keywords internal
polygons_filter_view <- function(polygons, views, keep) {
  flat <- polygons_unnest(polygons)
  match <- flat$view %in% views
  polygons_renest(flat[if (keep) match else !match, , drop = FALSE])
}


#' Remove geometry for a set of labels, optionally scoped to resolved views
#' @noRd
#' @keywords internal
polygons_remove_region <- function(polygons, drop_labels, views = NULL) {
  flat <- polygons_unnest(polygons)
  is_match <- flat$label %in% drop_labels
  if (!is.null(views)) {
    is_match <- is_match & flat$view %in% views
  }
  polygons_renest(flat[!is_match, , drop = FALSE])
}


#' Whether any geometry row's label matches a pattern
#'
#' Geometry carries labels core does not -- the context outlines a pipeline
#' draws behind the regions -- so "nothing matched" has to consult both.
#' @noRd
#' @keywords internal
geom_matches_pattern <- function(
  geom,
  pattern,
  ignore.case = TRUE # nolint: object_name_linter.
) {
  if (is.null(geom)) {
    return(FALSE)
  }
  labels <- if (inherits(geom, "brain_polygons")) {
    polygons_unnest(geom)$label
  } else {
    geom$label
  }
  any(grepl(pattern, labels, ignore.case = ignore.case))
}


#' Drop a resolved set of labels from either geometry representation
#'
#' The label-keyed counterpart to [geom_drop_pattern()], for the callers that
#' have already resolved a pattern to the labels it selected.
#' @noRd
#' @keywords internal
geom_drop_labels <- function(geom, drop) {
  if (is.null(geom)) {
    return(NULL)
  }
  if (inherits(geom, "brain_polygons")) {
    return(polygons_drop_labels(geom, drop))
  }
  geom[!geom$label %in% drop, , drop = FALSE]
}


#' Drop labels matching a pattern from either geometry representation
#'
#' Class-dispatching wrapper: `brain_polygons` go through
#' `polygons_drop_pattern()` (sf-free), sf geometry is row-filtered on `label`.
#' @noRd
#' @keywords internal
geom_drop_pattern <- function(
  geom,
  pattern,
  ignore.case = TRUE # nolint: object_name_linter.
) {
  if (is.null(geom)) {
    return(NULL)
  }
  if (inherits(geom, "brain_polygons")) {
    return(polygons_drop_pattern(geom, pattern, ignore.case))
  }
  geom[!grepl(pattern, geom$label, ignore.case = ignore.case), , drop = FALSE]
}


#' Shoelace area of a single ring
#' @noRd
#' @keywords internal
polygon_ring_area <- function(x, y) {
  n <- length(x)
  if (n < 3) {
    return(0)
  }
  abs(sum(x * c(y[-1], y[1]) - c(x[-1], x[1]) * y)) / 2
}


#' Area per label x view (exterior minus holes, summed over disjoint pieces)
#'
#' Mirrors `sf::st_area()` on each MULTIPOLYGON row: within a `group` the
#' lowest `subgroup` is the exterior ring and the rest are holes.
#' @noRd
#' @keywords internal
polygon_geometry_areas <- function(flat) {
  lv <- unique(flat[, c("label", "view")])
  ring_area_of <- function(piece, ring) {
    idx <- piece$subgroup == ring
    polygon_ring_area(piece$x[idx], piece$y[idx])
  }
  piece_area <- function(piece) {
    rings <- unique(piece$subgroup)
    ext <- min(rings)
    holes <- setdiff(rings, ext)
    ring_area_of(piece, ext) -
      sum(vapply(holes, function(r) ring_area_of(piece, r), numeric(1)))
  }
  rows_by_key <- split(
    seq_len(nrow(flat)),
    df_key(flat, c("label", "view"), levels = lv)
  )
  lv$area <- as.numeric(vapply(
    rows_by_key[df_key(lv, c("label", "view"))],
    function(idx) {
      sub <- flat[idx, , drop = FALSE]
      sum(vapply(split(sub, as.character(sub$group)), piece_area, numeric(1)))
    },
    numeric(1)
  ))
  lv
}


#' Drop region geometries below an area threshold
#'
#' Contextual geometry is never removed -- a backdrop silhouette is often the
#' smallest thing on the plot and is the one piece a reader needs for
#' orientation. `is_context_label()` decides which rows those are.
#' Returns a list of the new polygons and the count of geometries removed.
#' @noRd
#' @keywords internal
polygons_remove_small <- function(
  polygons,
  min_area,
  core,
  views = NULL,
  pattern = NULL,
  exclude = NULL
) {
  flat <- polygons_unnest(polygons)
  areas <- polygon_geometry_areas(flat)

  is_small <- areas$area < min_area & !is_context_label(areas$label, core)
  if (!is.null(views)) {
    is_small <- is_small & areas$view %in% views
  }
  is_small <- scope_drop_to_labels(is_small, areas$label, pattern, exclude)
  small <- areas[is_small, c("label", "view"), drop = FALSE]

  kept <- flat[
    !df_key(flat, c("label", "view"), levels = areas) %in%
      df_key(small, c("label", "view"), levels = areas),
    ,
    drop = FALSE
  ]

  list(polygons = polygons_renest(kept), n_removed = nrow(small))
}


#' Drop disconnected pieces below an area threshold
#'
#' Unlike [polygons_remove_small()], which drops a label's whole geometry in a
#' view when its combined area is too small, this drops individual disconnected
#' pieces and keeps the rest of the region. A region's largest piece anywhere
#' in the atlas is always kept, so no region can disappear -- a speck in one
#' view goes when the same region is drawn properly in another. Holes are not
#' treated as pieces: a piece's area is its exterior ring minus its holes.
#'
#' @param polygons A `brain_polygons` table.
#' @param min_area Pieces below this area are dropped.
#' @param views Optional character vector of view name patterns to scope to.
#' @return List with the new polygons and the count of pieces removed.
#' @noRd
#' @keywords internal
polygons_remove_small_pieces <- function(
  polygons,
  min_area,
  views = NULL,
  pattern = NULL,
  exclude = NULL
) {
  flat <- polygons_unnest(polygons)
  if (nrow(flat) == 0) {
    return(list(polygons = polygons, n_removed = 0L))
  }

  cols <- c("label", "view", "group")
  pieces <- unique(flat[, cols])
  piece_key <- df_key(flat, cols, levels = pieces)
  pieces_key <- df_key(pieces, cols)
  rows_by_key <- split(seq_len(nrow(flat)), piece_key)
  areas <- vapply(
    rows_by_key[pieces_key],
    function(idx) {
      d <- flat[idx, , drop = FALSE]
      rings <- unique(d$subgroup)
      ext <- min(rings)
      ring_area <- function(r) {
        i <- d$subgroup == r
        polygon_ring_area(d$x[i], d$y[i])
      }
      ring_area(ext) - sum(vapply(setdiff(rings, ext), ring_area, numeric(1)))
    },
    numeric(1)
  )

  # Never drop a region's largest piece, so no region vanishes.
  largest <- stats::ave(
    areas,
    match(pieces$label, pieces$label),
    FUN = max
  )
  drop <- areas < min_area & areas < largest

  if (!is.null(views)) {
    drop <- drop & pieces$view %in% views
  }

  drop <- scope_drop_to_labels(drop, pieces$label, pattern, exclude)

  keep_keys <- pieces_key[!drop]
  list(
    polygons = polygons_renest(flat[piece_key %in% keep_keys, , drop = FALSE]),
    n_removed = sum(drop)
  )
}


#' Reposition view groups left-to-right on a flat coordinate table
#'
#' Pure-R equivalent of `reposition_views()`: centre each view group on the
#' origin, then lay groups out horizontally with a proportional gap.
#' `group_order` lets callers (e.g. reorder) pin the left-to-right sequence.
#' @noRd
#' @keywords internal
reposition_flat <- function(flat, type = NULL, gap = 0.15, group_order = NULL) {
  group_key <- flat$view
  if (identical(type, "cortical")) {
    hemi <- hemi_from_label(flat$label)
    group_key <- paste(hemi, flat$view)
  }

  groups <- order_view_groups(group_key, group_order, function(g) {
    idx <- group_key == g
    (min(flat$x[idx]) + max(flat$x[idx])) / 2
  })

  gk <- factor(group_key, levels = groups)

  cx <- (tapply(flat$x, gk, min) + tapply(flat$x, gk, max)) / 2
  cy <- (tapply(flat$y, gk, min) + tapply(flat$y, gk, max)) / 2
  flat$x <- flat$x - cx[gk]
  flat$y <- flat$y - cy[gk]

  widths <- tapply(flat$x, gk, function(z) diff(range(z)))
  half_widths <- tapply(flat$x, gk, function(z) max(abs(z)))
  max_height <- max(abs(flat$y))
  gap_size <- max(widths) * gap

  left_edge <- cumsum(c(0, utils::head(widths + gap_size, -1)))
  x_offset <- left_edge + half_widths
  flat$x <- flat$x + x_offset[gk]
  flat$y <- flat$y + max_height

  # Rows follow group order: consumers read view order off row order.
  flat[order(gk), , drop = FALSE]
}


#' Reposition a brain_polygons object
#' @noRd
#' @keywords internal
reposition_polygons <- function(polygons, type = NULL, gap = 0.15) {
  flat <- polygons_unnest(polygons)
  if (nrow(flat) == 0) {
    return(polygons)
  }
  polygons_renest(reposition_flat(flat, type = type, gap = gap))
}


#' Reorder view groups, then reposition
#' @noRd
#' @keywords internal
reorder_polygons <- function(polygons, order, type = NULL, gap = 0.15) {
  flat <- polygons_unnest(polygons)
  current_views <- unique(flat$view)
  order <- c(order, setdiff(current_views, order))
  order <- order[order %in% current_views]

  group_order <- view_reorder_group_order(flat, order, type)

  polygons_renest(reposition_flat(
    flat,
    type = type,
    gap = gap,
    group_order = group_order
  ))
}
