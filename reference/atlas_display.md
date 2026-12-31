# Extract the display-name column of an atlas

The `display` column of `core` holds the long-form, human-readable name
of each region, as against the short key in `region` and the atlas
identifier in `label`. For the atlases bundled here it is also the
`region` value shipped before the 0.1.0 re-keying, which is what makes
that re-keying recoverable; see
[`legacy_region_map()`](https://ggsegverse.github.io/ggseg.formats/reference/legacy_region_map.md).

## Usage

``` r
atlas_display(atlas)
```

## Arguments

- atlas:

  brain atlas

## Value

The `display` column of `core`, unchanged: one element per `core` row,
in `core` row order, with repeats and `NA`s retained. It is therefore
row-aligned with
[`atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.md)
and
[`atlas_labels()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_labels.md).
Use [`unique()`](https://rdrr.io/r/base/unique.html) for the distinct
set. A zero-length character vector when the atlas carries no `display`
column.

## See also

[`atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.md),
[`atlas_labels()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_labels.md),
[`legacy_region_map()`](https://ggsegverse.github.io/ggseg.formats/reference/legacy_region_map.md)

Other atlas accessors:
[`atlas_centerlines()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_centerlines.md),
[`atlas_context()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_context.md),
[`atlas_core()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core.md),
[`atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_data.md),
[`atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geom.md),
[`atlas_geometry_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geometry_type.md),
[`atlas_hemi()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_hemi.md),
[`atlas_labels()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_labels.md),
[`atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_meshes.md),
[`atlas_name()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_name.md),
[`atlas_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_palette.md),
[`atlas_plot_palette()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_plot_palette.md),
[`atlas_polygons()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_polygons.md),
[`atlas_provenance()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_provenance.md),
[`atlas_region_semantics()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_region_semantics.md),
[`atlas_regions()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_regions.md),
[`atlas_schema_version()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.md),
[`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md),
[`atlas_space()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_space.md),
[`atlas_template()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_template.md),
[`atlas_type()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_type.md),
[`atlas_undrawn()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_undrawn.md),
[`atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_vertices.md),
[`atlas_views()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views.md),
[`atlas_views_empty()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views_empty.md),
[`has_atlas_geometry`](https://ggsegverse.github.io/ggseg.formats/reference/has_atlas_geometry.md),
[`legacy_region_map()`](https://ggsegverse.github.io/ggseg.formats/reference/legacy_region_map.md)

## Examples

``` r
atlas_display(dk())
#>  [1] "Banks of Superior Temporal Sulcus" "Caudal Anterior Cingulate"        
#>  [3] "Caudal Middle Frontal"             "Corpus Callosum"                  
#>  [5] "Cuneus"                            "Entorhinal"                       
#>  [7] "Fusiform"                          "Inferior Parietal"                
#>  [9] "Inferior Temporal"                 "Isthmus Cingulate"                
#> [11] "Lateral Occipital"                 "Lateral Orbitofrontal"            
#> [13] "Lingual"                           "Medial Orbitofrontal"             
#> [15] "Middle Temporal"                   "Parahippocampal"                  
#> [17] "Paracentral"                       "Pars Opercularis"                 
#> [19] "Pars Orbitalis"                    "Pars Triangularis"                
#> [21] "Pericalcarine"                     "Postcentral"                      
#> [23] "Posterior Cingulate"               "Precentral"                       
#> [25] "Precuneus"                         "Rostral Anterior Cingulate"       
#> [27] "Rostral Middle Frontal"            "Superior Frontal"                 
#> [29] "Superior Parietal"                 "Superior Temporal"                
#> [31] "Supramarginal"                     "Frontal Pole"                     
#> [33] "Temporal Pole"                     "Transverse Temporal"              
#> [35] "Insula"                            "Banks of Superior Temporal Sulcus"
#> [37] "Caudal Anterior Cingulate"         "Caudal Middle Frontal"            
#> [39] "Corpus Callosum"                   "Cuneus"                           
#> [41] "Entorhinal"                        "Fusiform"                         
#> [43] "Inferior Parietal"                 "Inferior Temporal"                
#> [45] "Isthmus Cingulate"                 "Lateral Occipital"                
#> [47] "Lateral Orbitofrontal"             "Lingual"                          
#> [49] "Medial Orbitofrontal"              "Middle Temporal"                  
#> [51] "Parahippocampal"                   "Paracentral"                      
#> [53] "Pars Opercularis"                  "Pars Orbitalis"                   
#> [55] "Pars Triangularis"                 "Pericalcarine"                    
#> [57] "Postcentral"                       "Posterior Cingulate"              
#> [59] "Precentral"                        "Precuneus"                        
#> [61] "Rostral Anterior Cingulate"        "Rostral Middle Frontal"           
#> [63] "Superior Frontal"                  "Superior Parietal"                
#> [65] "Superior Temporal"                 "Supramarginal"                    
#> [67] "Frontal Pole"                      "Temporal Pole"                    
#> [69] "Transverse Temporal"               "Insula"                           
atlas_display(aseg())
#>  [1] "Cerebellum Cortex"             "Thalamus"                     
#>  [3] "Caudate"                       "Putamen"                      
#>  [5] "Pallidum"                      "Brain Stem"                   
#>  [7] "Hippocampus"                   "Amygdala"                     
#>  [9] "Accumbens"                     "Ventral Diencephalon"         
#> [11] "Vessel"                        "Choroid Plexus"               
#> [13] "Cerebellum Cortex"             "Thalamus"                     
#> [15] "Caudate"                       "Putamen"                      
#> [17] "Pallidum"                      "Hippocampus"                  
#> [19] "Amygdala"                      "Accumbens"                    
#> [21] "Ventral Diencephalon"          "Vessel"                       
#> [23] "Choroid Plexus"                "Optic Chiasm"                 
#> [25] "Corpus Callosum Posterior"     "Corpus Callosum Mid-Posterior"
#> [27] "Corpus Callosum Central"       "Corpus Callosum Mid-Anterior" 
#> [29] "Corpus Callosum Anterior"     
```
