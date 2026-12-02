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
#' already defines is kept under a prefixed name instead of being overwritten
#' or suffixed.
#'
#' @details
#' Atlases may carry richer classifications than the contract requires --
#' `dk()` has `lobe`, `aseg()` has `structure`, and an author can add their own
#' with [atlas_core_add()]. Those names (`network`, `group`, `name`) are also
#' the names a caller's own data tends to use, so a clash is ordinary rather
#' than exotic.
#'
#' When one happens the caller's column keeps the plain name, because the
#' caller's data is the subject of the plot, and the atlas's moves to
#' `atlas_<name>` so nothing is lost. A warning says so, with what to rename
#' to keep the atlas's column under its own name.
#'
#' The unmatched check is an anti-join over every key in use. Testing one key
#' passes a row whose `region` exists but whose `hemi` is wrong.
#'
#' @inheritParams resolve_join_keys
#' @param keys Columns to join by. Resolved with [resolve_join_keys()] when
#'   left alone; pass it explicitly when the caller has already settled them.
#'
#' @return `atlas_data` with `data`'s columns joined on, and any shadowed
#'   atlas column renamed to `atlas_<name>`.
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
  # Renaming first means df_left_join() never meets a collision, so its own
  # resolution -- keep x, suffix y with .y -- cannot fire and quietly disagree
  # with the rule above.
  atlas_data <- rename_shadowed_columns(data, atlas_data, keys, arg = arg)
  warn_unmatched_atlas_data(data, atlas_data, keys, arg = arg)

  df_left_join(atlas_data, data, by = keys)
}


#' Move an atlas column the caller's data also names out of the way
#'
#' The caller's column keeps the plain name; the atlas's becomes
#' `atlas_<name>`. Overwriting would lose the atlas's classification, and
#' letting `dplyr` suffix them to `.x`/`.y` breaks every argument that names a
#' column, such as ggseg3d's `edge_by`.
#'
#' @inheritParams join_atlas_data
#' @return `atlas_data`, with any shadowed column renamed.
#' @noRd
rename_shadowed_columns <- function(data, atlas_data, keys, arg = "data") {
  shadowed <- setdiff(intersect(names(data), names(atlas_data)), keys)
  if (length(shadowed) == 0) {
    return(atlas_data)
  }

  moved <- paste0("atlas_", shadowed)
  names(atlas_data)[match(shadowed, names(atlas_data))] <- moved
  # An atlas_<name> the caller also brought would collide in turn.
  names(atlas_data) <- make.unique(names(atlas_data), sep = "_")

  cli::cli_warn(
    c(
      "The atlas already defines {length(shadowed)} column{?s} that
       {.arg {arg}} also names.",
      "i" = "{.arg {arg}} keeps {.field {shadowed}}; the atlas's
       {?version/versions} {?is/are} now {.field {moved}}.",
      "i" = "Rename the column in {.arg {arg}} to keep the atlas's
       {.field {shadowed}} under {?its/their} own name."
    ),
    class = "ggseg_shadowed_columns"
  )

  atlas_data
}


#' Report data rows that match no atlas row
#'
#' An anti-join over every key, so a row counts as matched only if the whole
#' combination exists. `dplyr::left_join()` drops the rest, and dropping a
#' value the caller asked to plot is worth saying out loud.
#'
#' @inheritParams join_atlas_data
#' @return `invisible(NULL)`, called for the warning.
#' @noRd
warn_unmatched_atlas_data <- function(data, atlas_data, keys, arg = "data") {
  atlas_key <- do.call(paste, c(atlas_data[keys], sep = "\r"))
  data_key <- do.call(paste, c(data[keys], sep = "\r"))
  missing <- !data_key %in% atlas_key
  if (!any(missing)) {
    return(invisible(NULL))
  }

  unmatched <- data[missing, keys, drop = FALSE]
  shown <- unique(as.data.frame(unmatched))
  cli::cli_warn(
    c(
      "{sum(missing)} row{?s} of {.arg {arg}} matched no atlas row,
       and {?is/are} not drawn.",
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
