# Changelog

## ggseg.formats 0.0.4.9063

- [`labels_to_pattern()`](https://ggsegverse.github.io/ggseg.formats/reference/labels_to_pattern.md)
  refuses to return a pattern the regex engine cannot compile. Past
  about 2500 labels it built one anyway and the failure landed in the
  caller’s own [`grepl()`](https://rdrr.io/r/base/grep.html), which
  reports a bad pattern by printing the whole of it – over 30,000
  characters. \# ggseg.formats 0.0.4.9062

- The `selectors` example passes `pattern`, not `labels`. ggseg.extra
  renamed that argument in 1.9.9.9174, so the documented call warned.
  The return value now names both spellings, since this package’s own
  verbs still take `labels`.

## ggseg.formats 0.0.4.9061

- [`atlas_types()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_types.md)
  gains `from_volume`, splitting the vocabulary by where a type’s
  geometry comes from. `tract` is built from streamlines, the rest are
  delineated on a labelled volume, and consumers were each restating
  that subset for themselves.

## ggseg.formats 0.0.4.9060

- [`atlas_surface()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.md)
  and
  [`atlas_surfaces()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_templates.md)
  are renamed
  [`atlas_template()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.md)
  and
  [`atlas_templates()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_templates.md),
  with the old names deprecated. They returned `fsaverage5` or `suit`,
  which are templates; the surfaces a template has are `pial`, `white`,
  `inflated` and so on, so passing the result to a `surface` argument
  was a category error that read like the obvious thing to write.

## ggseg.formats 0.0.4.9059

- [`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)’s
  documentation named four of the five types and constructors; it now
  defers to
  [`atlas_types()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_types.md),
  and a test holds it there.

## ggseg.formats 0.0.4.9058

- Documentation corrections: the `ggseg_atlas` class is described as S7,
  the bundled atlases as shipping `brain_polygons` rather than sf, and
  the atlas type lists include `white_matter`.

## ggseg.formats 0.0.4.9057

- [`read_atlas_files()`](https://ggsegverse.github.io/ggseg.formats/reference/read_atlas_files.md)
  resolves the hemisphere per file rather than per match set. One
  `aseg.stats` alongside the `lh.`/`rh.` files sent every file down the
  unprefixed branch, so each cortical region came back twice under one
  name: on the bundled fixtures that is 34 duplicated `subject`/`label`
  pairs, which a join against an atlas would silently average across
  hemispheres. \# ggseg.formats 0.0.4.9056

- Deprecation warnings name
  [`as_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.md)
  rather than `convert_atlas()`. `convert_atlas()` is deliberately
  internal – its own documentation says the public door is
  [`as_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.md)
  – so a user following
  [`as_brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.md)’s
  advice got `object 'convert_atlas' not found`. The two
  legacy-conversion warnings also read “use
  [`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
  (use `convert_atlas()`)”, naming two functions and meaning a third.

## ggseg.formats 0.0.4.9054

- [`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.md)
  is built here from its source volume instead of being imported from
  ggsegSUIT, which was deprecated into this package and archived,
  leaving the one bundled atlas nobody could rebuild. Its regions,
  labels, palette and views are unchanged, and its deep nuclei occupy
  the same space to within 0.03 mm; the flatmap outlines are rebuilt and
  polished, which removes the voxel staircase the archived build had
  simplified away by other means. suit also stops being the only atlas
  carrying an S7 class frozen before `space` existed.

## ggseg.formats 0.0.4.9053

- [`aseg()`](https://ggsegverse.github.io/ggseg.formats/reference/aseg.md)
  reports its space as `mni305`. It is built from fsaverage5’s own aseg,
  so the meshes were always in that space and the declaration records it
  without moving a coordinate: the rebuilt atlas’s meshes, 2D geometry,
  core, palette and views are byte-identical to the previous build. It
  can now be combined with
  [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.md)
  in 3D, which `ggseg3d::add_atlas()` previously refused for want of a
  recorded space. Needs ggseg.extra \>= 1.9.9.9173.

## ggseg.formats 0.0.4.9052

- [`atlas_spaces()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_spaces.md)
  no longer offers `"suit"`. It was never set or read as a space: a
  cerebellar atlas stores vertex indices into the SUIT flatmap, so it
  reports
  [`atlas_surface()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.md)
  instead, and the frame its mesh sits in is recorded on the mesh by
  [`get_mesh_space()`](https://ggsegverse.github.io/ggseg.formats/reference/set_mesh_space.md).
  The token appeared in both vocabularies at once, which is what kept
  the rule ambiguous.

## ggseg.formats 0.0.4.9051

- The three bundled atlases were rebuilt against the published
  ggseg.extra pipeline, so they no longer carry geometry from the
  hand-run scripts that predate it. Every region, label, palette entry
  and view name is unchanged; only the outlines moved.
  [`dk()`](https://ggsegverse.github.io/ggseg.formats/reference/dk.md)
  draws `lh_cuneus` in the superior view and
  [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.md)
  draws the acoustic radiations in the coronal view, neither of which
  the previous build reached. Outlines are denser throughout, from
  `keep = 0.25`; the previous `keep = 0.2` was passed to
  `atlas_smooth()`, which has not accepted it since the argument moved
  to `atlas_polish()`, so that step had been failing rather than
  simplifying.
- `make_aseg_atlas.R` prunes the cerebellum from the coronal view again.
  It asked for the view by the name `coronal`, but the pipeline numbers
  its slabs, so the prune matched nothing and the rebuilt atlas drew
  cerebellar cortex across the panel the other structures share. The
  view is now matched by prefix and the match asserted.
- [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.md)
  records its space as `mni305`. Its centerlines move about 15.5 mm in y
  and 10.5 mm in z into the surface frame, so a saved 3D figure
  combining it with a cortical atlas will shift; the combination was
  already permitted, and is now correctly aligned.

## ggseg.formats 0.0.4.9050

- An atlas keeps the space it was built in when a verb rebuilds it.
  [`atlas_space()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_space.md)
  was added in 0.0.4.9047 but only the constructor carried it, so
  [`atlas_region_remove()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md),
  [`atlas_core_add()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core_add.md),
  [`atlas_relabel()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_relabel.md)
  and every other verb returned an atlas with the space dropped, and
  `ggseg3d::add_atlas()` then refused to combine anatomy that had never
  moved.
- [`atlas_surface()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.md)
  reports the surface a vertex-based atlas is drawn on: `fsaverage5` for
  cortical atlases, `suit` for cerebellar ones, and `NULL` for
  subcortical and tract atlases, which carry their own meshes and
  centerlines and have a space rather than a surface. There is one
  flatmap per structure, so the surface follows from the type rather
  than being recorded per atlas.
  [`atlas_surfaces()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_templates.md)
  lists them.

## ggseg.formats 0.0.4.9049

- [`warn_unmatched_atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/warn_unmatched_atlas_data.md)
  no longer reports every row as unmatched when the atlas or the data is
  an `sf` object. `[` on `sf` keeps the geometry column whatever is
  asked for, so the comparison key matched nothing. The message also no
  longer says the rows are not drawn, which was untrue for
  `brain_join()`, whose caller keeps them.

## ggseg.formats 0.0.4.9048

- [`join_atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/join_atlas_data.md)
  drops a `data` column the atlas already defines and keeps the atlas’s,
  instead of renaming the atlas’s to `atlas_<name>`. A caller’s `hemi`
  column used to leave the atlas’s unreachable under the name every
  plotting argument means by it.
- [`warn_unmatched_atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/warn_unmatched_atlas_data.md)
  is exported, so a package joining atlas geometry its own way reports
  an unmatched row in the same words and under the same condition class
  as
  [`join_atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/join_atlas_data.md)
  does.

## ggseg.formats 0.0.4.9047

- A view pattern that is not a valid regular expression is refused by
  name, the way a region pattern already was.
  `atlas_view_keep(atlas, "axial_[", match = "pattern")` surfaced a bare
  regex-compilation error naming neither `views` nor `match`. \#
  ggseg.formats 0.0.4.9046

- [`atlas_space()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_space.md)
  and
  [`atlas_spaces()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_spaces.md)
  record which coordinate space an atlas’s geometry is in, so two
  atlases can be checked before being drawn in one scene. `NULL` means
  unrecorded, which is what every atlas built before this says.

## ggseg.formats 0.0.4.9045

- [`require_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/require_sf.md)
  is exported, with an `alternative` argument for the caller’s own
  sf-free route. ggseg carried its own copy; the rule it enforces – a
  function handing back an `sf` object requires sf – is the same in
  both.

## ggseg.formats 0.0.4.9044

- [`draw_context_first()`](https://ggsegverse.github.io/ggseg.formats/reference/draw_context_first.md)
  is exported: the row reordering that puts contextual geometry behind
  the parcels, which ggseg carried its own copy of. Renamed from the
  internal `order_context_behind()`, whose name described the result
  while its body described the row order.

## ggseg.formats 0.0.4.9043

- Contextual geometry is decided by the atlas, not by the label’s name.
  `core` is the list of parcels, so a label carrying geometry with no
  `core` row is backdrop; the reserved backdrop names are no longer
  consulted when colouring or ordering. Nothing an atlas draws changes –
  all 120 atlas objects in the published packages produce a
  byte-identical palette – but a parcel named like a backdrop can no
  longer be demoted, and backdrop a third-party atlas named something
  else is no longer coloured as a parcel.

- Building an atlas whose `core` holds contextual geometry now says so,
  naming the rows. `core` is the list of parcels, so backdrop inside it
  is coloured and ordered as one. The message is raised for the atlas
  author at construction and never reaches the user of a published
  atlas.

## ggseg.formats 0.0.4.9042

### Breaking changes

- [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.md)’s
  core column `group` is now `tract_group`. `group` is ggplot2’s, and
  `ggseg` assigns it per polygon feature, so the tract classification
  could not survive being drawn – the 2D path already renamed it to
  `.group` to get it out of the way. Read it as
  `atlas_core(tracula())$tract_group`.
- [`atlas_core_add()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core_add.md)
  refuses a column named `x`, `y`, `group`, `subgroup`, `PANEL` or
  `flipped_aes`. Those belong to the plotting packages, and a
  classification under one of those names is overwritten at draw time
  rather than drawn.

### New features

- [`join_atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/join_atlas_data.md)
  and
  [`resolve_join_keys()`](https://ggsegverse.github.io/ggseg.formats/reference/resolve_join_keys.md)
  put the rule for joining a caller’s data onto an atlas in one place,
  so every plotting package agrees. `label` is taken alone when present,
  since it is unique and the other keys can only remove matches;
  otherwise `region` and `hemi`. Rows matching no atlas row are reported
  by an anti-join over every key rather than dropped in silence, and a
  column the atlas already defines keeps the caller’s name while the
  atlas’s moves to `atlas_<name>`.

## ggseg.formats 0.0.4.9041

- The `hemi` vocabulary and its source spellings are each written once
  internally, so the three validators that enforce them cannot disagree
  about what `mid` means.
- Breaking, with a deprecation path: the atlas type `"wm"` is now
  `"white_matter"`, because the abbreviation reads as jargon next to
  `tract` and hides exactly the distinction a reader needs.
  [`ggseg_data_wm()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_white_matter.md)
  and
  [`is_wm_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  are deprecated in favour of
  [`ggseg_data_white_matter()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_white_matter.md)
  and
  [`is_white_matter_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md),
  and `type = "wm"` is repaired with a deprecation warning on
  construction and on every legacy conversion path. No published atlas
  carried the old spelling – all 109 objects were read to check – so
  nothing on r-universe needs rebuilding.
- [`assert_atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/assert_atlas_core.md)
  applies the schema rules
  [`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
  enforces on `core` without building an atlas, and
  [`atlas_types()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_types.md)
  is exported, so a caller can read the type vocabulary rather than copy
  it.
- [`brain_join_keys()`](https://ggsegverse.github.io/ggseg.formats/reference/brain_join_keys.md)
  states the columns user data joins an atlas on, so `ggseg` and
  `ggseg3d` match data the same way instead of each spelling the
  vocabulary out.
- `df_nest()` groups the rows in one pass instead of scanning and
  subsetting the whole table once per key.
  [`atlas_prune_weak()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  on a 1000-label atlas goes 30.0 s -\> 10.5 s, and the view verbs 2-4x,
  because every re-pack went through it.
- An `NA` key no longer corrupts the nested geometry. `df[[key]] == k`
  is `NA` for an `NA` key and an `NA` index yields a row of `NA`s, so
  the `NA` row leaked into its neighbour’s group as an all-`NA` row AND
  the `NA` group came back as every row filled with `NA`.
- [`aggregate_brain_values()`](https://ggsegverse.github.io/ggseg.formats/reference/aggregate_brain_values.md)
  keys on [`match()`](https://rdrr.io/r/base/match.html) indices rather
  than pasted values, so an `NA` key stays distinct from one spelled
  `"NA"` and two numeric keys that print alike stay distinct. That rule
  is now written once, as `df_key()`, shared with the polygon ops rather
  than spelled out twice.

### Bug fixes

- A legacy cerebellar 3D atlas keeps its deep-nucleus meshes.
  `cerebellar` was missing from the mesh-bearing types, so the meshes
  were dropped in silence rather than carried across.

- Legacy upgrade paths handle `cerebellar` and `wm` atlases. Three
  separate type-to-payload maps knew only three of the five
  [`atlas_types()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_types.md),
  so `convert_legacy_brain_atlas(atlas_2d = suit())` blamed the data and
  a legacy list cerebellar atlas aborted with “Unknown atlas type”.

- [`convert_legacy_brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/convert_legacy_brain_atlas.md)
  keeps a 2D atlas’s per-region `meshes`, which a cerebellar atlas
  stores its deep nuclei in.

- Legacy tract atlases convert again: the legacy mesh converter dropped
  `metadata`, where the centerline lives, so every one aborted with “No
  valid centerlines could be extracted from meshes”.

- [`set_atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_core.md)
  clears the palette when no label survives the re-key, instead of
  keeping a zero-length named one.
  [`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md)
  and [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html)
  only test `!is.null()`, so the empty palette wrote `colour = NA` for
  every region.

- [`read_freesurfer_table()`](https://ggsegverse.github.io/ggseg.formats/reference/read_freesurfer_table.md)
  refuses a repeated column name instead of dropping its values, and
  says why `check.names` cannot be passed through `...`.

- [`read_freesurfer_table()`](https://ggsegverse.github.io/ggseg.formats/reference/read_freesurfer_table.md)
  keeps the dots in a label. It rewrote every dot to a dash to undo
  [`read.table()`](https://rdrr.io/r/utils/read.table.html)’s mangling,
  which destroyed all 42
  [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.md)
  labels and left the stats table joining to nothing.

- [`ggseg_data_tract()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_tract.md)
  names a centerline of fewer than two points, instead of aborting with
  `subscript out of bounds` from the tangent computation.

- [`atlas_region_rename()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  warns when its `pattern` selects no row, for a function `replacement`
  as well as a string.

- [`migrate_atlas_hemi()`](https://ggsegverse.github.io/ggseg.formats/reference/migrate_atlas_hemi.md)
  names a `core` carrying no `hemi` column, instead of aborting with a
  recycling error from the assignment.

- [`atlas_view_keep()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md)
  on an sf atlas requires `sf` where it needs it, as
  [`atlas_view_remove()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md)
  already did, rather than part-way through the call.

- [`atlas_prune_weak()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  prunes a label holding regex metacharacters. The views it ruled out
  kept `lh_V5-MT+_L` (ggsegBrainnetome) silently, and a label with an
  unbalanced `(` aborted.

- [`atlas_prune_weak()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  no longer re-walks every view once per label: it prunes once per view,
  in batches, and sums areas by key.
  [`dk()`](https://ggsegverse.github.io/ggseg.formats/reference/dk.md)
  3.2 s -\> 0.3 s, `ggsegBrainnetome` (246 labels) 59 s -\> 1.4 s. Cost
  still grows with the atlas; it is the per-label repetition that is
  gone.

- [`atlas_prune_region()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  warns when its `pattern` selects no region, instead of returning the
  atlas untouched. A label is the obvious thing to pass, and
  `lh_V5-MT+_L` reads its `+` as a quantifier, so the call did nothing
  in silence. A pattern the regex engine cannot compile now names
  itself, rather than surfacing a bare engine error.

- `polygon_geometry_areas()` keeps an `NA` label distinct from one
  spelled `"NA"`; they shared a key and so shared their summed area,
  which could carry a region past an
  [`atlas_prune_small()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  cut. `polygons_remove_small()` and `polygons_remove_small_pieces()`
  now key on the same [`match()`](https://rdrr.io/r/base/match.html)
  indices, so all three agree.

- [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.md)
  is no longer mirrored left-to-right in 3D. Its cached build artefact
  predated the fix that reads `.trk` streamlines into RAS world
  millimetres, so every tract sat on the opposite side of the midline
  from the hemisphere it was labelled. 2D was unaffected. Rebuilding
  also clears the whole cache now, step 1 included, so a stale artefact
  cannot survive a rebuild again.

### New features

- [`atlas_region_remove()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md),
  [`atlas_region_keep()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md),
  [`atlas_region_rename()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  and
  [`atlas_prune_region()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  take `ignore.case`, as
  [`atlas_region_contextual()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  already did. An exported signature change; the default `TRUE` keeps
  current behaviour, and `FALSE` matches labels that differ only in case
  without relying on locale-dependent folding.
- [`labels_to_pattern()`](https://ggsegverse.github.io/ggseg.formats/reference/labels_to_pattern.md)
  is exported, for matching labels literally where a verb takes a
  pattern.
- [`aggregate_brain_values()`](https://ggsegverse.github.io/ggseg.formats/reference/aggregate_brain_values.md)
  and
  [`warn_collapsed_rows()`](https://ggsegverse.github.io/ggseg.formats/reference/warn_collapsed_rows.md)
  are exported. They move here from ggseg, so ggseg3d can collapse
  several data rows per region with one shared implementation instead of
  letting the last row win.

### Breaking changes

- A published 2.x atlas that ships a legacy `hemi` spelling upgrades
  again.
  [`as_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.md)
  repaired `core` on one of its two paths only, so six atlas objects in
  four packages – three cerebellar atlases in ggsegCraddock, one in
  ggsegMcalt, `aal3_cerebellum` in ggsegAal, and ggsegDemoatlas –
  stopped converting at all.
- [`set_atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_geom.md)
  on a pre-2.0 atlas no longer discards the write. The geometry it wrote
  was shadowed by the atlas’s own top-level `sf`, which won back at the
  next coercion.
- A `wm` atlas can no longer be built with a subcortical payload. S7
  runs the validator while a two-level subclass still carries its
  parent’s class, so the type it checked against was the parent’s.
- [`as.list()`](https://rdrr.io/r/base/list.html) keeps `provenance`,
  which the documented legacy-copy recipe
  `structure(as.list(a), class = ...)` was dropping.
- Requires R \>= 4.2, which is S7 1.0.0’s own floor.
- Every atlas records the schema version it was built against.
  [`atlas_schema()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.md)
  reads it,
  [`atlas_schema_version()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.md)
  is what the installed package builds, and
  [`as_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.md)
  upgrades a stale one by rebuilding it through the current constructor
  – no source data, no geometry recomputed. This exists because a
  serialized S7 object carries a frozen copy of its class: add a
  property and an atlas built earlier does not merely lack it, reading
  it is an error while
  [`S7::validate()`](https://rconsortium.github.io/S7/reference/validate.html)
  still passes against the frozen validator.
  [`assert_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/assert_ggseg_atlas.md)
  now refuses a stale atlas and says how to upgrade it.
- An atlas is now an S7 object, not a classed list, and `$` is no longer
  part of its interface. `atlas$core` is an error; use
  [`atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core.md).
  Every property has an accessor, and the accessors work on atlases
  built by older releases as well as this one.
- [`atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core.md),
  [`atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_data.md)
  and
  [`atlas_name()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_name.md)
  are new. There was no supported way to reach the core table before,
  which is why `$core` was so widely used.
- `type` is read-only and computed from the class, so it can no longer
  disagree with the class or the payload. Use
  [`set_atlas_type()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_type.md)
  to retype.
- Assigning to a property validates.
  `atlas@core <- <table with duplicated labels>` is an error where the
  list accepted it in silence. A multi-slot edit must land in one step
  via
  [`S7::props()`](https://rconsortium.github.io/S7/reference/props.html),
  because the validator spans properties.
- [`as_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.md)
  upgrades a legacy list atlas to the S7 object. No source data is
  needed and no geometry is recomputed, so a published atlas can be
  converted without rebuilding it.
- The closed `hemi` vocabulary is now an invariant of the class, not
  only a check in the constructor: an atlas cannot be assigned a `hemi`
  outside `left`/`right`/`midline`/`NA` at any point. The legacy
  spellings – `vermis`, `middle`, `lh`, `rh` – are still accepted as
  *input* and normalised on the way in, which is what keeps the
  published atlases that ship them loading.
- [`set_atlas_name()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_name.md),
  [`set_atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_geom.md)
  and
  [`set_atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_core.md)
  are new, and
  [`has_atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.md),
  [`has_atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.md),
  [`has_atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.md),
  [`has_atlas_centerlines()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.md)
  and
  [`has_atlas_3d()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.md)
  answer which geometry an atlas carries. Converting the consumer
  packages found these by what they forced: every one of them was a
  place a package had to reach past the accessors to write geometry,
  rename an atlas, or ask whether there was anything to draw in 3D.
- [`set_atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_core.md)
  takes the palette alongside the core table, because the two are keyed
  on the same labels and the validator spans properties. It also keeps
  S7 an implementation detail: an atlas-editing package no longer needs
  `Imports: S7` to make a paired edit.
- Requires S7 \>= 1.0.0. The 1.0.0 release stores a shared reference to
  a class rather than copying it into every object, which makes a
  serialized atlas dramatically smaller – a toy object that took ~152 KB
  under 0.2.2 takes about 1 KB.
- [`as_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.md)
  is what a package should call on an atlas it was handed: it answers
  for every representation an atlas arrives in and returns the current
  one, so downstream code has a single kind of object to reason about.
  It now takes `arg` and `call`, names the caller’s own argument in an
  error, and raises `ggseg.formats_not_atlas` or
  `ggseg.formats_invalid_atlas` so the two failures can be told apart.
  [`assert_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/assert_ggseg_atlas.md)
  checks and hands back whatever it was given, which is how a legacy
  list reached
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) in
  `brain_join()`. The S3 dispatch behind the conversion is now internal:
  nothing outside this package ever registered a method, and the atlas
  types are a closed set.
- [`print()`](https://rdrr.io/r/base/print.html),
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html),
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html),
  [`as.list()`](https://rdrr.io/r/base/list.html) and
  [`names()`](https://rdrr.io/r/base/names.html) reach a legacy list
  atlas again. A package cannot register an S7 method on a base generic
  *and* an S3 method on the same generic: with the S7 method present,
  the `S3method()` directive lands in the package’s own method table and
  never reaches base’s, where dispatch looks.
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) on a
  published atlas fell through to
  [`plot.default()`](https://rdrr.io/r/graphics/plot.default.html) and
  failed; [`print()`](https://rdrr.io/r/base/print.html) dumped 520
  lines of raw list where it had shown a 22-line summary. Every
  base-generic method is now registered with
  [`S7::method()`](https://rconsortium.github.io/S7/reference/method.html)
  in `R/zzz_methods.R`, against both the S7 class and the S3 class, so
  one set of methods serves the S7 object and the legacy list
  identically. S3 and S7 registrations must not be mixed on one generic:
  with an S7 method present, an `S3method()` directive for the same
  generic lands in the package’s own method table and `load_all()`
  aborts.
- Every setter works on a legacy list atlas again. They reached their
  slot with `@`, which on a tagged list makes R try S4 semantics and
  fail with `"cortical_atlas" is not a defined class`, so five of the
  six were broken for exactly the atlases every atlas package still
  ships.
- `set_atlas_palette(atlas, NULL)` clears the palette. A palette-less
  atlas is a state the class allows, so the setter can now produce it.
- [`migrate_atlas_hemi()`](https://ggsegverse.github.io/ggseg.formats/reference/migrate_atlas_hemi.md)
  therefore repairs legacy list atlases only, which is the only kind
  that can carry a legacy spelling.
- A structurally invalid atlas can no longer be constructed.
  [`assert_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/assert_ggseg_atlas.md),
  `validate_ggseg_atlas()` and
  [`is_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  therefore apply to legacy list atlases.
- [`atlas_prune_region()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  and
  [`atlas_prune_small()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  scope `views` by whole view name, case-insensitively, rather than as a
  regular expression, and gain `match = "pattern"` for the old
  behaviour. This is the same change the view verbs got, applied to the
  argument that scopes a prune.
- [`atlas_view_remove()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md)
  and
  [`atlas_view_keep()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md)
  match `views` as whole view names, case-insensitively, rather than as
  a regular expression. A name inside another view’s name no longer
  takes both views with it. Pass `match = "pattern"` for the old
  behaviour. `"a|b"` still means `c("a", "b")`.
- The bundled
  [`aseg()`](https://ggsegverse.github.io/ggseg.formats/reference/aseg.md)
  atlas is rebuilt. Its 29 labels and 18 regions are unchanged, but it
  now carries three views rather than seven: `axial_2`, `coronal_2` and
  `sagittal_left`, one per plane. `axial_3` through `axial_6`,
  `coronal_1` and `sagittal` are gone. Every structure still appears –
  the dropped views repeated what these three show, one of them being
  the best view of no structure at all. Code naming an aseg view must be
  updated; code that does not name views is unaffected.
- [`aseg()`](https://ggsegverse.github.io/ggseg.formats/reference/aseg.md)
  now reports `midline` as well as `left` and `right`. Structures on the
  midline, such as the brain stem, were previously forced to a side.
- The rebuild preserves the sulci: the cortex backdrop keeps 67 enclosed
  rings where it kept 25, because `ggseg.extra` no longer smooths with a
  morphological close by default, which filled every hole narrower than
  the smoothing distance, and no longer closes gaps across a label the
  build excluded from smoothing.

### New features

- [`brain_mesh()`](https://ggsegverse.github.io/ggseg.formats/reference/brain_mesh.md)
  assembles vertices, faces and a
  [`mesh_space()`](https://ggsegverse.github.io/ggseg.formats/reference/mesh_space.md)
  into one object, requiring the face index base to be declared and
  checking the faces actually count from it. Four build scripts across
  the ecosystem each decided that base independently, which is why
  `ggseg.formats` inflated surfaces are 0-based and `ggseg.meshes`
  cortical surfaces are 1-based.

- [`mesh_space()`](https://ggsegverse.github.io/ggseg.formats/reference/mesh_space.md)
  records what a mesh’s coordinates mean: its vertex space, hemisphere,
  whether the coordinates are anatomical, and a 4x4 affine to MNI305.
  Attached with
  [`set_mesh_space()`](https://ggsegverse.github.io/ggseg.formats/reference/set_mesh_space.md),
  read with
  [`get_mesh_space()`](https://ggsegverse.github.io/ggseg.formats/reference/set_mesh_space.md).
  Consumers previously inferred these from which package a mesh came
  from, and a mesh inferred wrongly still renders.

- [`atlas_views_empty()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views_empty.md)
  reports the views an atlas has that draw no region, mirroring
  [`atlas_undrawn()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_undrawn.md).
  It reports rather than removes;
  `ggseg.extra::atlas_view_remove_empty()` acts on the answer.

- `"wm"` is a fifth atlas type, for white-matter atlases built from a
  label map. A white-matter atlas stores what a subcortical one stores –
  polygons for the slab views and a mesh per structure – and is drawn
  the same way, so it carries `subcortical_atlas` in its class vector
  and every method written for that applies unchanged.
  [`ggseg_data_wm()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_white_matter.md)
  and
  [`is_wm_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  come with it. Tract atlases stay separate: they carry centerlines,
  which a white-matter label map has none of.

### Minor changes

- [`relabel_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_relabel.md)
  is renamed
  [`atlas_relabel()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_relabel.md).
  It was the one function acting on an atlas whose name did not begin
  `atlas_`, so it never appeared when completing `atlas_` and was
  effectively unfindable. The old name still works and warns.

- [`atlas_context()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_context.md),
  [`atlas_provenance()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_provenance.md),
  [`atlas_region_semantics()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_region_semantics.md)
  and
  [`atlas_plot_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_plot_palette.md)
  join the `atlas accessors` family, so they are listed with the other
  read-only accessors in the reference index and in each other’s
  `See also`.

- [`atlas_view_remove_region()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  and
  [`atlas_view_remove_small()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  are renamed
  [`atlas_prune_region()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  and
  [`atlas_prune_small()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md),
  joining
  [`atlas_prune_weak()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md).
  None of the three removes a view, which the old `atlas_view_*` names
  implied – the region stays in `core` and only its depiction goes. The
  old names still work and warn, pointing at the new ones; they will be
  removed in a future release.
  [`atlas_view_remove()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md),
  [`atlas_view_keep()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md),
  [`atlas_view_reorder()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md)
  and
  [`atlas_view_gather()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md)
  are unchanged: those do act on views.

- [`atlas_view_select()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  is renamed
  [`atlas_prune_weak()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md).
  The old name read as the verb for choosing which views an atlas keeps
  — which is
  [`atlas_view_keep()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md)
  — rather than for choosing, per region, which views draw it.
  [`atlas_view_select()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  still works and warns, pointing at the new name; it will be removed in
  a future release.

### Documentation

- The manipulation verbs are documented in four help topics rather than
  one, split by what each group acts on: `region_manipulation` (which
  regions the atlas has), `view_manipulation` (which views exist, and
  where they sit), `drawing_manipulation` (which regions are drawn
  inside a view) and
  [`atlas_core_add()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core_add.md).
  [`atlas_prune_region()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md),
  [`atlas_prune_small()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  and
  [`atlas_prune_weak()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  prune depictions and add no views, which the shared page had filed
  under view manipulation alongside the verbs that do.
  [`?atlas_manipulation`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_manipulation.md)
  still resolves, now as an overview.

### ggseg.formats (development version)

#### New features

- The `core` schema’s three name columns have a stated contract, in
  [`?core_contract`](https://ggsegverse.github.io/ggseg.formats/reference/core_contract.md).
  `label` is the canonical key, `display` is the best human-readable
  name, and `region` is a grouping key derived from `display`.

- [`atlas_region_semantics()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_region_semantics.md)
  answers whether an atlas’s `region` aggregates across hemispheres. Two
  conventions are in use across the library and both are correct for
  their source: a parcellation that names structures anatomically shares
  a name between the sides, and one that numbers its parcels does not –
  `region_0001` and `region_0002` are two parcels, not one structure
  seen twice, and no hemisphere-free name exists to recover. Consumers
  had no way to ask which they had short of testing for it.

- [`context()`](https://ggsegverse.github.io/ggseg.formats/reference/selectors.md)
  and
  [`regions()`](https://ggsegverse.github.io/ggseg.formats/reference/selectors.md)
  select an atlas’s backdrop, or its parcels, anywhere a geometry verb
  takes `labels` or `exclude`. Build scripts had been writing
  `"^cortex"` by hand, which is a guess about what the pipeline named
  the backdrop: measured across the library, it misses the backdrop in
  109 of the 121 objects that have one, and a pattern matching nothing
  is silent.
  [`atlas_prune_small()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  and
  [`atlas_region_op()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)’s
  `x` and `y` resolve a function selector now, as the `ggseg.extra`
  verbs already did.

- [`atlas_context()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_context.md)
  returns the labels an atlas draws but does not treat as regions – the
  anatomical backdrop. Callers had been matching on names, and
  `"^cortex"` silently matched nothing for as long as a pipeline bug
  left the backdrop undrawn.

- [`migrate_atlas_hemi()`](https://ggsegverse.github.io/ggseg.formats/reference/migrate_atlas_hemi.md)
  maps the legacy `hemi` spellings onto the vocabulary: `"middle"` and
  `"vermis"` both mean `"midline"`. An atlas carrying one cannot be
  constructed, so no verb that validates can reach it; this repairs
  `core` directly for that reason.

- [`migrate_atlas_display()`](https://ggsegverse.github.io/ggseg.formats/reference/migrate_atlas_display.md)
  gives an atlas built before `display` existed its display names,
  recovering the source’s own name from the label. A curated name is
  never replaced: `dk` publishes “banks of superior temporal sulcus” for
  `lh_bankssts`, which no stripping would recover. Verified against
  every atlas in the library that already carries the column – 1996
  rows, no disagreement – so the 108 objects that lack it do not need
  rebuilding.

- [`attach_sfc()`](https://ggsegverse.github.io/ggseg.formats/reference/attach_sfc.md)
  and
  [`reorder_sfc()`](https://ggsegverse.github.io/ggseg.formats/reference/reorder_sfc.md)
  are exported. They are the seam that lets a data frame carry `sf`
  geometry without `sf` installed: attribute-space work happens with the
  geometry detached, and these put it back.
  [`merge()`](https://rdrr.io/r/base/merge.html),
  [`cbind()`](https://rdrr.io/r/base/cbind.html), `[` and dplyr’s joins
  each drop a different part of the `sf` representation when `sf` is not
  loaded, and `tibble` rejects an `sfc` column outright, so a consumer
  doing its own joins needs them.

- An atlas can record how it was built (requires
  `ggseg.formats >= 0.0.4.9014`).
  [`set_atlas_provenance()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_provenance.md)
  attaches a build record and
  [`atlas_provenance()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_provenance.md)
  reads it back;
  [`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
  takes it as an argument so every verb that reshapes an atlas preserves
  it. The record must say what built the atlas (`pipeline`) and when
  (`created`). Purely additive: an atlas without one is unchanged, so
  every stored atlas still round-trips through the constructor
  identically.

- [`?ggseg_atlas`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
  now states why the `type` vocabulary is closed. Adding an atlas of an
  existing type is open; adding a type is a discussion with the
  maintainers, because a type implies a rendering contract in both
  renderers.

#### Bug fixes

- [`atlas_prune_weak()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  no longer errors on an atlas with a view that draws only context. Such
  a view contributes no column to the scoring matrix, which was then
  indexed by every declared view. It now scores zero and is dropped, as
  is any view the selection empties of regions.

#### Breaking changes

- `atlas_prune_small(scope = "piece")` keeps a region’s largest piece
  anywhere in the atlas, where it kept the largest in each view. A
  region whose only piece in one view is a speck of a few square units
  now loses it, because the same region is still drawn properly in
  another view and the guard exists so no region disappears, not so
  every view keeps something. An atlas built with this verb may draw
  fewer specks than it did.

- `core$hemi` is a closed vocabulary: `"left"`, `"right"`, `"midline"`,
  or `NA` where a side does not apply. Anything else is an error at
  construction, because `hemi` is what plots filter and facet on, so an
  unrecognised spelling silently drops rows rather than failing. A finer
  distinction than side belongs in a column of its own.

  `suit` records the vermis as `"midline"`; its labels keep the upstream
  `vermis_` spelling, since `label` is the join key. Legacy atlases are
  normalised on conversion: `"mid"`, `"middle"` and `"vermis"` all
  become `"midline"`, and the subcortical marker `"subcort"` becomes
  `NA` – that format never recorded which side those rows were on.

- New
  [`atlas_hemi()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_hemi.md),
  completing the core-column accessors.

- The `core` column holding the long-form display name is `display`,
  read with
  [`atlas_display()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_display.md).
  It was briefly called `names` during development, which collided with
  [`names()`](https://rdrr.io/r/base/names.html); since that spelling
  was never released there is no `atlas_names()` and no migration path.
  The bundled atlases are rebuilt.

- `region` is now a short, hemisphere-free key derived from `label`
  (`"bankssts"`), not a long-form display name. `label` is unchanged.
  Translate your own tables with the new
  [`legacy_region_map()`](https://ggsegverse.github.io/ggseg.formats/reference/legacy_region_map.md);
  see
  [`vignette("migrating-atlases")`](https://ggsegverse.github.io/ggseg.formats/articles/migrating-atlases.md).

  ``` r

  my_data$region <- unname(legacy_region_map(dk())[my_data$region])
  ```

- Every verb that takes a pattern matches it against `label` by default.
  [`atlas_region_remove()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md),
  [`atlas_region_keep()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md),
  [`atlas_region_contextual()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  and
  [`atlas_region_rename()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  matched `region`;
  [`atlas_region_op()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md),
  [`atlas_prune_region()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  and
  [`atlas_structure_reorder()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_structure_reorder.md)
  already matched `label`. `label` is the identifier that is unique
  within an atlas and stable across them. A pattern written for a region
  spelling that differs from its label, such as `"brain stem"` for
  `Brain-Stem`, now needs `match_on = "region"`.

  [`atlas_region_rename()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  picks its rows by the matched column and always edits the region text
  those rows already have, so renames can be chained
  (`atlas_region_rename(atlas, "Left-", "") |> atlas_region_rename("-", " ")`).
  Matching on `label` used to rebuild the region from the label. Pass a
  function to set a region outright
  (`atlas_region_rename(atlas, "^Brain-Stem$", \(region) "brainstem")`);
  a string that matches labels but changes no region now warns.

- [`atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.md),
  [`atlas_labels()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_labels.md)
  and
  [`atlas_display()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_display.md)
  return their `core` column unchanged — one per `core` row, in row
  order, repeats and `NA`s kept — instead of a sorted set of unique
  values, so the three are now row-aligned. `sort(unique(x))` recovers
  the old value.
  [`atlas_views()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views.md)
  is unchanged.

- **Duplicate `core$label` values are now an error** from
  [`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
  and
  [`brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md),
  naming the duplicates. `label` is the key the palette and every
  geometry slot join on. Read paths stay forgiving: legacy conversion
  collapses alias rows with a warning, and class predicates still return
  `FALSE` silently.

- [`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
  no longer rejects an atlas whose 2D geometry covers fewer than 80% of
  `core` labels. Partial coverage is normal — no single view holds every
  structure — so every single-view subset of an atlas is now valid and
  plottable. Coverage below 90% warns, for information only; the
  construction-time gate lives in ggseg.extra.

- `display` is part of the `core` schema and
  [`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.md)
  gains it. A non-character `display` is an error; a missing one only
  informs the atlas author once per session at construction, so
  plotting, accessing or class-checking an older atlas package stays
  silent.

- [`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
  warns when `core$label` is not unique, since the palette and every
  geometry slot are joined on it (ggseg3d#55).

- [`aseg()`](https://ggsegverse.github.io/ggseg.formats/reference/aseg.md)
  drops its alias rows (`core` 47 to 29 rows, `"Thalamus Proper"` gone),
  gains the `diencephalon` and `corpus callosum`/`ventricle` `structure`
  levels, and leaves no region unclassified.

- [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.md)
  labels carry the `.bbr.prep` suffix again, as FreeSurfer emits it;
  stripping it in 0.0.4.9001 broke every join and palette. The
  suffix-free name moved to a new `label_short` column.

#### Atlas data

- The bundled atlases were rebuilt with lighter geometry, shrinking
  `R/sysdata.rda` from 3.4 MB to 2.1 MB, and
  [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.md)
  from anatomical slabs. Figures are visually unchanged.

#### New features

- New
  [`legacy_region_map()`](https://ggsegverse.github.io/ggseg.formats/reference/legacy_region_map.md)
  gives the pre-0.1.0 `region` to current `region` mapping for a bundled
  atlas.
- New accessors
  [`atlas_display()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_display.md),
  [`atlas_centerlines()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_centerlines.md)
  and
  [`atlas_plot_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_plot_palette.md),
  the last substituting a fallback for an unusable palette; renderers
  should read the palette through it.
- New setters
  [`set_atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_palette.md)
  and
  [`set_atlas_type()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_type.md)
  keep the coupled subclasses in agreement.
- New
  [`relabel_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_relabel.md)
  re-keys `label` across `core`, the palette and every geometry payload
  at once.
- New
  [`atlas_structure_reorder()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_structure_reorder.md)
  moves structures with `.before`/`.after` anchors, deciding which is
  drawn over which.
- New
  [`atlas_prune_weak()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  keeps each region only in the views where it holds at least
  `threshold` of its best view’s area, comparing regions whole.
- [`atlas_region_rename()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  gains `match_on`; it still only writes to `region`.
- [`atlas_centerlines()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_centerlines.md)
  returns a `ggseg_centerlines` object with a print method, matching
  [`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md),
  [`atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_vertices.md)
  and
  [`atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_meshes.md).
- The exported API is organised into three `@family` groups: accessors,
  setters and manipulations.
- New
  [`assert_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/assert_ggseg_atlas.md)
  aborts with the
  [`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
  constructor’s own diagnostic (missing column, duplicated label,
  mismatched data class) instead of the class message
  [`is_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  could only reduce it to.
  [`as_polygon_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_polygon_atlas.md)
  and
  [`as_sf_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_sf_atlas.md)
  now use it.

#### Bug fixes

- [`sf_to_polygons()`](https://ggsegverse.github.io/ggseg.formats/reference/sf_to_polygons.md)
  validates its argument before checking for `sf`, so a malformed input
  reports its own problem on an install without `sf`.
- The `atlas_region_*` verbs warn when their pattern matches no region,
  instead of silently returning the atlas unchanged.
- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) falls back to
  distinguishable colours, with a warning, when a palette resolves every
  region to one colour; contextual geometry stays grey.
- [`atlas_view_reorder()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md)
  reorders the geometry rows, not just their coordinates, so the new
  order shows up in a plot.
- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) orders panels
  by view position, and splits a view by hemisphere where that is
  unambiguous rather than guessing from coordinate gaps. Of the bundled
  atlases only
  [`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.md)
  changes
  ([\#18](https://github.com/ggsegverse/ggseg.formats/issues/18)).
- Geometry columns beyond `label`, `view` and `geometry` now survive
  conversion between the sf and polygon representations, so
  [`migrate_atlas_files()`](https://ggsegverse.github.io/ggseg.formats/reference/migrate_atlas_files.md)
  no longer silently deletes atlas metadata when it rewrites
  `data/*.rda`.
- [`migrate_atlas_files()`](https://ggsegverse.github.io/ggseg.formats/reference/migrate_atlas_files.md)
  gains `force`: it aborts, naming the columns and the file, when a
  migration cannot carry every column across.
- [`atlas_labels()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_labels.md)
  gains the `data.frame` method its
  [`atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.md)
  and
  [`atlas_display()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_display.md)
  siblings already had.
- [`atlas_prune_weak()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  warns and returns the atlas unchanged on a geometry-less atlas, like
  the other view verbs, instead of aborting.
- The five `brain_atlas`-rename deprecations stamped 0.2.0 now say
  0.1.0, the version they ship in.
- The view verbs warn when a requested view matches nothing, per
  element, so a half-valid request like `c("coronal_3", "axial_3")` no
  longer passes silently on the half that matches.
- [`atlas_views()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views.md)
  rejects a non-atlas instead of failing on `$`; the accessors now all
  gate on the same cheap class check.
- [`read_atlas_files()`](https://ggsegverse.github.io/ggseg.formats/reference/read_atlas_files.md)
  aborts naming `subjects_dir` and the pattern when no stats file
  matches, instead of failing inside
  [`strsplit()`](https://rdrr.io/r/base/strsplit.html).
- [`read_freesurfer_stats()`](https://ggsegverse.github.io/ggseg.formats/reference/read_freesurfer_stats.md)
  aborts with both counts and the path when a file’s `# ColHeaders` line
  and its table disagree.
- `ggseg_data_tract(meshes = )` now signals its deprecation, like the
  sibling `sf` argument.
- Argument checks in
  [`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md),
  [`atlas_region_op()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md),
  `validate_sf()` and `ggseg_data_*(sf = )` run before the `sf`
  availability gate, so a bad argument reports itself rather than a
  missing optional dependency.

#### Internals

- `.Rbuildignore` excludes `revdep/`, `*.Rcheck/` and `*.tar.gz`;
  `LazyData` is dropped, as the package has no `data/`.
- Examples, vignettes and tests no longer require the suggested `sf`:
  `R CMD check` with `_R_CHECK_DEPENDS_ONLY_` goes from 4 errors to 0.
  Fixtures build geometry in either representation, so the sf-free code
  paths are now actually exercised on an install without sf.
- `order_context_behind()` was defined twice and open-coded a third time
  in [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html); one
  definition remains and both call sites use it.
- Documentation fixes:
  [`get_brain_mesh()`](https://ggsegverse.github.io/ggseg.formats/reference/get_brain_mesh.md)
  states its face index base, stale `coronal_3` / long-form region names
  in the README and vignettes now name values the bundled atlases
  actually have, and the introductory vignette no longer contradicts
  itself about `$` versus accessors.

### ggseg.formats 0.0.4

#### sf-optional bundled atlases

- The bundled
  [`dk()`](https://ggsegverse.github.io/ggseg.formats/reference/dk.md),
  [`aseg()`](https://ggsegverse.github.io/ggseg.formats/reference/aseg.md),
  and
  [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.md)
  atlases now ship in the `brain_polygons` format, joining
  [`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.md).
  They install and plot without `sf` (and its GDAL / GEOS / PROJ system
  libraries) — previously they were sf-backed, so plotting them still
  required `sf` even though the package itself did not. The conversion
  is lossless, so figures are unchanged; callers who want sf geometry
  can still obtain it on demand with
  [`as_sf_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_sf_atlas.md).

#### Bug fixes

- Atlas and atlas-data print methods now render the first `n`
  (default 10) rows of their data as a plain `data.frame`, summarising
  list-columns as compact `<int [n]>` / `<df [r x c]>` tokens. Output no
  longer depends on whether `tibble` happens to be installed (the
  package tags frames as `tbl_df` only for cosmetics and does not depend
  on `tibble`), which makes printed output — and the snapshot tests that
  capture it — deterministic across environments.

- `plot.ggseg_atlas()` now draws contextual regions (those not in the
  atlas core) behind the labelled core regions, instead of in
  alphabetical label order. Previously a context region whose label
  sorted after a core region could be drawn on top of it and occlude
  small structures (e.g. neighbouring subcortical structures hiding the
  hypothalamic subunits). This matches the ordering already used by the
  `geom_brain()` /
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) path.

### ggseg.formats 0.0.3

#### sf-optional atlas format

`sfheaders` joins Imports. **`sf` moves from Imports to Suggests.** The
package can now be installed without GDAL / GEOS / PROJ system libraries
— enabling wasm builds and air-gapped installs. Functions that genuinely
need sf (e.g. `validate_sf()`, `as.data.frame.ggseg_atlas()`,
`plot.ggseg_atlas()`, the `atlas_view_*` repositioning helpers) check
[`requireNamespace("sf")`](https://r-spatial.github.io/sf/) at entry and
error with a clear pointer to
[`as_polygon_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_polygon_atlas.md)
if sf is unavailable. The bundled `dk`, `aseg`, and `tracula` atlases
still carry their `sf` slots, so callers who have sf installed see no
behavioural change.

- New `brain_polygons` representation: a nested tibble keyed by `label`,
  with a `geometry` list-column containing per-view, per-ring point
  coordinates (`view`, `x`, `y`, `group`, `subgroup`). Renderable
  directly by `geom_polygon()` via the `subgroup` aesthetic (which
  handles holes through
  [`grid::pathGrob`](https://rdrr.io/r/grid/grid.path.html) even-odd
  fill).
- Geometry round-trips between sf and `brain_polygons` losslessly. The
  sf-side conversion uses `sfheaders` (pure Rcpp, no GDAL/GEOS/PROJ
  system libraries), enabling wasm builds and air-gapped installation
  paths. The low-level converters are internal; the public API is the
  atlas-level
  [`as_sf_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_sf_atlas.md)
  /
  [`as_polygon_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_polygon_atlas.md)
  and the
  [`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md)
  /
  [`atlas_polygons()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_polygons.md)
  accessors.
- `validate_data_labels()` checks 2D label coverage against whichever 2D
  source is present (`sf` or `polygons`), preserving the same 80%/90%
  thresholds.
- New vignette
  [`vignette("migrating-atlases")`](https://ggsegverse.github.io/ggseg.formats/articles/migrating-atlases.md)
  — a three-line recipe for downstream atlas-package maintainers to
  migrate their `data/*.rda` to the sf-optional polygon format with
  [`migrate_atlas_files()`](https://ggsegverse.github.io/ggseg.formats/reference/migrate_atlas_files.md).
- [`as_polygon_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_polygon_atlas.md)
  now aborts with an actionable message naming
  [`migrate_atlas_files()`](https://ggsegverse.github.io/ggseg.formats/reference/migrate_atlas_files.md)
  when it meets a still-sf-backed atlas on an install where `sf` is not
  available, instead of a generic “sf is required” error.

#### Unified `geom` slot (breaking)

Atlas 2D geometry now lives in a single `atlas$data$geom` slot whose
class (`sf` or `brain_polygons`) determines the rendering path. The
parallel `sf` and `polygons` slots are gone — conversion between the two
is lossless, so only one representation is ever stored.

- New accessors:
  [`atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geom.md),
  [`atlas_polygons()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_polygons.md),
  [`atlas_geometry_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geometry_type.md),
  [`is_atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geometry_type.md),
  [`is_atlas_polygon()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geometry_type.md).
  [`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md)
  now converts from the polygon representation when needed and is the
  single interception point for ggseg plotting.
  [`atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geom.md)
  falls back to a legacy `sf` slot, so atlases built before this change
  keep working. Reverse dependencies should call these accessors rather
  than reaching into `atlas$data`.
- [`ggseg_data_cortical()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_cortical.md)
  /
  [`ggseg_data_subcortical()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_subcortical.md)
  /
  [`ggseg_data_cerebellar()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_cerebellar.md)
  /
  [`ggseg_data_tract()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_tract.md)
  now take a single `geom` argument. A released `sf` argument is still
  accepted via `...` (converted to polygons via
  [`sf_to_polygons()`](https://ggsegverse.github.io/ggseg.formats/reference/sf_to_polygons.md))
  with a deprecation warning.
- [`as_polygon_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_polygon_atlas.md)
  /
  [`as_sf_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_sf_atlas.md)
  set the single `geom` slot.
- [`migrate_atlas_files()`](https://ggsegverse.github.io/ggseg.formats/reference/migrate_atlas_files.md)
  rewrites atlases to the single `geom` slot (polygons by default;
  `keep_sf = TRUE` stores sf). It walks a package’s `data/` directory
  and rewrites every `ggseg_atlas` `.rda`. Intended for downstream
  atlas-package maintainers across the ggsegverse ecosystem.

#### Base-R `plot()` (breaking)

`plot.ggseg_atlas()` is reimplemented with base graphics
([`graphics::polygon()`](https://rdrr.io/r/graphics/polygon.html) /
[`graphics::polypath()`](https://rdrr.io/r/graphics/polypath.html)), and
**`ggplot2` is dropped from Imports** — the package no longer depends on
ggplot2 for its own plotting.

- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) now returns
  the atlas invisibly rather than a `ggplot` object; it is called for
  its side effect. Each spatially separate piece (e.g. a hemisphere
  surface or a slice) is drawn in its own panel, arranged in a
  near-square grid for a legible overview of the atlas. Code that
  captured the return value to add ggplot2 layers (`plot(atlas) + ...`)
  must be updated.
- The `show.legend` argument is removed; the base-R plot draws no
  legend. Extra arguments in `...` are forwarded to the underlying
  [`polygon()`](https://rdrr.io/r/graphics/polygon.html) /
  [`polypath()`](https://rdrr.io/r/graphics/polypath.html) primitives
  (e.g. `lwd`, `border`).
- `vdiffr` is dropped from Suggests; the plot tests no longer snapshot
  SVG.

#### `atlas_palette()` (breaking)

- [`atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_palette.md)
  now takes a `ggseg_atlas` object only (its first argument is `atlas`).
  Looking an atlas up by name string (e.g. `atlas_palette("dk")`) is no
  longer supported — pass the atlas, e.g. `atlas_palette(dk())`.

#### Bundled SUIT cerebellar atlas

- New
  [`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.md)
  bundled atlas — the SUIT cerebellar parcellation (lobules + deep
  nuclei) from ggsegSUIT, stored in the sf-optional polygon (`geom`)
  format with 3D vertices (lobules) and meshes (nuclei). ggseg.formats
  now ships one atlas of each kind:
  [`dk()`](https://ggsegverse.github.io/ggseg.formats/reference/dk.md)
  (cortical),
  [`aseg()`](https://ggsegverse.github.io/ggseg.formats/reference/aseg.md)
  (subcortical),
  [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.md)
  (tract),
  [`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.md)
  (cerebellar).

#### Region geometry operations

- New
  [`atlas_region_op()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  combines two sets of region geometry with a boolean operation per view
  (`difference`, `intersection`, `union`, `symdifference`), writing the
  result to a new region. Boolean ops need a geometry engine, so this
  helper always requires `sf`; a polygon-only atlas is rehydrated for
  the operation and the result returned in polygon form.
- [`atlas_region_contextual()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  now operates on whichever 2D representation an atlas carries (`sf`
  and/or `polygons`) and keeps both in sync — it needs no `sf` for a
  polygon-only atlas. It also gains an `ignore.case` argument.
- The atlas manipulation helpers no longer leave a stale `polygons` slot
  behind a freshly rewritten `sf` slot; the two 2D representations stay
  consistent after every operation.

#### sf-free view manipulation

- [`atlas_context_remove()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md),
  [`atlas_view_remove()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md),
  [`atlas_view_keep()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md),
  [`atlas_view_remove_region()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md),
  [`atlas_view_remove_small()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md),
  [`atlas_view_gather()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md),
  and
  [`atlas_view_reorder()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md)
  now run on polygon-only atlases with no `sf` installed. Filtering,
  polygon area (shoelace), and view repositioning are implemented in
  pure R against the `brain_polygons` coordinate table; the polygon
  results match the sf path to floating-point precision. sf-backed
  atlases continue to use the existing sf code path unchanged.
- [`atlas_views()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views.md)
  reads view names from `polygons` when `sf` is absent.
- [`atlas_region_keep()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  and
  [`atlas_region_remove()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  no longer drop 2D geometry on polygon-only atlases (they previously
  rebuilt from the `sf` slot only).
- View helpers now warn about “no 2D geometry” (rather than “no sf
  data”) only when an atlas carries neither `sf` nor `polygons`.

#### Lighter dependency tree

- Dropped the `dplyr` and `tidyr` Imports in favour of base-R
  equivalents, shrinking the recursive dependency tree from 32 to 20
  packages (also removes `tibble`, `pillar`, `purrr`, `stringi`,
  `stringr`, `tidyselect`, `generics`, `magrittr` and more). Returned
  data objects keep the `tbl_df`/`tbl` classes so they continue to
  integrate with `tibble`/`dplyr` workflows, but `tibble` is no longer
  required at install time.
- [`print()`](https://rdrr.io/r/base/print.html) for a `ggseg_atlas` now
  shows the first 10 core rows by default (atlases can have hundreds of
  regions); pass `n` to control how many rows print,
  e.g. `print(dk(), n = 50)`.

#### Bug fixes

- [`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md)
  no longer re-sorts geometry rows alphabetically by `label`. The
  underlying [`merge()`](https://rdrr.io/r/base/merge.html) defaulted to
  `sort = TRUE`, which discarded the context-behind-core draw order
  established by the manipulation helpers, so contextual regions could
  draw on top of focus regions. The ordering is now preserved and
  re-applied after the join, matching
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html).
- [`atlas_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_type.md)
  can again guess the type of an atlas whose `type` is unset:
  `guess_type()` now reads views from the unified `$data` geometry slot
  instead of the legacy bare `$sf` slot, which a modern `ggseg_atlas`
  never populates (it previously always guessed `"subcortical"`).
- [`read_atlas_files()`](https://ggsegverse.github.io/ggseg.formats/reference/read_atlas_files.md)
  extracts the subject id by stripping the `subjects_dir` prefix by
  length rather than as a regular expression, so directories containing
  regex metacharacters (or a trailing slash) no longer yield the wrong
  subject.
- `read_freesurfer_table(measure = )` strips the `_<measure>` suffix
  literally from the end of each label instead of with an unanchored
  regex, so a label that contains the measure mid-string is no longer
  over-stripped.
- [`atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_palette.md)
  given a non-atlas object now errors with a class-specific message
  instead of interpolating the whole object into “Could not find atlas”.

#### Documentation & internals

- Corrected the package-level help page: the title and
  [`?ggseg.formats`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg.formats-package.md)
  alias are now derived from `DESCRIPTION` (previously titled “Plot
  brain segmentations with ggplot” and aliased as `ggseg`).
- Dropped the vestigial
  [`utils::globalVariables()`](https://rdrr.io/r/utils/globalVariables.html)
  registration, which no longer referenced any global used by the
  package.
- Added a package hex logo: the brain as atlas data — dk lobes traced as
  a sparse “connect-the-dots” network of vertices and edges, in a plum
  take on the ggsegverse house style. Reproducible via
  `data-raw/make_hex.R`.
- The package now passes the full `goodpractice` + tidyverse check suite
  as a CI hard gate, at 100% line coverage. Formatting is enforced with
  `air` and linting with `lintr`.

### ggseg.formats 0.0.2

#### Deep cerebellar nuclei support

- [`ggseg_data_cerebellar()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_cerebellar.md)
  gains an optional `meshes` parameter for deep cerebellar structures
  (e.g. dentate, interposed, fastigial nuclei) that are not on the SUIT
  cortical surface. Surface regions use `vertices` (shared SUIT mesh),
  deep structures use individual `meshes` (like subcortical atlases).
- Validation now checks the union of `vertices` + `meshes` labels
  against core when both are present, rather than requiring each to
  cover all labels independently.
- `rebuild_atlas_data()` preserves cerebellar data type and handles
  mixed vertices + meshes correctly.

#### Bug fixes

- `reposition_views()` now handles `sfc_GEOMETRY` (mixed geometry types)
  by casting to `MULTIPOLYGON` before coordinate operations.
- [`atlas_view_gather()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md)
  is more robust against non-sf or empty sf data, preventing errors in
  subcortical and tract pipelines.

### ggseg.formats 0.0.1

Initial CRAN release. Extracts and formalises the atlas data structures
that were previously embedded in `ggseg` and `ggseg3d`.

#### Unified `ggseg_atlas` S3 class

- [`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
  constructor with typed data containers for cortical, subcortical,
  tract, and cerebellar atlases.
- Type-checking predicates:
  [`is_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md),
  [`is_cortical_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md),
  [`is_subcortical_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md),
  [`is_tract_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md),
  [`is_cerebellar_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md).
- Coercion with
  [`as_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.md),
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html), and
  [`as.list()`](https://rdrr.io/r/base/list.html) methods.
- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) method for
  quick atlas visualisation via ggplot2.

#### Accessors

- [`atlas_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_type.md),
  [`atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.md),
  [`atlas_labels()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_labels.md),
  [`atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_palette.md),
  [`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md),
  [`atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_vertices.md),
  [`atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_meshes.md),
  and
  [`atlas_views()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views.md)
  for querying atlas contents without reaching into slots.

#### Atlas manipulation

- Pipe-friendly region operations:
  [`atlas_region_keep()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md),
  [`atlas_region_remove()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md),
  [`atlas_region_rename()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md),
  [`atlas_region_contextual()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md).
- Metadata enrichment with
  [`atlas_core_add()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core_add.md).
- View management:
  [`atlas_view_keep()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md),
  [`atlas_view_remove()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md),
  [`atlas_view_remove_region()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md),
  [`atlas_view_remove_small()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md),
  [`atlas_view_gather()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md),
  [`atlas_view_reorder()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md).

#### Bundled atlases

- Ships three ready-to-use atlases:
  [`dk()`](https://ggsegverse.github.io/ggseg.formats/reference/dk.md)
  (Desikan-Killiany cortical),
  [`aseg()`](https://ggsegverse.github.io/ggseg.formats/reference/aseg.md)
  (FreeSurfer subcortical), and
  [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.md)
  (white matter tracts).
- [`get_brain_mesh()`](https://ggsegverse.github.io/ggseg.formats/reference/get_brain_mesh.md)
  and
  [`get_cerebellar_mesh()`](https://ggsegverse.github.io/ggseg.formats/reference/get_cerebellar_mesh.md)
  provide 3D surface meshes for rendering.

#### Legacy conversion

- [`convert_legacy_brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/convert_legacy_brain_atlas.md)
  and
  [`unify_legacy_atlases()`](https://ggsegverse.github.io/ggseg.formats/reference/convert_legacy_brain_atlas.md)
  bridge old `ggseg`/`ggseg3d` atlas objects to the unified format.
- Deprecated wrappers
  ([`brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md),
  [`brain_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.md),
  etc.) ease migration from the old API.

#### FreeSurfer I/O

- [`read_freesurfer_stats()`](https://ggsegverse.github.io/ggseg.formats/reference/read_freesurfer_stats.md),
  [`read_atlas_files()`](https://ggsegverse.github.io/ggseg.formats/reference/read_atlas_files.md),
  and
  [`read_freesurfer_table()`](https://ggsegverse.github.io/ggseg.formats/reference/read_freesurfer_table.md)
  for reading FreeSurfer statistics into R.
