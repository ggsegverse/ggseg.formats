# The ggseg_atlas object

``` r

library(ggseg.formats)
# sf is a Suggests dependency since the sf-optional milestone. Only the two
# chunks below that render through the sf path need it, so they are skipped
# when it is unavailable rather than failing the whole vignette.
has_sf <- requireNamespace("sf", quietly = TRUE)
```

Everything in the ggsegverse ecosystem starts from a single object: the
`ggseg_atlas`. Whether you are making a 2D cortical flatmap with ggseg
or spinning a 3D mesh in ggseg3d, the atlas is the container that holds
the geometry, the region metadata, and the colour palette together. This
vignette walks through the structure so you know exactly what you are
working with.

## What is a ggseg_atlas?

A `ggseg_atlas` is an S7 object that bundles five pieces of information
into one handle. Let’s print the bundled Desikan-Killiany atlas to see
what that looks like:

``` r

dk()
#> 
#> ── dk ggseg atlas ──────────────────────────────────────────────────────────────
#> Type: cortical
#> Regions: 35
#> Hemispheres: left, right
#> Views: inferior, lateral, medial, superior
#> Palette: ✔
#> Rendering: ✔ ggseg
#> ✔ ggseg3d (vertices)
#> ────────────────────────────────────────────────────────────────────────────────
#>    hemi                  region                      label
#> 1  left                bankssts                lh_bankssts
#> 2  left caudalanteriorcingulate lh_caudalanteriorcingulate
#> 3  left     caudalmiddlefrontal     lh_caudalmiddlefrontal
#> 4  left          corpuscallosum          lh_corpuscallosum
#> 5  left                  cuneus                  lh_cuneus
#> 6  left              entorhinal              lh_entorhinal
#> 7  left                fusiform                lh_fusiform
#> 8  left        inferiorparietal        lh_inferiorparietal
#> 9  left        inferiortemporal        lh_inferiortemporal
#> 10 left        isthmuscingulate        lh_isthmuscingulate
#>                              display         lobe
#> 1  Banks of Superior Temporal Sulcus     temporal
#> 2          Caudal Anterior Cingulate    cingulate
#> 3              Caudal Middle Frontal      frontal
#> 4                    Corpus Callosum white matter
#> 5                             Cuneus    occipital
#> 6                         Entorhinal     temporal
#> 7                           Fusiform     temporal
#> 8                  Inferior Parietal     parietal
#> 9                  Inferior Temporal     temporal
#> 10                 Isthmus Cingulate    cingulate
#> ... with 60 more rows
```

The print method gives you a quick overview: the atlas name, type, how
many regions it has, which hemispheres are present, what views the 2D
geometry provides, and whether palette and rendering data are available.
Below the summary you see the core table, the single source of truth for
region identity.

## Anatomy of an atlas

An atlas is an S7 object with five parts, and every one of them has an
accessor. Reach for the accessor rather than the part: it answers the
question you actually have, it works on atlases built by older releases
as well as this one, and it keeps working if the object is ever laid out
differently. `$` is not part of the interface — `dk()$core` is an error,
not a slot read.

``` r

atlas_name(dk())
#> [1] "dk"
atlas_type(dk())
#> [1] "cortical"
```

[`atlas_name()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_name.md)
is the short name an atlas is published and looked up under, and
[`atlas_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_type.md)
is one of the values
[`atlas_types()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_types.md)
returns:

``` r

atlas_types()
#> [1] "cortical"     "subcortical"  "tract"        "cerebellar"   "white_matter"
#> [6] "hippocampal"
```

The type is not stored separately from the class — it is read off it, so
the two cannot disagree.

[`atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_palette.md)
is a named character vector mapping labels to hex colours:

``` r

head(atlas_palette(dk()))
#>                lh_bankssts lh_caudalanteriorcingulate 
#>                  "#196428"                  "#7D64A0" 
#>     lh_caudalmiddlefrontal          lh_corpuscallosum 
#>                  "#641900"                  "#784632" 
#>                  lh_cuneus              lh_entorhinal 
#>                  "#DC1464"                  "#DC140A"
```

[`atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core.md)
is a data frame with one row per region. It always has `region` and
`label` columns, and will often include `hemi` and additional metadata
like `lobe` or `structure`:

``` r

head(atlas_core(dk()))
#>   hemi                  region                      label
#> 1 left                bankssts                lh_bankssts
#> 2 left caudalanteriorcingulate lh_caudalanteriorcingulate
#> 3 left     caudalmiddlefrontal     lh_caudalmiddlefrontal
#> 4 left          corpuscallosum          lh_corpuscallosum
#> 5 left                  cuneus                  lh_cuneus
#> 6 left              entorhinal              lh_entorhinal
#>                             display         lobe
#> 1 Banks of Superior Temporal Sulcus     temporal
#> 2         Caudal Anterior Cingulate    cingulate
#> 3             Caudal Middle Frontal      frontal
#> 4                   Corpus Callosum white matter
#> 5                            Cuneus    occipital
#> 6                        Entorhinal     temporal
```

Finally
[`atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_data.md)
returns the `ggseg_atlas_data` object holding the geometry. Its contents
depend on the atlas type, and in practice you want one of the geometry
accessors —
[`atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geom.md),
[`atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_vertices.md),
[`atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_meshes.md)
— rather than the payload itself.

``` r

class(atlas_data(dk()))
#> [1] "ggseg_data_cortical" "ggseg_atlas_data"
```

## Atlas types

ggseg.formats ships four atlases: `dk` cortical, `aseg` subcortical,
`tracula` tract and `suit` cerebellar. There is no bundled white-matter
atlas.

**Cortical** atlases like `dk` parcellate the cortical surface. Their
data object is a `ggseg_data_cortical` holding 2D outlines and the
vertex indices that drive 3D:

``` r

atlas_type(dk())
#> [1] "cortical"
names(atlas_data(dk()))
#> [1] "geom"     "vertices"
```

**Subcortical** atlases like `aseg` represent deep brain structures.
Their data is a `ggseg_data_subcortical` with 2D outlines and individual
3D meshes:

``` r

atlas_type(aseg())
#> [1] "subcortical"
names(atlas_data(aseg()))
#> [1] "geom"   "meshes"
```

**Tract** atlases like `tracula` represent white matter bundles. Their
data is a `ggseg_data_tract` with 2D outlines and centerlines that
generate tube meshes for 3D:

``` r

atlas_type(tracula())
#> [1] "tract"
names(atlas_data(tracula()))
#> [1] "geom"        "centerlines"
```

**Cerebellar** atlases like `suit` parcellate the cerebellum. Their data
is a `ggseg_data_cerebellar`, which carries both the vertex indices of
the shared SUIT surface and per-region meshes for the deep nuclei:

``` r

atlas_type(suit())
#> [1] "cerebellar"
names(atlas_data(suit()))
#> [1] "geom"     "vertices" "meshes"
```

In every case the `geom` component drives 2D plotting and the
type-specific component (vertices, meshes, or centerlines) drives 3D.
The bundled atlases ship that geometry as `brain_polygons`, not as sf:

``` r

is_atlas_sf(dk())
#> [1] FALSE
class(atlas_geom(dk()))
#> [1] "brain_polygons" "tbl_df"         "tbl"            "data.frame"
```

[`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md)
converts it for anyone who wants sf; see below.

## Core: the region table

The core table is the single source of truth for what regions an atlas
contains. Every manipulation function updates core first and then
propagates changes to geometry and palette.

The required columns are `region` (a short, hemisphere-free key),
`label` (a unique identifier that links core to geometry and palette)
and `display` (the curated long-form display name). Most atlases also
carry `hemi`:

``` r

str(atlas_core(dk()))
#> Classes 'tbl_df', 'tbl' and 'data.frame':    70 obs. of  5 variables:
#>  $ hemi   : chr  "left" "left" "left" "left" ...
#>  $ region : chr  "bankssts" "caudalanteriorcingulate" "caudalmiddlefrontal" "corpuscallosum" ...
#>  $ label  : chr  "lh_bankssts" "lh_caudalanteriorcingulate" "lh_caudalmiddlefrontal" "lh_corpuscallosum" ...
#>  $ display: chr  "Banks of Superior Temporal Sulcus" "Caudal Anterior Cingulate" "Caudal Middle Frontal" "Corpus Callosum" ...
#>  $ lobe   : chr  "temporal" "cingulate" "frontal" "white matter" ...
```

Some atlases include additional metadata columns. The `dk` atlas, for
instance, has `lobe`:

``` r

unique(atlas_core(dk())$lobe)
#> [1] "temporal"     "cingulate"    "frontal"      "white matter" "occipital"   
#> [6] "parietal"     "insula"
```

You can add your own metadata with
[`atlas_core_add()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core_add.md)
(covered in the manipulation vignette).

## Querying an atlas

A set of accessor functions lets you pull information out. This, not the
`$` access shown above, is the supported way to read an atlas: it
survives changes to the internal layout, and it is what the rest of the
ggsegverse uses.

Each of these returns one element per `core` row, in `core` row order,
so they are row-aligned with each other: `atlas_labels(a)[i]`,
`atlas_regions(a)[i]` and `atlas_display(a)[i]` all describe the same
row. Wrap a call in [`unique()`](https://rdrr.io/r/base/unique.html)
when you want the distinct set instead.

[`atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.md)
returns the region keys:

``` r

unique(atlas_regions(dk()))
#>  [1] "bankssts"                 "caudalanteriorcingulate" 
#>  [3] "caudalmiddlefrontal"      "corpuscallosum"          
#>  [5] "cuneus"                   "entorhinal"              
#>  [7] "fusiform"                 "inferiorparietal"        
#>  [9] "inferiortemporal"         "isthmuscingulate"        
#> [11] "lateraloccipital"         "lateralorbitofrontal"    
#> [13] "lingual"                  "medialorbitofrontal"     
#> [15] "middletemporal"           "parahippocampal"         
#> [17] "paracentral"              "parsopercularis"         
#> [19] "parsorbitalis"            "parstriangularis"        
#> [21] "pericalcarine"            "postcentral"             
#> [23] "posteriorcingulate"       "precentral"              
#> [25] "precuneus"                "rostralanteriorcingulate"
#> [27] "rostralmiddlefrontal"     "superiorfrontal"         
#> [29] "superiorparietal"         "superiortemporal"        
#> [31] "supramarginal"            "frontalpole"             
#> [33] "temporalpole"             "transversetemporal"      
#> [35] "insula"
```

[`atlas_labels()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_labels.md)
returns the labels (the identifiers used to join geometry):

``` r

head(atlas_labels(dk()))
#> [1] "lh_bankssts"                "lh_caudalanteriorcingulate"
#> [3] "lh_caudalmiddlefrontal"     "lh_corpuscallosum"         
#> [5] "lh_cuneus"                  "lh_entorhinal"
```

[`atlas_display()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_display.md)
returns the curated long-form display names — what you want for a figure
legend:

``` r

head(atlas_display(aseg()))
#> [1] "Cerebellum Cortex" "Thalamus"          "Caudate"          
#> [4] "Putamen"           "Pallidum"          "Brain Stem"
```

`region` held long-form names itself until version 0.1.0.
[`legacy_region_map()`](https://ggsegverse.github.io/ggseg.formats/reference/legacy_region_map.md)
translates those old values to the current keys, which is what you need
to fix a table or script written against an earlier release. It reads a
recorded table of what each bundled atlas shipped at 0.0.4, so it is not
the same thing as `display`:

``` r

head(legacy_region_map(aseg()))
#>         Brain Stem        cc anterior         cc central    cc mid anterior 
#>       "brain stem"      "cc anterior"       "cc central"  "cc mid anterior" 
#>   cc mid posterior       cc posterior 
#> "cc mid posterior"     "cc posterior"
```

[`atlas_views()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views.md)
returns the available 2D views:

``` r

atlas_views(dk())
#> [1] "inferior" "lateral"  "medial"   "superior"
atlas_views(aseg())
#> [1] "axial_1"       "axial_2"       "coronal_2"     "sagittal_left"
atlas_views(tracula())
#> [1] "superior_axial" "mid_axial"      "inferior_axial" "coronal"       
#> [5] "sagittal"
```

[`atlas_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_type.md)
returns the type string:

``` r

atlas_type(dk())
#> [1] "cortical"
atlas_type(aseg())
#> [1] "subcortical"
atlas_type(tracula())
#> [1] "tract"
```

[`atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_palette.md)
retrieves the colour palette from an atlas object:

``` r

head(atlas_palette(dk()))
#>                lh_bankssts lh_caudalanteriorcingulate 
#>                  "#196428"                  "#7D64A0" 
#>     lh_caudalmiddlefrontal          lh_corpuscallosum 
#>                  "#641900"                  "#784632" 
#>                  lh_cuneus              lh_entorhinal 
#>                  "#DC1464"                  "#DC140A"
```

## Extracting render-ready data

When you need the actual data frames that ggseg and ggseg3d consume, use
the `atlas_*()` extractors. These join core metadata and palette colours
onto the raw geometry so you get a single, ready-to-use table.

[`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md)
returns an sf data frame for 2D rendering. It is the one extractor that
requires sf;
[`atlas_polygons()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_polygons.md)
is its sf-free counterpart and returns the same geometry in the
`brain_polygons` representation the bundled atlases ship in:

``` r

sf_data <- atlas_sf(dk())
sf_data
#> ── <ggseg_sf> data: 186 × 8 ────────────────────────────────────────────────────
#> Views: inferior, lateral, medial, superior
#> Simple feature collection with 186 features and 7 fields
#> Geometry type: MULTIPOLYGON
#> Dimension:     XY
#> Bounding box:  xmin: 0.1983624 ymin: 0.2967482 xmax: 1938.991 ymax: 145.8975
#> CRS:           NA
#> First 10 features:
#>             label     view hemi     region    display    lobe
#> 181    lh_unknown inferior <NA>       <NA>       <NA>    <NA>
#> 182    lh_unknown  lateral <NA>       <NA>       <NA>    <NA>
#> 183    lh_unknown   medial <NA>       <NA>       <NA>    <NA>
#> 184    rh_unknown inferior <NA>       <NA>       <NA>    <NA>
#> 185    rh_unknown  lateral <NA>       <NA>       <NA>    <NA>
#> 186    rh_unknown   medial <NA>       <NA>       <NA>    <NA>
#> 1   lh_precentral inferior left precentral Precentral frontal
#> 2   lh_precentral  lateral left precentral Precentral frontal
#> 3   lh_precentral   medial left precentral Precentral frontal
#> 4   lh_precentral superior left precentral Precentral frontal
#>                           geometry  colour
#> 181 MULTIPOLYGON (((60.04165 58...    <NA>
#> 182 MULTIPOLYGON (((306.684 22....    <NA>
#> 183 MULTIPOLYGON (((561.4976 69...    <NA>
#> 184 MULTIPOLYGON (((1130.029 65...    <NA>
#> 185 MULTIPOLYGON (((1376.877 14...    <NA>
#> 186 MULTIPOLYGON (((1539.089 20...    <NA>
#> 1   MULTIPOLYGON (((88.76161 11... #3C14DC
#> 2   MULTIPOLYGON (((325.3362 12... #3C14DC
#> 3   MULTIPOLYGON (((578.8369 14... #3C14DC
#> 4   MULTIPOLYGON (((871.3183 12... #3C14DC
```

[`atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_vertices.md)
returns the vertex data for cortical 3D rendering:

``` r

vert_data <- atlas_vertices(dk())
vert_data
#> ── <ggseg_vertices> data: 70 × 7 ───────────────────────────────────────────────
#> Vertices per region: 18 –759
#>                         label    vertices hemi                  region
#> 1                 lh_bankssts <int [126]> left                bankssts
#> 2  lh_caudalanteriorcingulate  <int [67]> left caudalanteriorcingulate
#> 3      lh_caudalmiddlefrontal <int [232]> left     caudalmiddlefrontal
#> 4           lh_corpuscallosum <int [198]> left          corpuscallosum
#> 5                   lh_cuneus <int [102]> left                  cuneus
#> 6               lh_entorhinal  <int [48]> left              entorhinal
#> 7                 lh_fusiform <int [308]> left                fusiform
#> 8         lh_inferiorparietal <int [484]> left        inferiorparietal
#> 9         lh_inferiortemporal <int [271]> left        inferiortemporal
#> 10        lh_isthmuscingulate <int [123]> left        isthmuscingulate
#>                              display         lobe  colour
#> 1  Banks of Superior Temporal Sulcus     temporal #196428
#> 2          Caudal Anterior Cingulate    cingulate #7D64A0
#> 3              Caudal Middle Frontal      frontal #641900
#> 4                    Corpus Callosum white matter #784632
#> 5                             Cuneus    occipital #DC1464
#> 6                         Entorhinal     temporal #DC140A
#> 7                           Fusiform     temporal #B4DC8C
#> 8                  Inferior Parietal     parietal #DC3CDC
#> 9                  Inferior Temporal     temporal #B42878
#> 10                 Isthmus Cingulate    cingulate #8C148C
#> ... with 60 more rows
```

[`atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_meshes.md)
returns mesh data for subcortical or tract 3D rendering:

``` r

mesh_data <- atlas_meshes(aseg())
mesh_data
#> ── <ggseg_meshes> data: 29 × 7 ─────────────────────────────────────────────────
#>                     label vertices faces
#> 1  Left-Cerebellum-Cortex    10618 21228
#> 2           Left-Thalamus     1864  3724
#> 3            Left-Caudate     1512  3028
#> 4            Left-Putamen     1998  3992
#> 5           Left-Pallidum      723  1442
#> 6              Brain-Stem     4608  9212
#> 7        Left-Hippocampus     1892  3780
#> 8           Left-Amygdala      710  1416
#> 9     Left-Accumbens-area      432   860
#> 10         Left-VentralDC     1683  3366
#> ... with 19 more rows
```

[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) is a
convenience method that produces a merged sf data frame similar to
[`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md)
but with atlas-level columns (`atlas`, `type`) attached:

``` r

df <- as.data.frame(dk())
names(df)
#>  [1] "label"    "view"     "hemi"     "region"   "display"  "lobe"    
#>  [7] "geometry" "atlas"    "type"     "colour"
```

## Checking and converting

[`is_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
tests whether an object has the right class:

``` r

is_ggseg_atlas(dk())
#> [1] TRUE
is_ggseg_atlas(mtcars)
#> [1] FALSE
```

[`as_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_ggseg_atlas.md)
coerces lists with the right structure into a proper `ggseg_atlas`:

``` r

atlas_list <- as.list(dk())
recovered <- as_ggseg_atlas(atlas_list)
is_ggseg_atlas(recovered)
#> [1] TRUE
```

If you have an atlas object from an older version of ggseg that stored
sf data directly in the data slot instead of using the
`ggseg_atlas_data` wrapper,
[`convert_legacy_brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/convert_legacy_brain_atlas.md)
will migrate it to the unified format.
