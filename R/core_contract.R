# The core schema's three name columns ----
# `label`, `region` and `display` each answer a different question.

#' What an atlas's three name columns mean
#'
#' Every `ggseg_atlas` keys its `core` on three columns, and they are not
#' interchangeable.
#'
#' \describe{
#'   \item{`label`}{The canonical key. Unique within the atlas, carries the
#'     hemisphere, and is what user data joins on and what a palette is keyed
#'     by. Never derived from the others.}
#'   \item{`display`}{The best human-readable name for the region: what a
#'     legend or an axis should show, and the most spelled-out of the three.
#'     It exists because `region` is compressed -- deriving `region` strips
#'     and lower-cases, so `L_V1_ROI` becomes `v1` and the published name is
#'     gone.
#'
#'     Two kinds occur, and both are legitimate. Usually it is derived from
#'     the source's own name: separators become spaces and the result is
#'     title-cased, so `L_V1_ROI` reads `L V1 ROI`. Sometimes it is curated:
#'     `dk` publishes `Banks of Superior Temporal Sulcus` for the label
#'     `lh_bankssts`, which is editorial knowledge no amount of stripping
#'     would recover. Whatever a lookup table declares is used verbatim, and
#'     [migrate_atlas_display()] fills the column without replacing it.}
#'   \item{`region`}{A grouping key, sitting between the other two: more
#'     legible than `label`, less spelled out than `display`, and carrying
#'     no information another column already holds. It is derived from the
#'     source's own name -- **not** from `display`, which may have been
#'     curated into something no derivation would produce -- by stripping
#'     the hemisphere wherever it appears and dropping generic filler such
#'     as `region`, `parcel` and `7networks`. Whether it aggregates across
#'     hemispheres depends on the source, which is what
#'     [atlas_region_semantics()] reports.}
#' }
#'
#' # The two conventions for `region`
#'
#' A parcellation that names its structures anatomically gives both
#' hemispheres the same name, so `region` aggregates them and `hemi`
#' disambiguates: grouping by `region` gives one row per structure.
#'
#' A parcellation that numbers its parcels does not. `Region_0001` and
#' `Region_0002` -- `region` `0001` and `0002`, since the word `region`
#' names the container rather than the structure -- are two different
#' parcels, not one structure seen twice, and no hemisphere-free name exists
#' to recover: the source never gave one. There `region` is 1:1 with `label`
#' and grouping by it aggregates nothing.
#'
#' Both are correct for their source. What was missing was a way to ask
#' which you have, short of testing whether any name is shared across
#' hemispheres. [atlas_region_semantics()] is that question.
#'
#' @name core_contract
#' @seealso [atlas_region_semantics()], [atlas_display()], [atlas_context()]
NULL


#' Does this atlas's `region` aggregate across hemispheres?
#'
#' Answers which of the two conventions described in [core_contract] an
#' atlas follows, so a consumer joining results across parcellations does
#' not have to work it out.
#'
#' Computed from `core` rather than stored, so it cannot disagree with the
#' data it describes: a stored flag would be one more thing to keep true
#' through every verb that edits an atlas.
#'
#' @param atlas A `ggseg_atlas`.
#' @return One of:
#'   \describe{
#'     \item{`"shared"`}{`region` names are shared between the hemispheres,
#'       so grouping by `region` aggregates a structure across sides.}
#'     \item{`"per-hemisphere"`}{No name is shared, so `region` is 1:1 with
#'       `label` and grouping by it aggregates nothing.}
#'     \item{`"unilateral"`}{The atlas has fewer than two lateral
#'       hemispheres, so the question does not arise.}
#'   }
#' @examples
#' atlas_region_semantics(dk())
#' atlas_region_semantics(aseg())
#' @export
#' @family atlas accessors
atlas_region_semantics <- function(atlas) {
  assert_ggseg_atlas(atlas)
  core <- as.data.frame(atlas_slot(atlas, "core"))
  hemi <- as.character(core$hemi)
  sides <- setdiff(unique(hemi[!is.na(hemi)]), "midline")
  if (length(sides) < 2L) {
    return("unilateral")
  }
  region <- as.character(core$region)
  # Guard the NA: `hemi == side` is NA for a region with no side, so without
  # this both sides pick up NA_character_ and intersect() calls them shared.
  on_side <- function(side) region[!is.na(hemi) & hemi == side]
  shared <- intersect(on_side(sides[1]), on_side(sides[2]))
  if (length(shared) > 0L) "shared" else "per-hemisphere"
}


#' The labels an atlas draws but does not treat as regions
#'
#' Anatomical backdrop -- a cortical silhouette behind subcortical
#' structures, an unlabelled medial wall -- is geometry without a `core`
#' row. It is drawn in grey, it is not in the legend, and it is not
#' something user data joins to.
#'
#' Returns the labels rather than leaving every caller to compute the set
#' difference or, worse, match on a name. Build scripts had been writing
#' `pattern = "^cortex"`, which silently matched nothing for as long as a
#' pipeline bug left the backdrop undrawn.
#'
#' @param atlas A `ggseg_atlas`.
#' @return Character vector of labels, empty when the atlas draws no
#'   backdrop.
#' @examples
#' atlas_context(aseg())
#' @export
#' @family atlas accessors
atlas_context <- function(atlas) {
  assert_ggseg_atlas(atlas)
  drawn <- drawn_labels(atlas)
  setdiff(drawn, as.character(atlas_slot(atlas, "core")$label))
}


#' Give an atlas built before `display` existed its display names
#'
#' `display` holds the source's own name for a region, and an atlas built
#' before the column existed looks as though that name is lost. It is not:
#' `label` is the source name with a hemisphere affix on it, so the display
#' name is recoverable exactly. Verified against every atlas that already
#' carries the column -- 1996 rows, no disagreement.
#'
#' Atlases that already carry `display` are returned unchanged, so this is
#' safe to run over a whole library.
#'
#' @param atlas A `ggseg_atlas`.
#' @param overwrite Replace an existing `display` column. Off by default,
#'   because an atlas that carries one got it from its source, and the
#'   source's own name beats one derived from a key.
#' @return `atlas`, with `display` in `core`.
#' @examples
#' atlas <- dk()
#' core <- atlas_core(atlas)
#' core$display <- NULL
#' atlas <- set_atlas_core(atlas, core)
#' atlas_display(migrate_atlas_display(atlas))[1:3]
#' @export
migrate_atlas_display <- function(atlas, overwrite = FALSE) {
  assert_ggseg_atlas(atlas)
  if ("display" %in% names(atlas_slot(atlas, "core")) && !overwrite) {
    return(atlas)
  }
  core <- atlas_slot(atlas, "core")
  core$display <- strip_hemi_affix(as.character(core$label))
  rebuild_atlas_core(atlas, core)
}


#' Map a legacy `hemi` spelling onto the vocabulary
#'
#' `hemi` is a closed vocabulary -- `"left"`, `"right"`, `"midline"` or `NA`
#' -- and two spellings predate it. `"middle"` was an earlier name for the
#' midline, and `"vermis"` is a cerebellar structure rather than a side, so
#' both map onto `"midline"`. The finer distinction belongs in a column of
#' its own.
#'
#' An atlas carrying one cannot be constructed, so it cannot be passed
#' through any verb that validates -- including
#' [migrate_atlas_display()]. This repairs `core` directly for that reason.
#'
#' @param atlas A `ggseg_atlas`, or a list shaped like one that no longer
#'   validates.
#' @return `atlas`, with `hemi` in the vocabulary.
#' @section Which atlases this serves:
#'
#' A `ggseg_atlas` cannot carry a `hemi` outside the vocabulary: the invariant
#' is checked on construction and on every assignment, so there is nothing for
#' this to repair. What it repairs is a *legacy list* atlas -- one built by a
#' release before 3.0.0 and still shipped by an installed atlas package --
#' which is why the example builds one.
#'
#' @examples
#' legacy <- structure(as.list(dk()), class = c("cortical_atlas", "list"))
#' legacy$core$hemi[1] <- "middle"
#' unique(migrate_atlas_hemi(legacy)$core$hemi)
#' @export
migrate_atlas_hemi <- function(atlas) {
  if (!atlas_has_slots(atlas) || is.null(atlas_slot(atlas, "core"))) {
    cli::cli_abort("{.arg atlas} must be a list with a {.field core}.")
  }
  core <- atlas_slot(atlas, "core")
  if (!"hemi" %in% names(core)) {
    cli::cli_abort(
      c(
        "{.arg atlas} has no {.field hemi} column in {.field core}.",
        "i" = "There is no legacy spelling to repair; add {.field hemi}
               first."
      )
    )
  }
  hemi <- as.character(core$hemi)
  core$hemi <- legacy_hemi_map()[hemi] |>
    unname() |>
    (\(mapped) ifelse(is.na(mapped), hemi, mapped))()
  set_atlas_slot(atlas, "core", core)
}


#' Select an atlas's backdrop, or its regions, in a geometry verb
#'
#' The geometry verbs select by pattern, and a
#' backdrop has to be addressed separately from the parcels: what makes a
#' cortical silhouette read as a brain is its sulci, which are fine detail,
#' so it wants gentler simplification and a smoothing method that does not
#' fill them.
#'
#' Build scripts had been writing the pattern by hand, as `"^cortex"`. That
#' is a guess about what the pipeline named the backdrop, and it was wrong
#' twice over: the name varies across the library -- `cortex_`, `cortex`,
#' `lh_unknown`, `lh_Background+FreeSurfer_Defined_Medial_Wall` -- and a
#' pattern matching nothing is silent, so those steps did nothing at all for
#' as long as a pipeline bug left the backdrop undrawn.
#'
#' These ask the atlas instead. The lookup table decides what is backdrop
#' when the atlas is built; this is how that decision is read back.
#'
#' @return A function of an atlas returning a pattern, accepted by a
#'   geometry verb's selecting arguments, `pattern` and `exclude`.
#' @name selectors
#' @examples
#' # gentler on the backdrop than on the parcels
#' \dontrun{
#' atlas |>
#'   atlas_simplify(keep = 0.5, pattern = context()) |>
#'   atlas_simplify(keep = 0.25, exclude = context())
#' }
#' @rdname selectors
#' @seealso [atlas_context()]
#' @export
context <- function() {
  function(atlas) {
    labels_to_pattern(atlas_context(atlas))
  }
}


#' @rdname selectors
#' @export
regions <- function() {
  function(atlas) {
    labels_to_pattern(as.character(atlas_slot(atlas, "core")$label))
  }
}


#' The regions an atlas names but never draws
#'
#' A region in `core` with no geometry in any view is invisible: it joins,
#' it carries a colour, and nothing appears. It is the failure mode of
#' choosing which slabs to keep, and it is silent -- the atlas validates,
#' plots without complaint, and simply omits the region.
#'
#' Build scripts narrow a pipeline's slabs to the few that read well. That
#' choice is a measurement of the geometry underneath it, so it goes stale
#' when the geometry changes. Asserting on this after the narrowing turns a
#' silent omission into a failed build.
#'
#' @param atlas A `ggseg_atlas`.
#' @return The `core` labels with no geometry in any view, as a character
#'   vector; empty when every region is drawn somewhere.
#' @seealso [atlas_view_keep()] and [atlas_view_remove()], which narrow the
#'   views this checks.
#' @examples
#' atlas_undrawn(aseg())
#' @export
#' @family atlas accessors
atlas_undrawn <- function(atlas) {
  if (!is_ggseg_atlas(atlas)) {
    abort_not_ggseg_atlas(atlas)
  }
  setdiff(as.character(atlas_slot(atlas, "core")$label), drawn_labels(atlas))
}


#' The views an atlas has that draw no region
#'
#' A view holding nothing but context is a panel of grey: it takes up room in
#' the layout, carries a title, and shows no region of the atlas. It is the
#' mirror of [atlas_undrawn()] -- that reports regions no view draws, this
#' reports views that draw no region -- and the same silence applies, since
#' the atlas validates and plots without complaint.
#'
#' Usually it is a consequence of your own editing rather than of the build:
#' remove the ventricles from an `aseg`, or prune small depictions, and a view
#' whose only content was those regions is left empty.
#'
#' This reports rather than removes, so the decision stays with you, and it
#' measures the atlas you hand it. To act on the answer use
#' `ggseg.extra::atlas_view_remove_empty()`, which takes the atlas once and so
#' always measures the atlas it is about to change --- naming the atlas twice
#' to feed this into [atlas_view_remove()] reads as a pipe but is not one, and
#' in a longer pipeline the name in hand is the atlas *before* the editing
#' that emptied the view. `ggseg.extra::atlas_view_remove_sparse()` is the
#' build-time counterpart, for views a pipeline left *thin* against a
#' threshold rather than empty.
#'
#' @param atlas A `ggseg_atlas`.
#' @return The view names drawing no `core` region, as a character vector;
#'   empty when every view draws at least one, and when the atlas carries no
#'   2D geometry at all.
#' @seealso [atlas_undrawn()], its mirror, and
#'   `ggseg.extra::atlas_view_remove_empty()` to act on the result.
#' @examples
#' atlas_views_empty(aseg())
#' @export
#' @family atlas accessors
atlas_views_empty <- function(atlas) {
  if (!is_ggseg_atlas(atlas)) {
    abort_not_ggseg_atlas(atlas)
  }
  views <- atlas_views(atlas)
  if (is.null(views) || length(views) == 0) {
    return(character(0))
  }
  drawn <- drawn_label_views(atlas)
  core_labels <- as.character(atlas_slot(atlas, "core")$label)
  drawn <- drawn[drawn$label %in% core_labels, , drop = FALSE]
  setdiff(as.character(views), unique(as.character(drawn$view)))
}


#' Match labels literally where a verb takes a pattern
#'
#' The region verbs take a regular expression, but a label is not one:
#' `lh_V5-MT+_L` (Brainnetome) reads its `+` as a quantifier and matches
#' nothing, the FreeSurfer medial wall is spelled
#' `Background+FreeSurfer_Defined_Medial_Wall`, and a label holding a bracket
#' does not compile at all. This escapes each label and anchors the result.
#'
#' An empty `labels` has to match nothing, where `"^(|)$"` would match
#' everything. `"$x"` is a character after the end of the string, which
#' nothing satisfies, and unlike a negative lookahead it is valid in the
#' default engine.
#'
#' @param labels Character vector of labels to match literally.
#' @return A single anchored pattern string. An empty `labels` gives a
#'   pattern that matches nothing.
#'
#' @examples
#' labels_to_pattern(c("lh_bankssts", "rh_bankssts"))
#'
#' dk() |> atlas_prune_region(labels_to_pattern("lh_bankssts"))
#'
#' @seealso [drawing_manipulation], [region_manipulation]
#' @export
#' @family atlas manipulations
labels_to_pattern <- function(labels) {
  if (length(labels) == 0L) {
    return("$x")
  }
  escaped <- gsub("([][^$.|?*+(){}\\])", "\\\\\\1", labels)
  pattern <- paste0("^(", paste(escaped, collapse = "|"), ")$")
  check_pattern_compiles(pattern, length(labels), rlang::caller_env())
  pattern
}


#' The columns user data joins an atlas on
#'
#' The key vocabulary a plotting function matches `data` against an atlas
#' with. `label` comes first: it is the canonical matching key described in
#' [core_contract], unique per atlas row, hemisphere-qualified, and what a
#' palette is keyed by. Every key the data carries is used, so data keyed on
#' `region` still joins.
#'
#' Only these columns are keys. An incidental shared column -- a `lobe`
#' classification, say -- would otherwise become a join key and silently drop
#' most of the matches, which is the defect ggseg #217 fixed. The vocabulary
#' is stated here, once, because `ggseg` and `ggseg3d` must agree on it.
#'
#' @return Character vector of the join-key column names.
#'
#' @examples
#' brain_join_keys()
#'
#' intersect(brain_join_keys(), names(atlas_core(dk())))
#'
#' @seealso [core_contract], [aggregate_brain_values()]
#' @export
brain_join_keys <- function() {
  c("label", "region", "hemi")
}


#' The atlas types this ecosystem draws
#'
#' The closed vocabulary `type` takes. It is governed rather than open: each
#' type names a geometry contract that the plotting packages know how to read,
#' so a new one is a deliberate addition here, not something a caller invents.
#'
#' Read it rather than writing the strings out: a copied list goes stale
#' silently, and the omission shows up as a type being rejected for no reason.
#'
#' `from_volume` answers where a type's geometry comes from, so a caller that
#' only handles one provenance can filter rather than restate the list.
#' `tract` is built from streamlines and `hippocampal` from surface labels on
#' the HippUnfold template; the rest are delineated on a labelled volume,
#' which is why a lookup table can describe them and cannot describe the
#' other two.
#'
#' @param from_volume Optionally filter by geometry provenance. `TRUE` returns
#'   the types delineated on a labelled volume, `FALSE` those built from
#'   streamlines or surface labels. The default, `NULL`, returns every type.
#'
#' @return Character vector of the valid atlas types.
#'
#' @examples
#' atlas_types()
#'
#' atlas_type(dk()) %in% atlas_types()
#'
#' # the types a lookup table can describe
#' atlas_types(from_volume = TRUE)
#'
#' @seealso [assert_atlas_core()], [core_contract]
#' @export
atlas_types <- function(from_volume = NULL) {
  types <- c(
    cortical = TRUE,
    subcortical = TRUE,
    tract = FALSE,
    cerebellar = TRUE,
    white_matter = TRUE,
    hippocampal = FALSE
  )
  if (is.null(from_volume)) {
    return(names(types))
  }
  if (
    !is.logical(from_volume) || length(from_volume) != 1L || is.na(from_volume)
  ) {
    cli::cli_abort(
      "{.arg from_volume} must be a single {.code TRUE} or {.code FALSE},
       or {.code NULL}."
    )
  }
  names(types)[types == from_volume]
}


#' Put an atlas's contextual geometry first, so it draws behind the parcels
#'
#' 2D geometry is drawn in row order, so contextual geometry has to come
#' *first* in the table to end up *behind* the parcels it sits under. A stored
#' geometry table's row order is not guaranteed, so a plotting package applies
#' this at render time rather than trusting what it was given.
#'
#' Which rows are contextual follows the `core` contract: a label carrying
#' geometry with no `core` row is backdrop. See [atlas_context()] for the
#' labels themselves.
#'
#' Works on either an sf data.frame (one row per label and view) or a
#' `brain_polygons` data.frame (one row per label). Both carry a `label`
#' column, which is all the reordering needs, so it never loads sf.
#'
#' @param geom An sf data.frame, a `brain_polygons` data.frame, or `NULL`.
#' @param core The atlas's `core` data.frame, which says which labels are
#'   parcels. `NULL` states no parcels and leaves `geom` untouched, which only
#'   a legacy list-based atlas does.
#' @return `geom` reordered, with its class and columns unchanged. `NULL` if
#'   `geom` is `NULL`.
#' @export
#' @examples
#' polygons <- atlas_polygons(aseg())
#' head(draw_context_first(polygons, atlas_core(aseg()))$label, 3)
draw_context_first <- function(geom, core) {
  if (is.null(geom) || nrow(geom) == 0) {
    return(geom)
  }
  if (is.null(core)) {
    return(geom)
  }
  is_context <- is_context_label(geom$label, core)
  geom[c(which(is_context), which(!is_context)), , drop = FALSE]
}


#' The values `core$hemi` may hold
#'
#' Side, and nothing finer: a distinction below left/right/midline belongs in a
#' column of its own. `NA` is allowed as well, for a structure whose side is
#' genuinely undeclared.
#'
#' Internal on purpose. Every consumer that looked like it needed this list
#' really needed something narrower -- ggseg3d validates a cortical surface
#' argument, where only lh/rh exist, and ggseg.extra parses source spellings,
#' which is its own job -- so exporting it would invite agreement where the
#' domains genuinely differ. What must not differ is the three validators
#' below, which is why they read it from here.
#' @noRd
atlas_hemis <- function() {
  c("left", "right", "midline")
}


#' Source spellings of `hemi` and what they mean
#'
#' Read by [convert_legacy_brain_atlas()]'s normaliser and, in the subset that
#' is purely a legacy spelling of a value we already accept, by
#' [migrate_atlas_hemi()]. One table, so the two cannot disagree about what
#' `mid` means.
#' @noRd
hemi_aliases <- function() {
  c(
    l = "left",
    lh = "left",
    left = "left",
    r = "right",
    rh = "right",
    right = "right",
    mid = "midline",
    middle = "midline",
    midline = "midline",
    vermis = "midline",
    subcort = NA_character_,
    subcortical = NA_character_
  )
}


#' The legacy spellings [migrate_atlas_hemi()] repairs
#'
#' A subset of [hemi_aliases()]: the spellings that mean a value already in
#' [atlas_hemis()]. Deliberately not the whole table -- migration repairs a
#' stored value, it does not reinterpret `subcort` as "no side".
#' @noRd
legacy_hemi_map <- function() {
  hemi_aliases()[c("middle", "vermis", "mid")]
}


#' Every label/view pair an atlas's 2D geometry draws, whichever backend
#' holds it
#'
#' The polygon backend nests `view` inside each label's geometry while the sf
#' backend carries one row per label and view, so the pairs have to be read
#' differently from each.
#' @noRd
drawn_label_views <- function(atlas) {
  empty <- data.frame(
    label = character(0),
    view = character(0),
    stringsAsFactors = FALSE
  )
  poly <- data_poly(atlas_slot(atlas, "data"))
  if (!is.null(poly)) {
    flat <- polygons_unnest(poly)
    return(data.frame(
      label = as.character(flat$label),
      view = as.character(flat$view),
      stringsAsFactors = FALSE
    ))
  }
  sf_data <- data_sf(atlas_slot(atlas, "data"))
  if (!is.null(sf_data)) {
    return(data.frame(
      label = as.character(sf_data$label),
      view = as.character(sf_data$view),
      stringsAsFactors = FALSE
    ))
  }
  empty
}


#' Every label an atlas's 2D geometry draws, whichever backend holds it
#' @noRd
drawn_labels <- function(atlas) {
  poly <- data_poly(atlas_slot(atlas, "data"))
  if (!is.null(poly)) {
    return(unique(as.character(poly$label)))
  }
  sf_data <- data_sf(atlas_slot(atlas, "data"))
  if (!is.null(sf_data)) {
    return(unique(as.character(sf_data$label)))
  }
  character(0)
}


#' Strip the hemisphere affix a label carries over its source name
#'
#' A label is the source's own name with a hemisphere affix put on it by the
#' pipeline, so taking that affix off recovers the source name exactly.
#'
#' One leading affix and one trailing one come off, which is what produced
#' every display name in the library today. The rule is asymmetric on
#' purpose: a leading affix may be the source's own, as in Glasser's
#' `L_V1_ROI` under the label `lh_L_V1_ROI`, and only the pipeline's is
#' taken, so the display name is `L_V1_ROI` and not `V1_ROI`. A trailing one
#' is taken, so `G_Frontal_Sup-1-L` becomes `G_Frontal_Sup-1` and both
#' hemispheres read the same in a legend, where `hemi` tells them apart.
#'
#' Stripping until nothing
#' is left would invent a name the source never used, and for a parcellation
#' that names its parcels per hemisphere it would invent a correspondence
#' between two unrelated parcels. Such an atlas is per-hemisphere by its
#' source's choice, which [atlas_region_semantics()] reports rather than
#' strips away.
#'
#' Never strips a name to nothing: a structure genuinely called `Left` keeps
#' its name.
#' @param label Character vector of labels.
#' @noRd
strip_hemi_affix <- function(label) {
  prefix <- paste0(
    "^(Left|Right|left|right|LEFT|RIGHT|lh|rh|LH|RH|L|R|",
    "Vermis|vermis|Midline|midline)[-_. ]+"
  )
  suffix <- "[-_. ]+(left|right|lh|rh|l|r|vermis|midline)$"
  out <- sub(prefix, "", label)
  out <- sub(suffix, "", out, ignore.case = TRUE)
  ifelse(nzchar(out), out, label)
}


#' Replace an atlas's core, keeping everything else
#' @noRd
rebuild_atlas_core <- function(atlas, core) {
  ggseg_atlas(
    atlas = atlas_slot(atlas, "atlas"),
    type = atlas_slot(atlas, "type"),
    core = core,
    data = atlas_slot(atlas, "data"),
    palette = atlas_slot(atlas, "palette"),
    provenance = atlas_slot(atlas, "provenance"),
    space = attr(atlas, "space", exact = TRUE)
  )
}


#' Resolve a label selector to a pattern
#'
#' `pattern` and `exclude` take a pattern, or a function of the atlas
#' returning one -- which is what [context()] and [regions()] are.
#' @noRd
resolve_label_pattern <- function(selector, atlas) {
  if (!is.function(selector)) {
    return(selector)
  }
  pattern <- selector(atlas)
  if (!is.character(pattern) || length(pattern) != 1L) {
    cli::cli_abort(c(
      "A function given as {.arg pattern} or {.arg exclude} must return one
      pattern.",
      "x" = "It returned {.obj_type_friendly {pattern}}."
    ))
  }
  pattern
}


#' Is a label contextual geometry rather than an atlas region?
#'
#' Context is geometry drawn as anatomical backdrop -- the cortical silhouette
#' a subcortical slice sits on, or the medial wall -- rather than a parcel of
#' the atlas. It keeps a conventional grey, is drawn behind the parcels, and is
#' left out of any judgement about the palette, so a backdrop row must never be
#' mistaken for a parcel.
#'
#' `core` is the list of parcels. A label that carries geometry but has no
#' `core` row is therefore not a parcel, and that is the whole rule. No label
#' name is ever consulted.
#'
#' This is what the four atlases in this package do, and they are the template
#' for every other atlas: `aseg` and `tracula` carry a `cortex` backdrop, `dk`
#' carries `lh_unknown`/`rh_unknown`, `suit` carries none, and not one of them
#' has a `core` row that is not a parcel.
#'
#' A name-based rule cannot be made robust: it demotes a real parcel that
#' happens to be called `cerebellum`, and it misses a backdrop label a
#' third-party atlas named something it never heard of. The reserved backdrop
#' names are still known to the package, but only as a build-time compliance
#' lint in `validate_core_context()`, which tells an atlas author that backdrop
#' has been written into `core` -- the one way an atlas can defeat this rule.
#'
#' @param labels Character vector of labels to classify.
#' @param core The atlas's `core` data.frame.
#' @return Logical vector, one element per label.
#' @noRd
#' @keywords internal
is_context_label <- function(labels, core) {
  if (!is.data.frame(core) || !"label" %in% names(core)) {
    # A bare label vector makes core$label NULL, classing everything as
    # context without erroring.
    cli::cli_abort(
      "{.arg core} must be the atlas's {.field core} data.frame, not
       {.obj_type_friendly {core}}."
    )
  }
  !labels %in% core$label
}


#' Refuse a pattern the regex engine will not compile
#'
#' Both TRE and PCRE give up somewhere past 2500 alternation branches, and the
#' limit is the branch count rather than the pattern's length. Returning the
#' pattern anyway moves the failure into the caller's own `grepl()`, which
#' reports it by printing the whole pattern -- tens of thousands of characters
#' of it.
#' @noRd
check_pattern_compiles <- function(pattern, n, call = rlang::caller_env()) {
  compiles <- tryCatch(
    {
      grepl(pattern, "")
      TRUE
    },
    error = function(e) FALSE,
    warning = function(w) FALSE
  )
  if (compiles) {
    return(invisible(pattern))
  }
  cli::cli_abort(
    c(
      "{.arg labels} holds {n} labels, more than one pattern can match.",
      "i" = "Match in batches, as {.fun atlas_prune_small} does:
             {.code split(labels, ceiling(seq_along(labels) / 500))}."
    ),
    call = call
  )
}
