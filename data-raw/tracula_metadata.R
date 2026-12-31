# TRACULA tract metadata
#
# One row per FreeSurfer TRACULA tract. `label` is the atlas identifier: the
# name TRACULA writes its per-pathway outputs under, which carries a trailing
# .bbr.prep. That suffix names a processing step rather than the tract, but it
# is what FreeSurfer emits and what users join their own tables on, so it is
# the canonical key. `label_short` is the same identifier with the suffix
# stripped -- the name FreeSurferColorLUT.txt gives the pathway (ids
# 5100-5399). `hemi` and `region` are derived mechanically from `label_short`
# (the lh./rh. prefix becomes `hemi`, the remainder with dots spaced becomes
# `region`); `tract_group` classifies tracts. Not `group`: ggplot2 owns that
# name, and ggseg assigns it per polygon feature.
#
# `display` holds the curated long-form display name: fully spelled out, chosen
# to read well as a figure label or legend entry. It is deliberately NOT the
# `region` value the CRAN 0.0.4 release shipped -- several of those were
# mechanically derived and read poorly. Migration from the old keys goes
# through data-raw/legacy_regions.R and `legacy_region_map()` instead.
#
# Based on: https://surfer.nmr.mgh.harvard.edu/fswiki/Tracula

tracula_metadata <- data.frame(
  label_short = c(
    # Corpus callosum segments
    "cc.rostrum",
    "cc.genu",
    "cc.bodyc",
    "cc.bodypf",
    "cc.bodypm",
    "cc.bodyp",
    "cc.bodyt",
    "cc.splenium",
    # Anterior commissure
    "acomm",
    # Middle cerebellar peduncle
    "mcp",
    # Left hemisphere tracts
    "lh.cst",
    "lh.af",
    "lh.ar",
    "lh.atr",
    "lh.cbd",
    "lh.cbv",
    "lh.emc",
    "lh.fat",
    "lh.fx",
    "lh.ilf",
    "lh.mlf",
    "lh.or",
    "lh.slf1",
    "lh.slf2",
    "lh.slf3",
    "lh.uf",
    # Right hemisphere tracts
    "rh.cst",
    "rh.af",
    "rh.ar",
    "rh.atr",
    "rh.cbd",
    "rh.cbv",
    "rh.emc",
    "rh.fat",
    "rh.fx",
    "rh.ilf",
    "rh.mlf",
    "rh.or",
    "rh.slf1",
    "rh.slf2",
    "rh.slf3",
    "rh.uf"
  ),
  display = c(
    # CC segments
    "Corpus Callosum Rostrum",
    "Corpus Callosum Genu",
    "Corpus Callosum Body Central",
    "Corpus Callosum Body Prefrontal",
    "Corpus Callosum Body Premotor",
    "Corpus Callosum Body Parietal",
    "Corpus Callosum Body Temporal",
    "Corpus Callosum Splenium",
    # Commissures
    "Anterior Commissure",
    # Cerebellar
    "Middle Cerebellar Peduncle",
    # Left tracts
    "Corticospinal Tract",
    "Arcuate Fasciculus",
    "Acoustic Radiation",
    "Anterior Thalamic Radiation",
    "Cingulum Dorsal",
    "Cingulum Ventral",
    "Extreme Capsule",
    "Frontal Aslant Tract",
    "Fornix",
    "Inferior Longitudinal Fasciculus",
    "Middle Longitudinal Fasciculus",
    "Optic Radiation",
    "Superior Longitudinal Fasciculus I",
    "Superior Longitudinal Fasciculus II",
    "Superior Longitudinal Fasciculus III",
    "Uncinate Fasciculus",
    # Right tracts (same names)
    "Corticospinal Tract",
    "Arcuate Fasciculus",
    "Acoustic Radiation",
    "Anterior Thalamic Radiation",
    "Cingulum Dorsal",
    "Cingulum Ventral",
    "Extreme Capsule",
    "Frontal Aslant Tract",
    "Fornix",
    "Inferior Longitudinal Fasciculus",
    "Middle Longitudinal Fasciculus",
    "Optic Radiation",
    "Superior Longitudinal Fasciculus I",
    "Superior Longitudinal Fasciculus II",
    "Superior Longitudinal Fasciculus III",
    "Uncinate Fasciculus"
  ),
  tract_group = c(
    rep("corpus callosum", 8),
    "commissure",
    "cerebellar",
    rep("projection", 1),
    rep("association", 3),
    rep("limbic", 3),
    rep("association", 2),
    rep("limbic", 1),
    rep("association", 5),
    rep("limbic", 1),
    rep("projection", 1),
    rep("association", 3),
    rep("limbic", 3),
    rep("association", 2),
    rep("limbic", 1),
    rep("association", 5),
    rep("limbic", 1)
  )
)

tracula_metadata$label <- paste0(tracula_metadata$label_short, ".bbr.prep")

tracula_metadata$hemi <- "midline"
tracula_metadata$hemi[grepl("^lh\\.", tracula_metadata$label_short)] <- "left"
tracula_metadata$hemi[grepl("^rh\\.", tracula_metadata$label_short)] <- "right"

tracula_metadata$region <- tracula_metadata$label_short |>
  sub("^(lh|rh)\\.", "", x = _) |>
  gsub("\\.", " ", x = _)

tracula_metadata <- tracula_metadata[,
  c("label", "label_short", "hemi", "region", "display", "tract_group")
]
