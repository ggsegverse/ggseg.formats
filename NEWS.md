# ggseg.formats 0.0.4.9078

- `aseg` is rebuilt with `atlas_view_best_regions()`, so it keeps the four
  views that each draw some structure better than any other view does. The
  density rule it replaces dropped `axial_1`, the only panel showing the right
  cerebellar cortex clearly. Its regions, palette and core are unchanged.
- The bundled atlases' `display` names are title-cased, as every auto-derived
  `display` now is: `Banks of Superior Temporal Sulcus`, `Ventral
  Diencephalon`, `Lobules I-IV`. Only the casing changes -- the words,
  `region` and `label` are untouched, and punctuation is preserved, so a
  range like `I-IV` and a compound like `Mid-Anterior` survive intact. Code
  matching a display name literally needs updating; code keyed on `label`,
  as it should be, does not
- `core_contract` described `region` as "derived from `display`", which its
  own two examples disproved. It is derived from the source's own name,
  which is why `dk` has display `Banks of Superior Temporal Sulcus` and
  region `bankssts`
- `data-raw/refresh_sysdata_metadata.R` reached into atlases with `$`, which
  S7 rejects, so correcting a metadata column was impossible without a full
  FreeSurfer rebuild. It uses the accessors now

# ggseg.formats 0.0.4.9076

- A type declares itself a flatmap by parenting its class to the new
  `flatmap_atlas`, replacing the list of type names that `hippocampal` was
  missing from. `is_flatmap_atlas()` reads that declaration off the type, so
  it answers correctly for atlases serialised before the class existed;
  `cerebellar` and `hippocampal` are the two today.
- `atlas_region_keep()` no longer deletes the unkept regions' geometry from a
  hippocampal atlas, which punched holes in a sheet whose regions are the
  surface.
- New atlas type `hippocampal`, drawn on the HippUnfold unfolded hippocampus:
  `ggseg_data_hippocampal()`, `is_hippocampal_atlas()`, the `hippunfold`
  template, and `get_hippocampal_mesh()` for the bundled per-hemisphere
  HippUnfold midthickness meshes (MNI152NLin2009cAsym, 0.5 mm density).

# ggseg.formats 0.0.4.9075

- `atlas_region_keep()` no longer leaves the unkept regions' 2D geometry
  behind on a subcortical, tract or white-matter atlas, where it drew as grey
  context over the backdrop. On a cortical atlas or a flatmap the unkept
  parcels are kept as context on purpose, so the surface keeps its outline.
- New `is_flatmap_atlas()` for the types whose regions tile one unfolded
  sheet.

# ggseg.formats 0.0.4.9073

- `atlas_region_remove()` and `atlas_region_contextual()` no longer error on an
  sf-backed atlas.

# ggseg.formats 0.0.4.9071

- `atlas_regions()`, `atlas_labels()`, `atlas_hemi()`, `atlas_display()` and `atlas_type()` name their first argument `atlas`,
  as the rest of the accessor family does.
# ggseg.formats 0.0.4.9070

- `atlas_prune_small()` takes `pattern`, not `labels`, to scope which labels
  are pruned; `labels` still works and warns. `labels` now means atlas labels
  everywhere in the ecosystem.
- The `labels` deprecation warning no longer asks users to report a bug,
  treats an explicit `labels = NULL` as not supplied,
  and names `atlas_view_remove_small()` when that is the function called.

# ggseg.formats 0.0.4.9069

- The "not a `ggseg_atlas`" error now names the offending class, points at
  `as_ggseg_atlas()`, and is catchable as `ggseg.formats_not_atlas` from every
  function that raises it.

# ggseg.formats 0.0.4.9065

- `get_brain_mesh()` names ggseg.meshes, not ggseg3d, when it refuses a
  surface. Installing ggseg3d could never have helped: it does not depend on
  ggseg.meshes, and this function only ever served the bundled `inflated`.

# ggseg.formats 0.0.4.9064

## Breaking changes

- An atlas is an S7 object, not a classed list, and `$` is no longer part of
  its interface. `atlas$core` is an error; use `atlas_core()`. Every property
  has an accessor, and the accessors also work on atlases built by 0.0.4.
- `type` is read-only and computed from the class. Use `set_atlas_type()` to
  retype an atlas.
- Assigning to a property validates, so a multi-slot edit must land in one
  step via `S7::props()`.
- Every atlas records the schema version it was built against.
  `atlas_schema()`, `atlas_schema_version()` and `atlas_schema_is_current()`
  read it and `assert_ggseg_atlas()` refuses a stale atlas,
  naming `as_ggseg_atlas()`, which upgrades it without recomputing geometry.
- Requires R >= 4.2 and S7 >= 1.0.0.
- `region` is a short, hemisphere-free key derived from `label`
  (`"bankssts"`), not a long-form display name. Translate your own tables with
  `legacy_region_map()`; see `vignette("migrating-atlases")`.
- The long-form name lives in a new `core` column `display`, read with
  `atlas_display()`. `suit()` gains it.
- `core$hemi` is a closed vocabulary: `"left"`, `"right"`, `"midline"` or
  `NA`. The legacy spellings `"mid"`, `"middle"`, `"vermis"` and `"subcort"`
  are still accepted as input and normalised on the way in.
- Duplicate `core$label` values are an error from `ggseg_atlas()` and
  `brain_atlas()`, naming the duplicates, where 0.0.4 only warned. Legacy
  conversion still collapses alias rows with a warning.
- Every verb taking a pattern matches it against `label` by default, not
  `region`. Pass `match_on = "region"` for the old behaviour.
  `atlas_region_rename()` now edits the region text the matched rows already
  have, so renames can be chained; pass a function to set a region outright.
- `atlas_regions()`, `atlas_labels()` and `atlas_display()` return their
  `core` column unchanged -- one value per row, in row order -- instead of a
  sorted unique set, so the three are row-aligned. `sort(unique(x))` recovers
  the old value.
- `atlas_view_remove()`, `atlas_view_keep()`, `atlas_prune_region()` and
  `atlas_prune_small()` match `views` as whole view names, case-insensitively,
  rather than as regular expressions. Pass `match = "pattern"` for the old
  behaviour; `"a|b"` still means `c("a", "b")`.
- `atlas_prune_small(scope = "piece")` keeps a region's largest piece anywhere
  in the atlas rather than in each view, so an atlas built with it may draw
  fewer specks.
- `white_matter` is a fifth atlas type, for white-matter atlases built from a
  label map; it stores and draws what a subcortical atlas does. The
  abbreviated spelling `"wm"` is deprecated and repaired with a warning.
- `tracula()`'s core column `group` is now `tract_group`; `group` belongs to
  ggplot2 and could not survive being drawn. Read it as
  `atlas_core(tracula())$tract_group`.
- `atlas_core_add()` refuses a column named `x`, `y`, `group`, `subgroup`,
  `PANEL` or `flipped_aes`, which the plotting packages overwrite at draw
  time.
- Contextual geometry is decided by the atlas, not by the label's name: a
  label with geometry but no `core` row is backdrop. The reserved backdrop
  names are no longer consulted when colouring or ordering.
- `ggseg_atlas()` no longer rejects an atlas whose 2D geometry covers fewer
  than 80% of `core` labels, so every single-view subset is valid and
  plottable. Coverage below 90% warns for information only.
- `as.list()` keeps `provenance`.

## Deprecations

- `atlas_surface()` and `atlas_surfaces()` are renamed `atlas_template()` and
  `atlas_templates()`; the old names are deprecated.
- `relabel_atlas()` is renamed `atlas_relabel()`.
- `atlas_view_remove_region()` and `atlas_view_remove_small()` are renamed
  `atlas_prune_region()` and `atlas_prune_small()`, and `atlas_view_select()`
  is renamed `atlas_prune_weak()`. None of the three removes a view.
- `ggseg_data_wm()` and `is_wm_atlas()` are deprecated in favour of
  `ggseg_data_white_matter()` and `is_white_matter_atlas()`.
- `ggseg_data_tract(meshes = )` signals its deprecation, like the sibling `sf`
  argument.

## New features

- `brain_mesh()` assembles vertices, faces and a `mesh_space()` into one
  object, requiring the face index base to be declared.
- `mesh_space()` records what a mesh's coordinates mean -- vertex space,
  hemisphere, whether they are anatomical, and a 4x4 affine to MNI305 --
  attached with `set_mesh_space()` and read with `get_mesh_space()`.
- `atlas_space()` and `atlas_spaces()` record which coordinate space an
  atlas's geometry is in, so two atlases can be checked before being drawn in
  one scene. `NULL` means unrecorded. Every verb preserves it.
- `atlas_template()` and `atlas_templates()` report the template a
  vertex-based atlas is drawn on: `fsaverage5` for cortical atlases, `suit`
  for cerebellar ones, `NULL` otherwise.
- `atlas_types()` is exported and gains `from_volume`, which splits the
  vocabulary by whether a type's geometry is delineated on a labelled volume.
- New accessors `atlas_core()`, `atlas_data()`, `atlas_name()`,
  `atlas_hemi()`, `atlas_display()`, `atlas_centerlines()`, `atlas_context()`,
  `atlas_provenance()`, `atlas_region_semantics()`, `atlas_schema()` and
  `atlas_plot_palette()`.
- New setters `set_atlas_name()`, `set_atlas_core()`, `set_atlas_geom()`,
  `set_atlas_palette()` and `set_atlas_type()`, which keep the coupled
  subclasses in agreement. `set_atlas_core()` takes the palette alongside the
  core table, since the validator spans both.
- `has_atlas_geom()`, `has_atlas_vertices()`, `has_atlas_meshes()`,
  `has_atlas_centerlines()` and `has_atlas_3d()` answer which geometry an
  atlas carries.
- An atlas can record how it was built: `set_atlas_provenance()` attaches a
  build record naming the `pipeline` and `created` time, `atlas_provenance()`
  reads it back, and every verb preserves it.
- `context()` and `regions()` select an atlas's backdrop, or its parcels,
  anywhere a geometry verb takes `labels` or `exclude`.
- `atlas_region_semantics()` answers whether an atlas's `region` aggregates
  across hemispheres, which differs between anatomically named and numbered
  parcellations.
- `atlas_prune_weak()` keeps each region only in the views where it holds at
  least `threshold` of its best view's area.
- `atlas_structure_reorder()` moves structures with `.before` / `.after`
  anchors, deciding which is drawn over which.
- `atlas_relabel()` re-keys `label` across `core`, the palette and every
  geometry payload at once.
- `atlas_views_empty()` reports the views an atlas has that draw no region,
  mirroring `atlas_undrawn()`.
- `join_atlas_data()`, `resolve_join_keys()` and `brain_join_keys()` put the
  rule for joining a caller's data onto an atlas in one place, so every
  plotting package agrees. `label` is taken alone when present, otherwise
  `region` and `hemi`; a column the atlas already defines keeps the atlas's
  values. Rows matching no atlas row are reported, not dropped in silence, by
  the exported `warn_unmatched_atlas_data()`.
- `aggregate_brain_values()` and `warn_collapsed_rows()` are exported, so
  several data rows per region collapse the same way in every renderer
  instead of the last row winning.
- `assert_ggseg_atlas()` and `validate_ggseg_atlas()` abort with the
  constructor's own diagnostic rather than a bare class message, and
  `assert_atlas_core()` applies the `core` schema rules without building an
  atlas. `as_ggseg_atlas()` names the caller's argument and signals
  `ggseg.formats_not_atlas` or `ggseg.formats_invalid_atlas`.
- `require_sf()`, `attach_sfc()`, `reorder_sfc()`, `draw_context_first()` and
  `labels_to_pattern()` are exported, for packages doing their own joins,
  geometry handling or draw ordering.
- `migrate_atlas_hemi()` and `migrate_atlas_display()` repair a legacy
  atlas's `hemi` spellings and recover its `display` names.
- `legacy_region_map()` gives the 0.0.4 to current `region` mapping for a
  bundled atlas.
- `migrate_atlas_files()` gains `force`, so it aborts, naming the columns and
  the file, rather than silently dropping a column it cannot carry across.
- The `core` schema's three name columns have a stated contract in
  `?core_contract`: `label` is the canonical key, `display` the human-readable
  name, `region` a grouping key derived from `display`.
- The region verbs `atlas_region_remove()`, `atlas_region_keep()`,
  `atlas_region_rename()` and `atlas_prune_region()` take `ignore.case`, as
  `atlas_region_contextual()` already did.
- `atlas_centerlines()` returns a `ggseg_centerlines` object with a print
  method, matching `atlas_sf()`, `atlas_vertices()` and `atlas_meshes()`.
- The exported API is organised into `@family` groups for accessors, setters
  and manipulations, and `?atlas_manipulation` is split into
  `region_manipulation`, `view_manipulation` and `drawing_manipulation`.
- `df_nest()` groups rows in one pass and `atlas_prune_weak()` prunes once per
  view rather than once per label: `dk()` goes 3.2 s to 0.3 s, and a
  246-label atlas 59 s to 1.4 s.

## Bug fixes

- `tracula()` is no longer mirrored left to right in 3D. Every tract sat on
  the opposite side of the midline from the hemisphere it was labelled. 2D
  was unaffected.
- `read_atlas_files()` resolves the hemisphere per file rather than per match
  set, so a cortical region no longer comes back twice under one name when an
  unprefixed stats file sits alongside the `lh.` / `rh.` files.
- `read_freesurfer_table()` keeps the dots in a label rather than rewriting
  them to dashes, which had destroyed every `tracula()` label, and refuses a
  repeated column name instead of dropping its values.
- `read_freesurfer_stats()` aborts with both counts and the path when a file's
  `# ColHeaders` line and its table disagree, and `read_atlas_files()` names
  `subjects_dir` and the pattern when no stats file matches.
- The `atlas_region_*` verbs, the prune verbs and the view verbs warn when a
  pattern or view name matches nothing, per element, instead of returning the
  atlas unchanged in silence. A pattern the regex engine cannot compile names
  itself.
- `atlas_prune_weak()` handles labels holding regex metacharacters, a view
  drawing only context, and a geometry-less atlas, rather than keeping or
  aborting on them.
- `plot()` orders panels by view position and splits a view by hemisphere
  where that is unambiguous, rather than guessing from coordinate gaps; of
  the bundled atlases only `suit()` changes (#18).
- `plot()` falls back to distinguishable colours, with a warning, when a
  palette resolves every region to one colour; contextual geometry stays grey.
- `atlas_view_reorder()` reorders the geometry rows, not just their
  coordinates, so the new order shows up in a plot.
- Geometry columns beyond `label`, `view` and `geometry` survive conversion
  between the sf and polygon representations, so `migrate_atlas_files()` no
  longer silently deletes atlas metadata.
- An `NA` key stays distinct from one spelled `"NA"` throughout the geometry,
  nesting and aggregation paths, where the two had shared a key and so shared
  their summed area, which could carry a region past an `atlas_prune_small()`
  cut.
- `ggseg_data_tract()` names a centerline of fewer than two points instead of
  aborting with `subscript out of bounds`.
- Argument checks run before the `sf` availability gate, so a bad argument
  reports itself rather than a missing optional dependency, and
  `atlas_views()` rejects a non-atlas instead of failing on `$`.
- Legacy list atlases convert, print, plot and accept every setter again,
  including `cerebellar` and `white_matter` atlases, per-region `meshes` on a
  2D atlas, and tract atlases whose centerline lives in `metadata`.

## Atlas data

- The bundled atlases are rebuilt against the published `ggseg.extra`
  pipeline. Every region, label, palette entry and view name is unchanged;
  outlines are denser and the cortex backdrop keeps its sulci. `dk()` draws
  `lh_cuneus` in the superior view and `tracula()` the acoustic radiations in
  the coronal view, neither of which 0.0.4 reached.
- `suit()` is built here from its source volume rather than imported from the
  archived ggsegSUIT. Its regions, labels, palette and views are unchanged,
  and its deep nuclei occupy the same space to within 0.03 mm; the flatmap
  outlines are rebuilt and polished.
- `aseg()` carries three views -- `axial_2`, `coronal_2` and `sagittal_left`,
  one per plane -- rather than seven. Every structure still appears. Code
  naming an aseg view must be updated.
- `aseg()` drops its alias rows (`core` 47 rows to 29, `"Thalamus Proper"`
  gone), reports `midline` as well as `left` and `right`, and gains the
  `diencephalon` and `corpus callosum` / `ventricle` structure levels.
- `tracula()` labels carry the `.bbr.prep` suffix as FreeSurfer emits it; the
  suffix-free name is in a new `label_short` column.
- `aseg()`, `tracula()` and `suit()` declare their coordinate space.
  `tracula()`'s centerlines move about 15.5 mm in y and 10.5 mm in z into the
  surface frame, so a saved 3D figure combining it with a cortical atlas will
  shift -- the combination was already permitted, and is now correctly
  aligned.
## ggseg.formats 0.0.4

### sf-optional bundled atlases

- The bundled `dk()`, `aseg()`, and `tracula()` atlases now ship in the
  `brain_polygons` format, joining `suit()`. They install and plot without
  `sf` (and its GDAL / GEOS / PROJ system libraries) — previously they were
  sf-backed, so plotting them still required `sf` even though the package
  itself did not. The conversion is lossless, so figures are unchanged;
  callers who want sf geometry can still obtain it on demand with
  `as_sf_atlas()`.

### Bug fixes

- Atlas and atlas-data print methods now render the first `n` (default 10)
  rows of their data as a plain `data.frame`, summarising list-columns as
  compact `<int [n]>` / `<df [r x c]>` tokens. Output no longer depends on
  whether `tibble` happens to be installed (the package tags frames as
  `tbl_df` only for cosmetics and does not depend on `tibble`), which makes
  printed output — and the snapshot tests that capture it — deterministic
  across environments.

- `plot.ggseg_atlas()` now draws contextual regions (those not in the atlas
  core) behind the labelled core regions, instead of in alphabetical label
  order. Previously a context region whose label sorted after a core region
  could be drawn on top of it and occlude small structures (e.g. neighbouring
  subcortical structures hiding the hypothalamic subunits). This matches the
  ordering already used by the `geom_brain()` / `as.data.frame()` path.

## ggseg.formats 0.0.3

### sf-optional atlas format

`sfheaders` joins Imports. **`sf` moves from Imports to Suggests.** The
package can now be installed without GDAL / GEOS / PROJ system libraries —
enabling wasm builds and air-gapped installs. Functions that genuinely need
sf (e.g. `validate_sf()`, `as.data.frame.ggseg_atlas()`, `plot.ggseg_atlas()`,
the `atlas_view_*` repositioning helpers) check `requireNamespace("sf")` at
entry and error with a clear pointer to `as_polygon_atlas()` if sf is
unavailable. The bundled `dk`, `aseg`, and `tracula` atlases still carry
their `sf` slots, so callers who have sf installed see no behavioural change.

- New `brain_polygons` representation: a nested tibble keyed by `label`, with a
  `geometry` list-column containing per-view, per-ring point coordinates
  (`view`, `x`, `y`, `group`, `subgroup`). Renderable directly by
  `geom_polygon()` via the `subgroup` aesthetic (which handles holes
  through `grid::pathGrob` even-odd fill).
- Geometry round-trips between sf and `brain_polygons` losslessly. The sf-side
  conversion uses `sfheaders` (pure Rcpp, no GDAL/GEOS/PROJ system libraries),
  enabling wasm builds and air-gapped installation paths. The low-level
  converters are internal; the public API is the atlas-level `as_sf_atlas()` /
  `as_polygon_atlas()` and the `atlas_sf()` / `atlas_polygons()` accessors.
- `validate_data_labels()` checks 2D label coverage against whichever 2D source
  is present (`sf` or `polygons`), preserving the same 80%/90% thresholds.
- New vignette `vignette("migrating-atlases")` — a three-line recipe for
  downstream atlas-package maintainers to migrate their `data/*.rda` to the
  sf-optional polygon format with `migrate_atlas_files()`.
- `as_polygon_atlas()` now aborts with an actionable message naming
  `migrate_atlas_files()` when it meets a still-sf-backed atlas on an install
  where `sf` is not available, instead of a generic "sf is required" error.

### Unified `geom` slot (breaking)

Atlas 2D geometry now lives in a single `atlas$data$geom` slot whose class
(`sf` or `brain_polygons`) determines the rendering path. The parallel `sf` and
`polygons` slots are gone — conversion between the two is lossless, so only one
representation is ever stored.

- New accessors: `atlas_geom()`, `atlas_polygons()`, `atlas_geometry_type()`,
  `is_atlas_sf()`, `is_atlas_polygon()`, `is_atlas_class()`. `atlas_sf()` now converts from the
  polygon representation when needed and is the single interception point for
  ggseg plotting. `atlas_geom()` falls back to a legacy `sf` slot, so atlases
  built before this change keep working. Reverse dependencies should call these
  accessors rather than reaching into `atlas$data`.
- `ggseg_data_cortical()` / `ggseg_data_subcortical()` /
  `ggseg_data_cerebellar()` / `ggseg_data_tract()` now take a single `geom`
  argument. A released `sf` argument is still accepted via `...` (converted to
  polygons via `sf_to_polygons()`) with a deprecation warning.
- `as_polygon_atlas()` / `as_sf_atlas()` set the single `geom` slot.
- `migrate_atlas_files()` rewrites atlases to the single `geom` slot
  (polygons by default; `keep_sf = TRUE` stores sf). It walks a package's
  `data/` directory and rewrites every `ggseg_atlas` `.rda`. Intended for
  downstream atlas-package maintainers across the ggsegverse ecosystem.

### Base-R `plot()` (breaking)

`plot.ggseg_atlas()` is reimplemented with base graphics
(`graphics::polygon()` / `graphics::polypath()`), and **`ggplot2` is dropped
from Imports** — the package no longer depends on ggplot2 for its own plotting.

- `plot()` now returns the atlas invisibly rather than a `ggplot` object; it is
  called for its side effect. Each spatially separate piece (e.g. a hemisphere
  surface or a slice) is drawn in its own panel, arranged in a near-square grid
  for a legible overview of the atlas. Code that captured the return value to
  add ggplot2 layers (`plot(atlas) + ...`) must be updated.
- The `show.legend` argument is removed; the base-R plot draws no legend. Extra
  arguments in `...` are forwarded to the underlying `polygon()` / `polypath()`
  primitives (e.g. `lwd`, `border`).
- `vdiffr` is dropped from Suggests; the plot tests no longer snapshot SVG.

### `atlas_palette()` (breaking)

- `atlas_palette()` now takes a `ggseg_atlas` object only (its first argument
  is `atlas`). Looking an atlas up by name string (e.g. `atlas_palette("dk")`)
  is no longer supported — pass the atlas, e.g. `atlas_palette(dk())`.

### Bundled SUIT cerebellar atlas

- New `suit()` bundled atlas — the SUIT cerebellar parcellation (lobules + deep
  nuclei) from ggsegSUIT, stored in the sf-optional polygon (`geom`) format with
  3D vertices (lobules) and meshes (nuclei). ggseg.formats now ships one atlas of
  each kind: `dk()` (cortical), `aseg()` (subcortical), `tracula()` (tract),
  `suit()` (cerebellar).

### Region geometry operations

- New `atlas_region_op()` combines two sets of region geometry with a boolean
  operation per view (`difference`, `intersection`, `union`, `symdifference`),
  writing the result to a new region. Boolean ops need a geometry engine, so
  this helper always requires `sf`; a polygon-only atlas is rehydrated for the
  operation and the result returned in polygon form.
- `atlas_region_contextual()` now operates on whichever 2D representation an
  atlas carries (`sf` and/or `polygons`) and keeps both in sync — it needs no
  `sf` for a polygon-only atlas. It also gains an `ignore.case` argument.
- The atlas manipulation helpers no longer leave a stale `polygons` slot behind
  a freshly rewritten `sf` slot; the two 2D representations stay consistent
  after every operation.

### sf-free view manipulation

- `atlas_context_remove()`, `atlas_view_remove()`, `atlas_view_keep()`,
  `atlas_view_remove_region()`, `atlas_view_remove_small()`,
  `atlas_view_gather()`, and `atlas_view_reorder()` now run on polygon-only
  atlases with no `sf` installed. Filtering, polygon area (shoelace), and view
  repositioning are implemented in pure R against the `brain_polygons`
  coordinate table; the polygon results match the sf path to floating-point
  precision. sf-backed atlases continue to use the existing sf code path
  unchanged.
- `atlas_views()` reads view names from `polygons` when `sf` is absent.
- `atlas_region_keep()` and `atlas_region_remove()` no longer drop 2D geometry
  on polygon-only atlases (they previously rebuilt from the `sf` slot only).
- View helpers now warn about "no 2D geometry" (rather than "no sf data") only
  when an atlas carries neither `sf` nor `polygons`.

### Lighter dependency tree

- Dropped the `dplyr` and `tidyr` Imports in favour of base-R equivalents,
  shrinking the recursive dependency tree from 32 to 20 packages (also removes
  `tibble`, `pillar`, `purrr`, `stringi`, `stringr`, `tidyselect`, `generics`,
  `magrittr` and more). Returned data objects keep the `tbl_df`/`tbl` classes
  so they continue to integrate with `tibble`/`dplyr` workflows, but `tibble`
  is no longer required at install time.
- `print()` for a `ggseg_atlas` now shows the first 10 core rows by default
  (atlases can have hundreds of regions); pass `n` to control how many rows
  print, e.g. `print(dk(), n = 50)`.

### Bug fixes

- `atlas_sf()` no longer re-sorts geometry rows alphabetically by `label`. The
  underlying `merge()` defaulted to `sort = TRUE`, which discarded the
  context-behind-core draw order established by the manipulation helpers, so
  contextual regions could draw on top of focus regions. The ordering is now
  preserved and re-applied after the join, matching `as.data.frame()`.
- `atlas_type()` can again guess the type of an atlas whose `type` is unset:
  `guess_type()` now reads views from the unified `$data` geometry slot instead
  of the legacy bare `$sf` slot, which a modern `ggseg_atlas` never populates
  (it previously always guessed `"subcortical"`).
- `read_atlas_files()` extracts the subject id by stripping the `subjects_dir`
  prefix by length rather than as a regular expression, so directories
  containing regex metacharacters (or a trailing slash) no longer yield the
  wrong subject.
- `read_freesurfer_table(measure = )` strips the `_<measure>` suffix literally
  from the end of each label instead of with an unanchored regex, so a label
  that contains the measure mid-string is no longer over-stripped.
- `atlas_palette()` given a non-atlas object now errors with a class-specific
  message instead of interpolating the whole object into "Could not find
  atlas".

### Documentation & internals

- Corrected the package-level help page: the title and `?ggseg.formats` alias
  are now derived from `DESCRIPTION` (previously titled "Plot brain
  segmentations with ggplot" and aliased as `ggseg`).
- Dropped the vestigial `utils::globalVariables()` registration, which no
  longer referenced any global used by the package.
- Added a package hex logo: the brain as atlas data — dk lobes traced as a
  sparse "connect-the-dots" network of vertices and edges, in a plum take on
  the ggsegverse house style. Reproducible via `data-raw/make_hex.R`.
- The package now passes the full `goodpractice` + tidyverse check suite as a
  CI hard gate, at 100% line coverage. Formatting is enforced with `air` and
  linting with `lintr`.

## ggseg.formats 0.0.2

### Deep cerebellar nuclei support

- `ggseg_data_cerebellar()` gains an optional `meshes` parameter for deep
  cerebellar structures (e.g. dentate, interposed, fastigial nuclei) that
  are not on the SUIT cortical surface. Surface regions use `vertices`
  (shared SUIT mesh), deep structures use individual `meshes` (like
  subcortical atlases).
- Validation now checks the union of `vertices` + `meshes` labels against
  core when both are present, rather than requiring each to cover all labels
  independently.
- `rebuild_atlas_data()` preserves cerebellar data type and handles mixed
  vertices + meshes correctly.

### Bug fixes

- `reposition_views()` now handles `sfc_GEOMETRY` (mixed geometry types) by
  casting to `MULTIPOLYGON` before coordinate operations.
- `atlas_view_gather()` is more robust against non-sf or empty sf data,
  preventing errors in subcortical and tract pipelines.

## ggseg.formats 0.0.1

Initial CRAN release. Extracts and formalises the atlas data structures that
were previously embedded in `ggseg` and `ggseg3d`.

### Unified `ggseg_atlas` S3 class

- `ggseg_atlas()` constructor with typed data containers for cortical,
  subcortical, tract, and cerebellar atlases.
- Type-checking predicates: `is_ggseg_atlas()`, `is_cortical_atlas()`,
  `is_subcortical_atlas()`, `is_tract_atlas()`, `is_cerebellar_atlas()`.
- Coercion with `as_ggseg_atlas()`, `as.data.frame()`, and `as.list()`
  methods.
- `plot()` method for quick atlas visualisation via ggplot2.

### Accessors

- `atlas_type()`, `atlas_regions()`, `atlas_labels()`, `atlas_palette()`,
  `atlas_sf()`, `atlas_vertices()`, `atlas_meshes()`, and `atlas_views()`
  for querying atlas contents without reaching into slots.

### Atlas manipulation

- Pipe-friendly region operations: `atlas_region_keep()`,
  `atlas_region_remove()`, `atlas_region_rename()`,
  `atlas_region_contextual()`.
- Metadata enrichment with `atlas_core_add()`.
- View management: `atlas_view_keep()`, `atlas_view_remove()`,
  `atlas_view_remove_region()`, `atlas_view_remove_small()`,
  `atlas_view_gather()`, `atlas_view_reorder()`.

### Bundled atlases

- Ships three ready-to-use atlases: `dk()` (Desikan-Killiany cortical),
  `aseg()` (FreeSurfer subcortical), and `tracula()` (white matter tracts).
- `get_brain_mesh()` and `get_cerebellar_mesh()` provide 3D surface meshes
  for rendering.

### Legacy conversion

- `convert_legacy_brain_atlas()` and `unify_legacy_atlases()` bridge old
  `ggseg`/`ggseg3d` atlas objects to the unified format.
- Deprecated wrappers (`brain_atlas()`, `brain_regions()`, etc.) ease
  migration from the old API.

### FreeSurfer I/O

- `read_freesurfer_stats()`, `read_atlas_files()`, and
  `read_freesurfer_table()` for reading FreeSurfer statistics into R.
