# An S7 atlas cannot be constructed invalid; these fixtures can.
legacy_list_atlas <- function(atlas) {
  structure(
    as.list(atlas),
    class = c(
      paste0(atlas_type(atlas), "_atlas"),
      "ggseg_atlas",
      "list"
    )
  )
}

# An atlas serialised before `space` existed carries a frozen class that never
# declared the property, so S7 refuses to set it. S7 stores that class on the
# object as `_S7_class`, which is what makes an old .rda keep its old class.
# Built here rather than taken from a bundled atlas: every bundled atlas now
# carries the live class, and a fixture that depends on one happening to be
# stale rots the day it is rebuilt.
pre_space_atlas <- function(atlas = dk()) {
  frozen <- S7::S7_class(atlas)
  properties <- frozen@properties
  properties$space <- NULL
  attr(atlas, "_S7_class") <- S7::new_class(
    frozen@name,
    properties = properties,
    validator = frozen@validator
  )
  atlas
}
