# HippUnfold subfield atlas metadata
#
# One row per subfield, keyed on the hemisphere-free `region` the pipeline
# derives from the label. `display` is the curated display name; the GIFTI
# label table spells the subfields out already, so these only expand the
# abbreviations.

hippunfold_metadata <- data.frame(
  region = c("subiculum", "ca1", "ca2", "ca3", "ca4"),
  display = c("subiculum", "CA1", "CA2", "CA3", "CA4")
)
