# DK (Desikan-Killiany) cortical atlas metadata
#
# One row per raw FreeSurfer aparc annotation label. The annotation names are
# already clean and hemisphere-free, so `label` and `region` are identical and
# there is no `hemi` column (hemisphere is assigned per annotation file when
# the atlas is built). `lobe` groups regions.
#
# `display` holds the curated long-form display name, title-cased as every
# `display` in the ecosystem is. Its words are the ones CRAN 0.0.4 shipped as
# `region`, because the annotation's spelled-out names already read well; that
# is a coincidence, not the contract, and the casing differs.
# Migration from the old keys goes through `legacy_region_map()`.
#
# Based on: https://surfer.nmr.mgh.harvard.edu/fswiki/CorticalParcellation

dk_metadata <- data.frame(
  label = c(
    "bankssts",
    "caudalanteriorcingulate",
    "caudalmiddlefrontal",
    "corpuscallosum",
    "cuneus",
    "entorhinal",
    "frontalpole",
    "fusiform",
    "inferiorparietal",
    "inferiortemporal",
    "insula",
    "isthmuscingulate",
    "lateraloccipital",
    "lateralorbitofrontal",
    "lingual",
    "medialorbitofrontal",
    "middletemporal",
    "paracentral",
    "parahippocampal",
    "parsopercularis",
    "parsorbitalis",
    "parstriangularis",
    "pericalcarine",
    "postcentral",
    "posteriorcingulate",
    "precentral",
    "precuneus",
    "rostralanteriorcingulate",
    "rostralmiddlefrontal",
    "superiorfrontal",
    "superiorparietal",
    "superiortemporal",
    "supramarginal",
    "temporalpole",
    "transversetemporal"
  ),
  display = c(
    "Banks of Superior Temporal Sulcus",
    "Caudal Anterior Cingulate",
    "Caudal Middle Frontal",
    "Corpus Callosum",
    "Cuneus",
    "Entorhinal",
    "Frontal Pole",
    "Fusiform",
    "Inferior Parietal",
    "Inferior Temporal",
    "Insula",
    "Isthmus Cingulate",
    "Lateral Occipital",
    "Lateral Orbitofrontal",
    "Lingual",
    "Medial Orbitofrontal",
    "Middle Temporal",
    "Paracentral",
    "Parahippocampal",
    "Pars Opercularis",
    "Pars Orbitalis",
    "Pars Triangularis",
    "Pericalcarine",
    "Postcentral",
    "Posterior Cingulate",
    "Precentral",
    "Precuneus",
    "Rostral Anterior Cingulate",
    "Rostral Middle Frontal",
    "Superior Frontal",
    "Superior Parietal",
    "Superior Temporal",
    "Supramarginal",
    "Temporal Pole",
    "Transverse Temporal"
  ),
  lobe = c(
    "temporal",
    "cingulate",
    "frontal",
    "white matter",
    "occipital",
    "temporal",
    "frontal",
    "temporal",
    "parietal",
    "temporal",
    "insula",
    "cingulate",
    "occipital",
    "frontal",
    "occipital",
    "frontal",
    "temporal",
    "frontal",
    "temporal",
    "frontal",
    "frontal",
    "frontal",
    "occipital",
    "parietal",
    "cingulate",
    "frontal",
    "parietal",
    "cingulate",
    "frontal",
    "frontal",
    "parietal",
    "temporal",
    "parietal",
    "temporal",
    "temporal"
  )
)

dk_metadata$region <- dk_metadata$label

dk_metadata <- dk_metadata[, c("label", "region", "display", "lobe")]
