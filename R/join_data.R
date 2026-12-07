# Joining a caller's data onto an atlas ----

#' The columns to join a caller's data onto an atlas by
#'
#' @description
#' Resolves the join keys once, so every plotting package agrees on them.
#' `label` is the canonical key: it is unique within an atlas, and it is what
#' palettes are keyed on. When the caller's data carries it, it is used
#' **alone**.
#'
#' Without `label`, `region` and `hemi` are used. `region` is deliberately
#' one-to-many — in `dk()` all 35 regions name a left and a right row — so one
#' value per region reaches both hemispheres, and adding `hemi` narrows it to
#' one.
#'
#' @details
#' Taking `label` alone rather than alongside `region` matters when the two
#' disagree. Joining by both makes a row with the right `label` and a stale
#' `region` match nothing, and `dplyr::left_join()` then drops it. Since
#' `label` identifies the row by itself, the other keys can only remove
#' matches, never refine them.
#'
#' @param data The caller's data.
#' @param atlas_data Atlas rows to join onto, as
#'   [atlas_core()], [atlas_vertices()] or [atlas_meshes()] return them.
#' @param arg Name of the argument to blame in an error.
#' @param call Environment to blame in an error.
#'
#' @return Character vector of column names to join by.
#'
#' @examples
#' atlas <- atlas_core(dk())
#'
#' # label wins on its own
#' resolve_join_keys(data.frame(label = "lh_insula", p = 1), atlas)
#'
#' # without it, region and hemi
#' resolve_join_keys(data.frame(region = "insula", hemi = "left", p = 1), atlas)
#'
#' @seealso [join_atlas_data()], [brain_join_keys()]
#' @export
resolve_join_keys <- function(
  data,
  atlas_data,
  arg = "data",
  call = rlang::caller_env()
) {
  shared <- intersect(
    brain_join_keys(),
    intersect(names(data), names(atlas_data))
  )

  if (length(shared) == 0) {
    cli::cli_abort(
      c(
        "{.arg {arg}} shares no join-key column with the atlas.",
        "i" = "Join keys are {.field {brain_join_keys()}}.",
        "i" = "{.arg {arg}} has: {.field {names(data)}}"
      ),
      class = "ggseg_no_join_keys",
      call = call
    )
  }

  if ("label" %in% shared) {
    return("label")
  }
  shared
}


#' Join a caller's data onto an atlas
#'
#' @description
#' One join for the whole ecosystem, so `ggseg`, `ggseg3d` and anything else
#' plotting an atlas treat a caller's data the same way.
#'
#' Keys come from [resolve_join_keys()]. Rows of `data` that match no atlas
#' row are reported rather than dropped in silence, and a column the atlas
#' already defines keeps the atlas's values.
#'
#' @details
#' Atlases may carry richer classifications than the contract requires --
#' `dk()` has `lobe`, `aseg()` has `structure`, and an author can add their own
#' with [atlas_core_add()]. Those names (`network`, `group`, `name`) are also
#' the names a caller's own data tends to use, so a clash is ordinary rather
#' than exotic.
#'
#' When one happens the atlas keeps its column and the caller's is dropped,
#' with a warning naming it. The atlas's classification is what every other
#' argument means by that name: a plot that reads `hemi` is asking the atlas
#' which hemisphere a region is in, not the caller.
#'
#' The unmatched check is an anti-join over every key in use. Testing one key
#' passes a row whose `region` exists but whose `hemi` is wrong.
#'
#' @inheritParams resolve_join_keys
#' @param keys Columns to join by. Resolved with [resolve_join_keys()] when
#'   left alone; pass it explicitly when the caller has already settled them.
#'
#' @return `atlas_data` with `data`'s columns joined on, less any column the
#'   atlas already defines.
#'
#' @examples
#' atlas <- atlas_core(dk())
#' values <- data.frame(
#'   region = c("insula", "precuneus"),
#'   p = c(0.1, 0.9)
#' )
#' joined <- join_atlas_data(values, atlas)
#' head(joined[c("label", "region", "p")])
#'
#' @seealso [resolve_join_keys()], [brain_join_keys()]
#' @export
join_atlas_data <- function(
  data,
  atlas_data,
  keys = resolve_join_keys(data, atlas_data, arg = arg, call = call),
  arg = "data",
  call = rlang::caller_env()
) {
  # Drop first so df_left_join() never meets a collision.
  data <- drop_shadowed_columns(data, atlas_data, keys, arg = arg)
  warn_unmatched_atlas_data(data, atlas_data, keys, arg = arg)

  df_left_join(atlas_data, data, by = keys)
}


#' Report data rows that match no atlas row
#'
#' @description
#' An anti-join over every key, so a row counts as matched only if the whole
#' combination exists. A left join drops the rest, and dropping a value the
#' caller asked to plot is worth saying out loud.
#'
#' [join_atlas_data()] calls this itself. Use it directly when a package
#' joins atlas geometry its own way -- a ggplot2 layer resolving keys once
#' at setup and joining once per panel, say -- so every package in the
#' ecosystem reports an unmatched row in the same words and under the same
#' condition class, `"ggseg_unmatched_data"`.
#'
#' @inheritParams join_atlas_data
#' @return `invisible(NULL)`, called for the warning.
#'
#' @examples
#' atlas <- atlas_core(dk())
#' values <- data.frame(region = c("insula", "nowhere"), p = c(1, 2))
#' try(warn_unmatched_atlas_data(values, atlas, keys = "region"))
#'
#' @seealso [join_atlas_data()], [resolve_join_keys()]
#' @export
warn_unmatched_atlas_data <- function(data, atlas_data, keys, arg = "data") {
  # `[` on an sf object keeps the geometry column whatever you ask for, so
  # subsetting the keys of one would build a key nothing can match.
  atlas_key <- do.call(paste, c(as.data.frame(atlas_data)[keys], sep = "\r"))
  data_key <- do.call(paste, c(as.data.frame(data)[keys], sep = "\r"))
  missing <- !data_key %in% atlas_key
  if (!any(missing)) {
    return(invisible(NULL))
  }

  shown <- unique(as.data.frame(data)[missing, keys, drop = FALSE])
  cli::cli_warn(
    c(
      "{sum(missing)} row{?s} of {.arg {arg}} matched no atlas row.",
      "i" = "Unmatched {.field {keys}}:",
      " " = paste(
        utils::capture.output(print(shown, row.names = FALSE)),
        collapse = "\n"
      )
    ),
    class = "ggseg_unmatched_data"
  )
  invisible(NULL)
}


#' Drop a caller column the atlas already defines
#'
#' The atlas's classification wins, because it is what every argument naming
#' a column means: `edge_by = "hemi"` asks the atlas which hemisphere a
#' region is in. Keeping the caller's instead leaves it `NA` on every region
#' they brought no data for, and a renderer filtering on it then draws
#' nothing at all for the rest of the brain.
#'
#' @inheritParams join_atlas_data
#' @return `data`, without the shadowed columns.
#' @noRd
drop_shadowed_columns <- function(data, atlas_data, keys, arg = "data") {
  shadowed <- setdiff(intersect(names(data), names(atlas_data)), keys)
  if (length(shadowed) == 0) {
    return(data)
  }

  cli::cli_warn(
    c(
      "The atlas already defines {length(shadowed)} column{?s} that
       {.arg {arg}} also names.",
      "i" = "The atlas's {.field {shadowed}} {?is/are} kept; the
       {?version/versions} in {.arg {arg}} {?is/are} dropped.",
      "i" = "Rename the column in {.arg {arg}} to plot it alongside the
       atlas's {.field {shadowed}}."
    ),
    class = "ggseg_shadowed_columns"
  )

  data[setdiff(names(data), shadowed)]
}
