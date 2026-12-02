# Changelog

## ggseg.formats 0.0.4.9042

### Breaking changes

- [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.md)’s
  core column `group` is now `tract_group`. `group` is ggplot2’s, and
  `ggseg` assigns it per polygon feature, so the tract classification
  could not survive being drawn – the 2D path already renamed it to
  `.group` to get it out of the way. Read it as
  `atlas_core(tracula())$tract_group`.
- [`atlas_core_add()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_core_add.md)
  refuses a column named `x`, `y`, `group`, `subgroup`, `PANEL` or
  `flipped_aes`. Those belong to the plotting packages, and a
  classification under one of those names is overwritten at draw time
  rather than drawn.

### New features

- [`join_atlas_data()`](https://ggsegverse.github.io/ggseg.formats/reference/join_atlas_data.md)
  and
  [`resolve_join_keys()`](https://ggsegverse.github.io/ggseg.formats/reference/resolve_join_keys.md)
  put the rule for joining a caller’s data onto an atlas in one place,
  so every plotting package agrees. `label` is taken alone when present,
  since it is unique and the other keys can only remove matches;
  otherwise `region` and `hemi`. Rows matching no atlas row are reported
  by an anti-join over every key rather than dropped in silence, and a
  column the atlas already defines keeps the caller’s name while the
  atlas’s moves to `atlas_<name>`.
