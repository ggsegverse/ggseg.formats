# A minimal compliant `core`: every label is a parcel, so nothing in it is
# contextual geometry. Context is expressed by geometry WITHOUT a core row.
core_of <- function(labels, region = labels) {
  data.frame(label = labels, region = region, stringsAsFactors = FALSE)
}
