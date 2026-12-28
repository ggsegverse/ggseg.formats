# Package index

## ggseg atlas

Create and inspect ggseg atlas objects.

- [`core_contract`](https://ggsegverse.github.io/ggseg.formats/reference/core_contract.md)
  : What an atlas's three name columns mean

- [`atlas_types()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_types.md)
  : The atlas types this ecosystem draws

- [`atlas_spaces()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_spaces.md)
  : Coordinate spaces an atlas's geometry can be in

- [`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
  [`brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
  : Constructor for ggseg atlas

- [`ggseg_data_cerebellar()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_cerebellar.md)
  : Create cerebellar atlas data

- [`ggseg_data_cortical()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_cortical.md)
  [`brain_data_cortical()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_cortical.md)
  : Create cortical atlas data

- [`ggseg_data_hippocampal()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_hippocampal.md)
  : Create hippocampal atlas data

- [`ggseg_data_subcortical()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_subcortical.md)
  [`brain_data_subcortical()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_subcortical.md)
  : Create subcortical atlas data

- [`ggseg_data_tract()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_tract.md)
  [`brain_data_tract()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_tract.md)
  : Create tract atlas data

- [`ggseg_data_white_matter()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_white_matter.md)
  [`ggseg_data_wm()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_white_matter.md)
  : Create white-matter atlas data

- [`is_ggseg3d_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg3d_atlas.md)
  : Check if object is a legacy ggseg3d atlas

- [`is_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_cortical_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_subcortical_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_tract_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_cerebellar_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_white_matter_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_flatmap_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_hippocampal_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_wm_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  : Check ggseg atlas class

- [`as_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.md)
  [`as_brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.md)
  : Bring an atlas up to the current format

- [`assert_atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/assert_atlas_core.md)
  :

  Check a `core` table against the atlas schema

- [`assert_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/assert_ggseg_atlas.md)
  : Require a valid ggseg atlas, reporting why it is not

## Legacy conversion

Convert old ggseg/ggseg3d atlases to the unified ggseg_atlas format.

- [`convert_legacy_brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/convert_legacy_brain_atlas.md)
  [`unify_legacy_atlases()`](https://ggsegverse.github.io/ggseg.formats/reference/convert_legacy_brain_atlas.md)
  **\[superseded\]** : Convert legacy ggseg atlases to ggseg_atlas
  format

- [`as_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.md)
  [`as_brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.md)
  : Bring an atlas up to the current format

- [`atlas_labels()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_labels.md)
  [`brain_labels()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_labels.md)
  : Extract the label column of an atlas

- [`atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.md)
  [`brain_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.md)
  : Extract the region column of an atlas

- [`atlas_views()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views.md)
  [`brain_views()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views.md)
  : Get available views in atlas

- [`brain_join_keys()`](https://ggsegverse.github.io/ggseg.formats/reference/brain_join_keys.md)
  : The columns user data joins an atlas on

- [`brain_mesh()`](https://ggsegverse.github.io/ggseg.formats/reference/brain_mesh.md)
  : Build a mesh that describes itself

- [`get_brain_mesh()`](https://ggsegverse.github.io/ggseg.formats/reference/get_brain_mesh.md)
  : Get brain surface mesh

- [`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
  [`brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
  : Constructor for ggseg atlas

- [`ggseg_data_cortical()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_cortical.md)
  [`brain_data_cortical()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_cortical.md)
  : Create cortical atlas data

- [`ggseg_data_subcortical()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_subcortical.md)
  [`brain_data_subcortical()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_subcortical.md)
  : Create subcortical atlas data

- [`ggseg_data_tract()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_tract.md)
  [`brain_data_tract()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_data_tract.md)
  : Create tract atlas data

- [`is_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_cortical_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_subcortical_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_tract_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_cerebellar_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_white_matter_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_flatmap_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_hippocampal_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_wm_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  [`is_brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
  : Check ggseg atlas class

- [`migrate_atlas_display()`](https://ggsegverse.github.io/ggseg.formats/reference/migrate_atlas_display.md)
  :

  Give an atlas built before `display` existed its display names

- [`migrate_atlas_hemi()`](https://ggsegverse.github.io/ggseg.formats/reference/migrate_atlas_hemi.md)
  :

  Map a legacy `hemi` spelling onto the vocabulary

## Accessors

Query atlas contents without reaching into slots directly.

- [`atlas_centerlines()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_centerlines.md)
  : Get atlas tract centerlines

- [`atlas_context()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_context.md)
  : The labels an atlas draws but does not treat as regions

- [`atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core.md)
  : Get the core table of an atlas

- [`atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_data.md)
  : Get the geometry payload of an atlas

- [`atlas_display()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_display.md)
  : Extract the display-name column of an atlas

- [`atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geom.md)
  : Get the raw 2D geometry of an atlas

- [`atlas_geometry_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geometry_type.md)
  [`is_atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geometry_type.md)
  [`is_atlas_polygon()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geometry_type.md)
  : Classify or test an atlas's 2D geometry

- [`atlas_hemi()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_hemi.md)
  : Extract the hemisphere column of an atlas

- [`atlas_labels()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_labels.md)
  [`brain_labels()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_labels.md)
  : Extract the label column of an atlas

- [`atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_meshes.md)
  : Get atlas meshes for 3D rendering

- [`atlas_name()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_name.md)
  : Get the short name of an atlas

- [`atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_palette.md)
  : Get the palette of an atlas

- [`atlas_plot_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_plot_palette.md)
  : Get a plottable palette for an atlas

- [`atlas_polygons()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_polygons.md)
  : Get atlas polygons for 2D rendering

- [`atlas_provenance()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_provenance.md)
  : How an atlas was built

- [`atlas_region_semantics()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_region_semantics.md)
  :

  Does this atlas's `region` aggregate across hemispheres?

- [`atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.md)
  [`brain_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.md)
  : Extract the region column of an atlas

- [`atlas_schema_version()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.md)
  [`atlas_schema()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.md)
  [`atlas_schema_is_current()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.md)
  : The schema version an atlas was built against

- [`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md)
  : Get atlas data for 2D rendering

- [`atlas_space()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_space.md)
  : The coordinate space an atlas's geometry is in

- [`atlas_template()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.md)
  [`atlas_surface()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.md)
  : The template an atlas's vertex indices point into

- [`atlas_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_type.md)
  : Detect atlas type

- [`atlas_undrawn()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_undrawn.md)
  : The regions an atlas names but never draws

- [`atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_vertices.md)
  : Get atlas vertices for 3D rendering

- [`atlas_views()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views.md)
  [`brain_views()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views.md)
  : Get available views in atlas

- [`atlas_views_empty()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views_empty.md)
  : The views an atlas has that draw no region

- [`has_atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.md)
  [`has_atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.md)
  [`has_atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.md)
  [`has_atlas_centerlines()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.md)
  [`has_atlas_3d()`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.md)
  : Does an atlas carry this geometry?

- [`legacy_region_map()`](https://ggsegverse.github.io/ggseg.formats/reference/legacy_region_map.md)
  : Map pre-0.1.0 region names to current region keys

- [`is_atlas_class()`](https://ggsegverse.github.io/ggseg.formats/reference/is_atlas_class.md)
  : Does this object claim to be an atlas?

- [`get_cerebellar_mesh()`](https://ggsegverse.github.io/ggseg.formats/reference/get_cerebellar_mesh.md)
  : Get SUIT cerebellar surface mesh

- [`get_hippocampal_mesh()`](https://ggsegverse.github.io/ggseg.formats/reference/get_hippocampal_mesh.md)
  : Get HippUnfold hippocampal surface mesh

## Setters

Replace atlas properties, returning a modified `ggseg_atlas`.

- [`set_atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_core.md)
  : Set the core table of an atlas, and the palette that is keyed on it
- [`set_atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_geom.md)
  : Set the 2D geometry of an atlas
- [`set_atlas_name()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_name.md)
  : Set the short name of an atlas
- [`set_atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_palette.md)
  : Set the palette of an atlas
- [`set_atlas_provenance()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_provenance.md)
  : Record how an atlas was built
- [`set_atlas_type()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_type.md)
  : Set the type of an atlas
- [`set_mesh_space()`](https://ggsegverse.github.io/ggseg.formats/reference/set_mesh_space.md)
  [`get_mesh_space()`](https://ggsegverse.github.io/ggseg.formats/reference/set_mesh_space.md)
  : Attach or read a mesh's coordinate record

## Geometry representation (sf-optional)

Convert atlas 2D geometry between sf and the sf-optional
`brain_polygons` representation stored in the single `geom` slot, and
migrate atlas files.

- [`as_polygon_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_polygon_atlas.md)
  : Convert a ggseg atlas to the sf-optional polygon representation

- [`as_sf_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_sf_atlas.md)
  : Rehydrate a ggseg atlas into sf-backed form

- [`migrate_atlas_files()`](https://ggsegverse.github.io/ggseg.formats/reference/migrate_atlas_files.md)
  :

  Migrate atlas `.rda` files to the sf-optional polygon format

- [`attach_sfc()`](https://ggsegverse.github.io/ggseg.formats/reference/attach_sfc.md)
  :

  Attach an `sfc` column and class a data frame as `sf`, without sf

- [`reorder_sfc()`](https://ggsegverse.github.io/ggseg.formats/reference/reorder_sfc.md)
  :

  Reorder an `sfc` without sf

- [`draw_context_first()`](https://ggsegverse.github.io/ggseg.formats/reference/draw_context_first.md)
  : Put an atlas's contextual geometry first, so it draws behind the
  parcels

- [`require_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/require_sf.md)
  : Require the sf package, for a function that hands back an sf object

## Mesh coordinate spaces

Record what a mesh’s coordinates mean, so a consumer reads its vertex
space, hemisphere and mapping to MNI305 rather than inferring them.

- [`mesh_space()`](https://ggsegverse.github.io/ggseg.formats/reference/mesh_space.md)
  : Record what a mesh's coordinates mean
- [`atlas_templates()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_templates.md)
  [`atlas_surfaces()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_templates.md)
  : Templates this package draws vertex-based atlases on
- [`brain_mesh()`](https://ggsegverse.github.io/ggseg.formats/reference/brain_mesh.md)
  : Build a mesh that describes itself

## Atlas manipulation

Pipe-friendly functions, each group acting on a different thing: the
regions an atlas has, the views it has, and which regions are drawn
inside a view. All return a new `ggseg_atlas`.

- [`atlas_core_add()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core_add.md)
  : Join additional metadata columns to an atlas's core
- [`atlas_manipulation`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_manipulation.md)
  : Manipulate brain atlas regions, views and drawings
- [`atlas_relabel()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_relabel.md)
  [`relabel_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_relabel.md)
  : Re-key an atlas's labels
- [`atlas_structure_reorder()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_structure_reorder.md)
  : Reorder the structures of an atlas
- [`atlas_prune_region()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  [`atlas_prune_small()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  [`atlas_prune_weak()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  [`atlas_view_select()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  [`atlas_view_remove_region()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  [`atlas_view_remove_small()`](https://ggsegverse.github.io/ggseg.formats/reference/drawing_manipulation.md)
  : Change which regions are drawn inside a view
- [`labels_to_pattern()`](https://ggsegverse.github.io/ggseg.formats/reference/labels_to_pattern.md)
  : Match labels literally where a verb takes a pattern
- [`atlas_region_remove()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  [`atlas_region_contextual()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  [`atlas_region_op()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  [`atlas_context_remove()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  [`atlas_region_rename()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  [`atlas_region_keep()`](https://ggsegverse.github.io/ggseg.formats/reference/region_manipulation.md)
  : Change which regions an atlas has
- [`atlas_view_remove()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md)
  [`atlas_view_keep()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md)
  [`atlas_view_gather()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md)
  [`atlas_view_reorder()`](https://ggsegverse.github.io/ggseg.formats/reference/view_manipulation.md)
  : Change which views an atlas has, and where they sit
- [`context()`](https://ggsegverse.github.io/ggseg.formats/reference/selectors.md)
  [`regions()`](https://ggsegverse.github.io/ggseg.formats/reference/selectors.md)
  : Select an atlas's backdrop, or its regions, in a geometry verb

## Data aggregation

Collapse several data rows per atlas region to a single value, shared by
the 2D and 3D plotting packages.

- [`aggregate_brain_values()`](https://ggsegverse.github.io/ggseg.formats/reference/aggregate_brain_values.md)
  : Collapse several data rows per atlas region into one
- [`warn_collapsed_rows()`](https://ggsegverse.github.io/ggseg.formats/reference/warn_collapsed_rows.md)
  : Warn once per session when values are collapsed per region

## Joining data to an atlas

Resolve the join keys and join a caller’s data onto an atlas, shared by
the 2D and 3D plotting packages.

- [`resolve_join_keys()`](https://ggsegverse.github.io/ggseg.formats/reference/resolve_join_keys.md)
  : The columns to join a caller's data onto an atlas by
- [`join_atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/join_atlas_data.md)
  : Join a caller's data onto an atlas
- [`warn_unmatched_atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/warn_unmatched_atlas_data.md)
  : Report data rows that match no atlas row

## Bundled atlases

Ready-to-use atlases shipped with the package.

- [`dk()`](https://ggsegverse.github.io/ggseg.formats/reference/dk.md) :
  Desikan-Killiany Cortical Atlas
- [`aseg()`](https://ggsegverse.github.io/ggseg.formats/reference/aseg.md)
  : FreeSurfer Automatic Subcortical Segmentation Atlas
- [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.md)
  : TRACULA White Matter Tract Atlas
- [`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.md)
  : SUIT Cerebellar Lobular Atlas
- [`hippunfold()`](https://ggsegverse.github.io/ggseg.formats/reference/hippunfold.md)
  : HippUnfold hippocampal subfield atlas

## FreeSurfer I/O

Read FreeSurfer statistics files into R.

- [`read_atlas_files()`](https://ggsegverse.github.io/ggseg.formats/reference/read_atlas_files.md)
  : Read in atlas data from all subjects
- [`read_freesurfer_stats()`](https://ggsegverse.github.io/ggseg.formats/reference/read_freesurfer_stats.md)
  : Read in raw FreeSurfer stats file
- [`read_freesurfer_table()`](https://ggsegverse.github.io/ggseg.formats/reference/read_freesurfer_table.md)
  : Read in stats table from FreeSurfer
