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
