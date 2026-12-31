# ggseg_atlas class / print method works

    Code
      print(dk())
    Message
      
      -- dk ggseg atlas --------------------------------------------------------------
      Type: cortical
      Regions: 35
      Hemispheres: left, right
      Views: inferior, lateral, medial, superior
      Palette: v
      Rendering: v ggseg
      v ggseg3d (vertices)
      --------------------------------------------------------------------------------
    Output
         hemi                  region                      label
      1  left                bankssts                lh_bankssts
      2  left caudalanteriorcingulate lh_caudalanteriorcingulate
      3  left     caudalmiddlefrontal     lh_caudalmiddlefrontal
      4  left          corpuscallosum          lh_corpuscallosum
      5  left                  cuneus                  lh_cuneus
      6  left              entorhinal              lh_entorhinal
      7  left                fusiform                lh_fusiform
      8  left        inferiorparietal        lh_inferiorparietal
      9  left        inferiortemporal        lh_inferiortemporal
      10 left        isthmuscingulate        lh_isthmuscingulate
                                   display         lobe
      1  Banks of Superior Temporal Sulcus     temporal
      2          Caudal Anterior Cingulate    cingulate
      3              Caudal Middle Frontal      frontal
      4                    Corpus Callosum white matter
      5                             Cuneus    occipital
      6                         Entorhinal     temporal
      7                           Fusiform     temporal
      8                  Inferior Parietal     parietal
      9                  Inferior Temporal     temporal
      10                 Isthmus Cingulate    cingulate
    Message
      ... with 60 more rows

# ggseg_atlas class / print caps core rows at n

    Code
      print(dk(), n = 3)
    Message
      
      -- dk ggseg atlas --------------------------------------------------------------
      Type: cortical
      Regions: 35
      Hemispheres: left, right
      Views: inferior, lateral, medial, superior
      Palette: v
      Rendering: v ggseg
      v ggseg3d (vertices)
      --------------------------------------------------------------------------------
    Output
        hemi                  region                      label
      1 left                bankssts                lh_bankssts
      2 left caudalanteriorcingulate lh_caudalanteriorcingulate
      3 left     caudalmiddlefrontal     lh_caudalmiddlefrontal
                                  display      lobe
      1 Banks of Superior Temporal Sulcus  temporal
      2         Caudal Anterior Cingulate cingulate
      3             Caudal Middle Frontal   frontal
    Message
      ... with 67 more rows

---

    Code
      print(dk(), n = 6)
    Message
      
      -- dk ggseg atlas --------------------------------------------------------------
      Type: cortical
      Regions: 35
      Hemispheres: left, right
      Views: inferior, lateral, medial, superior
      Palette: v
      Rendering: v ggseg
      v ggseg3d (vertices)
      --------------------------------------------------------------------------------
    Output
        hemi                  region                      label
      1 left                bankssts                lh_bankssts
      2 left caudalanteriorcingulate lh_caudalanteriorcingulate
      3 left     caudalmiddlefrontal     lh_caudalmiddlefrontal
      4 left          corpuscallosum          lh_corpuscallosum
      5 left                  cuneus                  lh_cuneus
      6 left              entorhinal              lh_entorhinal
                                  display         lobe
      1 Banks of Superior Temporal Sulcus     temporal
      2         Caudal Anterior Cingulate    cingulate
      3             Caudal Middle Frontal      frontal
      4                   Corpus Callosum white matter
      5                            Cuneus    occipital
      6                        Entorhinal     temporal
    Message
      ... with 64 more rows

# print.ggseg_atlas rendering branches / prints a tract atlas (centerlines)

    Code
      print(tracula())
    Message
      
      -- tracula ggseg atlas ---------------------------------------------------------
      Type: tract
      Regions: 26
      Hemispheres: midline, left, right
      Views: superior_axial, mid_axial, inferior_axial, coronal, sagittal
      Palette: v
      Rendering: v ggseg
      v ggseg3d (centerlines)
      --------------------------------------------------------------------------------
    Output
            hemi      region                label label_short
      1  midline       acomm       acomm.bbr.prep       acomm
      2  midline    cc bodyc    cc.bodyc.bbr.prep    cc.bodyc
      3  midline    cc bodyp    cc.bodyp.bbr.prep    cc.bodyp
      4  midline   cc bodypf   cc.bodypf.bbr.prep   cc.bodypf
      5  midline   cc bodypm   cc.bodypm.bbr.prep   cc.bodypm
      6  midline    cc bodyt    cc.bodyt.bbr.prep    cc.bodyt
      7  midline     cc genu     cc.genu.bbr.prep     cc.genu
      8  midline  cc rostrum  cc.rostrum.bbr.prep  cc.rostrum
      9  midline cc splenium cc.splenium.bbr.prep cc.splenium
      10    left          af       lh.af.bbr.prep       lh.af
                                 display     tract_group
      1              Anterior Commissure      commissure
      2     Corpus Callosum Body Central corpus callosum
      3    Corpus Callosum Body Parietal corpus callosum
      4  Corpus Callosum Body Prefrontal corpus callosum
      5    Corpus Callosum Body Premotor corpus callosum
      6    Corpus Callosum Body Temporal corpus callosum
      7             Corpus Callosum Genu corpus callosum
      8          Corpus Callosum Rostrum corpus callosum
      9         Corpus Callosum Splenium corpus callosum
      10              Arcuate Fasciculus     association
    Message
      ... with 32 more rows

# print.ggseg_atlas rendering branches / prints a subcortical atlas (meshes)

    Code
      print(aseg())
    Message
      
      -- aseg ggseg atlas ------------------------------------------------------------
      Type: subcortical
      Regions: 18
      Hemispheres: left, midline, right
      Views: axial_1, axial_2, coronal_2, sagittal_left
      Palette: v
      Rendering: v ggseg
      v ggseg3d (meshes)
      --------------------------------------------------------------------------------
    Output
            hemi            region                  label              display
      1     left cerebellum cortex Left-Cerebellum-Cortex    Cerebellum Cortex
      2     left          thalamus          Left-Thalamus             Thalamus
      3     left           caudate           Left-Caudate              Caudate
      4     left           putamen           Left-Putamen              Putamen
      5     left          pallidum          Left-Pallidum             Pallidum
      6  midline        brain stem             Brain-Stem           Brain Stem
      7     left       hippocampus       Left-Hippocampus          Hippocampus
      8     left          amygdala          Left-Amygdala             Amygdala
      9     left    accumbens area    Left-Accumbens-area            Accumbens
      10    left         ventraldc         Left-VentralDC Ventral Diencephalon
             structure
      1     cerebellum
      2  basal ganglia
      3  basal ganglia
      4  basal ganglia
      5  basal ganglia
      6      brainstem
      7         limbic
      8         limbic
      9  basal ganglia
      10  diencephalon
    Message
      ... with 19 more rows

# print.ggseg_atlas rendering branches / prints a cortical atlas (vertices)

    Code
      print(dk())
    Message
      
      -- dk ggseg atlas --------------------------------------------------------------
      Type: cortical
      Regions: 35
      Hemispheres: left, right
      Views: inferior, lateral, medial, superior
      Palette: v
      Rendering: v ggseg
      v ggseg3d (vertices)
      --------------------------------------------------------------------------------
    Output
         hemi                  region                      label
      1  left                bankssts                lh_bankssts
      2  left caudalanteriorcingulate lh_caudalanteriorcingulate
      3  left     caudalmiddlefrontal     lh_caudalmiddlefrontal
      4  left          corpuscallosum          lh_corpuscallosum
      5  left                  cuneus                  lh_cuneus
      6  left              entorhinal              lh_entorhinal
      7  left                fusiform                lh_fusiform
      8  left        inferiorparietal        lh_inferiorparietal
      9  left        inferiortemporal        lh_inferiortemporal
      10 left        isthmuscingulate        lh_isthmuscingulate
                                   display         lobe
      1  Banks of Superior Temporal Sulcus     temporal
      2          Caudal Anterior Cingulate    cingulate
      3              Caudal Middle Frontal      frontal
      4                    Corpus Callosum white matter
      5                             Cuneus    occipital
      6                         Entorhinal     temporal
      7                           Fusiform     temporal
      8                  Inferior Parietal     parietal
      9                  Inferior Temporal     temporal
      10                 Isthmus Cingulate    cingulate
    Message
      ... with 60 more rows

# print.ggseg_atlas rendering branches / prints an atlas with no 3D geometry as none

    Code
      print(atlas)
    Message
      
      -- test ggseg atlas ------------------------------------------------------------
      Type: cerebellar
      Regions: 1
      Hemispheres: left
      Views: lateral
      Palette: x
      Rendering: v ggseg
      x ggseg3d (none)
      --------------------------------------------------------------------------------
    Output
        hemi  region      label display
      1 left frontal lh_frontal frontal

# print.ggseg_atlas rendering branches / prints a polygon atlas summary with views

    Code
      print(poly_atlas)
    Message
      
      -- dk ggseg atlas --------------------------------------------------------------
      Type: cortical
      Regions: 35
      Hemispheres: left, right
      Views: inferior, lateral, medial, superior
      Palette: v
      Rendering: v ggseg
      v ggseg3d (vertices)
      --------------------------------------------------------------------------------
    Output
         hemi                  region                      label
      1  left                bankssts                lh_bankssts
      2  left caudalanteriorcingulate lh_caudalanteriorcingulate
      3  left     caudalmiddlefrontal     lh_caudalmiddlefrontal
      4  left          corpuscallosum          lh_corpuscallosum
      5  left                  cuneus                  lh_cuneus
      6  left              entorhinal              lh_entorhinal
      7  left                fusiform                lh_fusiform
      8  left        inferiorparietal        lh_inferiorparietal
      9  left        inferiortemporal        lh_inferiortemporal
      10 left        isthmuscingulate        lh_isthmuscingulate
                                   display         lobe
      1  Banks of Superior Temporal Sulcus     temporal
      2          Caudal Anterior Cingulate    cingulate
      3              Caudal Middle Frontal      frontal
      4                    Corpus Callosum white matter
      5                             Cuneus    occipital
      6                         Entorhinal     temporal
      7                           Fusiform     temporal
      8                  Inferior Parietal     parietal
      9                  Inferior Temporal     temporal
      10                 Isthmus Cingulate    cingulate
    Message
      ... with 60 more rows

