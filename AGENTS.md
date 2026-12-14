# AGENTS.md — ggseg.formats

Contributor guide for AI agents working in this repository. The goal is
to extend or fix the package **without breaking its intended structure
or its contract with the rest of the `ggsegverse` ecosystem**. Read this
before touching `R/`, `data-raw/`, or the atlas objects.

## What this package is

`ggseg.formats` is the foundational data-structure package of the
[`ggsegverse`](https://ggsegverse.github.io/ggseg/). It owns the
`ggseg_atlas` S7 class and the accessor API that `ggseg` (2D), `ggseg3d`
(3D), and `ggseg.extra` build on. It ships bundled atlases and
FreeSurfer stat readers — it does **not** itself do the high-level
plotting beyond a base-R
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) overview.

Because it sits at the bottom of the dependency tree, **any change to
the class shape, accessor signatures, or atlas object contents is a
breaking change for downstream packages**. Treat the public API as a
contract. When in doubt, add behaviour behind a new accessor rather than
mutating an existing structure.

Dependencies are deliberately lean: `Imports` is only `cli`,
`lifecycle`, `rlang`, `sfheaders`. `sf` is in **Suggests** (see
sf-optional below). Do not add Imports without a strong reason — the
ecosystem values a light base.

### What belongs here, and what belongs in ggseg.extra

The line is the **audience**, not the dependencies. This package owns
the class and its contract: constructing an atlas, validating it,
reading it, reshaping a finished one, and migrating its files.
`ggseg.extra` owns deriving geometry from neuroimaging sources, and the
diagnostics and clean-ups that only make sense while doing that.

So the question for a new function is not “could this live in
ggseg.formats” — a function needing nothing but accessors always could.
It is **“would someone reach for this on a finished atlas while
preparing a visualisation?”** If it is something only the person
building an atlas does, it belongs in `ggseg.extra` even when it would
import cleanly here.

Worked examples, because the distinction is easy to get backwards:

- `ggseg.extra::atlas_view_remove_sparse()` depends on nothing but this
  package’s accessors and `cli`, and still belongs there: it exists
  because the volumetric pipelines tile a bounding box and leave slabs
  where no structure is, and every call site is a build script.
- [`atlas_views_empty()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_views_empty.md)
  belongs here, because a view drawing nothing is usually a consequence
  of the *user’s* own editing — remove the ventricles, prune small
  depictions — and clearing it is visualisation prep.
- [`convert_legacy_brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/convert_legacy_brain_atlas.md)
  and
  [`migrate_atlas_files()`](https://ggsegverse.github.io/ggseg.formats/reference/migrate_atlas_files.md)
  smell like “creation” but belong here: they are about the *format*,
  not about source data.
- `set_atlas_polygons()` stays internal. Replacing an atlas’s geometry
  wholesale is something a builder does having just computed new
  geometry, not something a user does preparing a plot.

## The `ggseg_atlas` object

Built and validated by the
[`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
constructor in
[ggseg_atlas.R](https://ggsegverse.github.io/R/ggseg_atlas.R) — treat
that constructor as the authoritative signature, not any argument list
copied here. An atlas is an **S7 object** with these properties:

- `atlas` — short name string (e.g. `"dk"`).
- `type` — the atlas kind. **Read-only, and computed from the class**,
  so the type and the class cannot disagree. Retyping means constructing
  a new atlas;
  [`set_atlas_type()`](https://ggsegverse.github.io/ggseg.formats/reference/set_atlas_type.md)
  does that for you.
- `palette` — named character vector of hex colours, keyed by `label`.
- `core` — data.frame, **one row per region**, required columns `hemi`,
  `region`, `label`; may carry extra metadata columns (lobe, network,
  Brodmann, …).
- `data` — a `ggseg_atlas_data` object matching `type`, built by the
  per-type constructors in
  [ggseg_atlas_data.R](https://ggsegverse.github.io/R/ggseg_atlas_data.R).
- `provenance` — optional record of how the atlas was built.

### Use accessors. Read slots as little as possible.

**`$` is not part of the interface.** `atlas$core` is an error. Every
property has an accessor, and the accessor is what you call — not
because `@` does not work, but because the accessor answers the question
you actually have and keeps working across representations.

Reach for the accessor that fits the question, not the one that fits the
storage: `atlas_labels(atlas)`, not `atlas_core(atlas)$label`;
`atlas_meshes(atlas)`, not `atlas_data(atlas)$meshes`. If no accessor
fits, that is a gap to fill in
[atlas_accessors.R](https://ggsegverse.github.io/R/atlas_accessors.R),
not a reason to reach past them.

Inside this package, code that may be handed either an S7 atlas or a
legacy tagged list reads through `atlas_slot()`, which is the single
place that difference is handled. It is internal — downstream packages
have the accessors and nothing else.

### The type vocabulary is the class hierarchy

    ggseg_atlas (abstract)
    ├── cortical_atlas
    ├── subcortical_atlas
    │   └── white_matter_atlas
    ├── tract_atlas
    └── cerebellar_atlas

The abstract parent cannot be instantiated, so an atlas of an unknown
type is unrepresentable rather than merely rejected. Adding a type means
adding a subclass — and it stays a discussion to raise with the
maintainers first.

The class vector carries both the qualified S7 names and the unqualified
tags (`cortical_atlas`, `ggseg_atlas`) that
[`inherits()`](https://rdrr.io/r/base/class.html) and the `is_*_atlas()`
predicates ask for. The unqualified tags **lead**, because `class(x)[1]`
reads better unqualified in an error message. They do not decide which
method runs: the base generics are registered against both the S7 class
and the S3 class, so either representation finds the same function
whatever the class vector looks like.

### One mechanism per base generic

Every method this package puts on a base generic –
[`print()`](https://rdrr.io/r/base/print.html),
[`plot()`](https://rdrr.io/r/graphics/plot.default.html),
[`as.list()`](https://rdrr.io/r/base/list.html),
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html),
[`names()`](https://rdrr.io/r/base/names.html) – is registered with
[`S7::method()`](https://rconsortium.github.io/S7/reference/method.html),
in `R/zzz_methods.R`. That includes the methods for plain S3 classes
like `brain_polygons`, which are registered with
[`S7::new_S3_class()`](https://rconsortium.github.io/S7/reference/new_S3_class.html).

This is not a style preference. A package must not mix S7 and S3 methods
on the *same* base generic. S7 leaves a sentinel named after the generic
in the package namespace when it registers a method there, and
`pkgload`’s unregister path resolves the generic for every `S3method()`
entry it finds, hits the sentinel, and aborts
[`devtools::load_all()`](https://devtools.r-lib.org/reference/load_all.html)
with:

``` R
Error in `fn_env()`: `fn` must be a function,
not a <S7_generic_sentinel> object.
```

Either mechanism used consistently is fine. Verified against S7 1.0.0
and pkgload 1.5.3, reduced to a two-line package. So: adding a `print`
method for a new payload class means adding it to `R/zzz_methods.R`, not
writing `#' @export print.newclass`.

The registrations live in `R/zzz_methods.R` because a top-level
[`S7::method()`](https://rconsortium.github.io/S7/reference/method.html)
call resolves its function at source time, and R collates alphabetically
– registering a function defined in `mesh_space.R` from an earlier file
fails with “object not found”.

Registering the atlas methods against both the S7 class and
`new_S3_class("ggseg_atlas")` is what lets a current atlas and a legacy
list atlas find the same function, and means dispatch does not depend on
the order of the class vector.

### Bump the schema version when stored atlases go stale

A serialized S7 atlas carries a frozen copy of its class. Add a property
and every atlas built before it fails on read of that property while
[`S7::validate()`](https://rconsortium.github.io/S7/reference/validate.html)
still passes, because the validator it runs is the frozen one. Roughly
150 atlases live in `R/sysdata.rda` files across the atlas packages,
each built by whichever `ggseg.formats` was current that day.

So: bump
[`atlas_schema_version()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_schema_version.md)
whenever an atlas built by the previous version would be wrong or
incomplete under the current one – a property added or removed, an
invariant tightened, a slot’s meaning changed – and rebuild
`R/sysdata.rda` in the same change, or the package’s own atlases are
stale. Do not bump for a new accessor, a new verb, or a fix that leaves
stored data alone; a bump costs every published atlas an upgrade.

### Validation is in two places, and they must be kept in step

The constructor carries the full diagnosis: cli bullets, a condition
class per defect, and warning-level nudges about schema gaps that are
not yet errors. The S7 validator can only return a string, and it runs
on **every property assignment**, so it carries the cheap invariants
that must never be false. A check added to one is not enforced by the
other until it is added there too.

A consequence worth knowing: an S7 atlas cannot be constructed invalid,
so a test that needs a malformed atlas builds a legacy tagged list
instead — see `legacy_list_atlas()` in the test helpers.
[`assert_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/assert_ggseg_atlas.md),
`validate_ggseg_atlas()` and
[`is_ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/is_ggseg_atlas.md)
now serve that legacy path.

### The 2D `geom` slot (sf-optional)

2D geometry lives in a **single `geom` slot** inside `data`, holding
*either*:

- an `sf` data.frame (`label`, `view`, `geometry`), **or**
- a `brain_polygons` data.frame (sf-free, see
  [`sf_to_polygons()`](https://ggsegverse.github.io/ggseg.formats/reference/sf_to_polygons.md)).

The class of `geom` selects the rendering path. Atlases released before
the unified slot store geometry in a legacy slot, and the accessors fall
back to it. **Never reach into the raw geometry slots directly** —
always go through the `atlas_*()` accessor family in
[atlas_accessors.R](https://ggsegverse.github.io/R/atlas_accessors.R),
which is the single place that handles the legacy fallback, the
sf⇄polygon conversion, and guarding every sf-producing path with
[`require_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/require_sf.md).
When a new code path needs geometry, call an existing accessor or add
one; never special-case the storage layout at the call site.

## Bundled atlases

The package ships a small set of ready-made atlases, each returned by a
zero-arg accessor that hands back an internal `sysdata` object
([atlases.R](https://ggsegverse.github.io/R/atlases.R)). The current
set:

| fn | type | source |
|----|----|----|
| [`dk()`](https://ggsegverse.github.io/ggseg.formats/reference/dk.md) | cortical | Desikan-Killiany (FreeSurfer `aparc`) |
| [`aseg()`](https://ggsegverse.github.io/ggseg.formats/reference/aseg.md) | subcortical | FreeSurfer `aseg` segmentation |
| [`tracula()`](https://ggsegverse.github.io/ggseg.formats/reference/tracula.md) | tract | TRACULA white-matter bundles (MNI) |
| [`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.md) | cerebellar | SUIT lobular atlas (polygon `geom`) |

The backing objects live in `R/sysdata.rda`. **Do not hand-edit
`sysdata.rda`.** Regenerate it from the scripts in
[data-raw/](https://ggsegverse.github.io/data-raw): the `make_*`
builders feed `make_sysdata.R`.
[`suit()`](https://ggsegverse.github.io/ggseg.formats/reference/suit.md)
is the reference example for the sf-optional polygon format. To add an
atlas, add its builder under `data-raw/`, wire it into the sysdata
build, and expose it through a zero-arg accessor following the same
pattern — don’t break the existing ones.

## sf-optional discipline

`sf` is a Suggests, not an Imports. Every code path that uses `sf` must:

1.  Call `require_sf("<what>")` first, which aborts with an actionable
    message pointing to the polygon alternative
    ([`as_polygon_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/as_polygon_atlas.md)),
    **or**
2.  Branch on `has_sf()` when a graceful fallback exists, **or**
3.  Not use `sf` at all, which is usually the right answer.

**When a gate is warranted.** `sf` is required only for computation that
needs GEOS, GDAL or PROJ: `st_difference`, `st_intersection`,
`st_union`, `st_sym_difference`, `st_make_valid`, `st_area`, `st_bbox`,
`st_cast`, and CRS transforms. Everything else — reading coordinates out
of a geometry, building a geometry, restoring the `sf` class and its
`sf_column` attribute — goes through `sfheaders`, which is an Imports
and has no system dependencies. Reach for
[`sfheaders::sfg_to_df()`](https://dcooley.github.io/sfheaders/reference/sfg_to_df.html)
/ `sfc_to_df()` to read and the `sf_*()` / `sfc_*()` / `sfg_*()`
constructors to build. A gate in front of work that only reads or builds
geometry is a bug, not caution: it refuses something the package can do.

Two paths may keep a gate even though they touch no GEOS, because
handing back an `sf` object is their entire purpose and a caller who
wants one wants `sf` too:
[`atlas_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_sf.md)
and `as.data.frame.ggseg_atlas()`.

**Never rely on an `sf::` call for its namespace-load side effect.**
Calling `sf::anything()` loads the `sf` namespace, which registers
`merge.sf`, `[.sf` and the rest. Code *below* such a call can therefore
depend on those methods without naming them, and deleting the call —
even one whose return value is provably an identity — silently drops the
`sf` class and `sf_column` attribute from a later
[`merge()`](https://rdrr.io/r/base/merge.html) or `[`. This has already
shipped once and been reverted. When a path must return an `sf`-classed
object without `sf`, set the class and `sf_column` attribute explicitly,
as
[`polygons_to_sf()`](https://ggsegverse.github.io/ggseg.formats/reference/polygons_to_sf.md)
does.

In tests, gate sf-only assertions with `skip_if_not_installed("sf")`,
and use `local_mocked_bindings(has_sf = function() FALSE)` to exercise
the no-sf path. The package and its full test suite must pass with `sf`
**uninstalled**. See
[sf_availability.R](https://ggsegverse.github.io/R/sf_availability.R).

## Code style

- **Formatter: `air`** (tidyverse style), *not* styler. CI runs
  `air format --check .` — run `air format .` before committing.
- **Linter: `lintr`** via `lint_package()`. Config in
  [.lintr](https://ggsegverse.github.io/.lintr): default linters,
  80-char lines, `cyclocomp` and `object_usage` disabled. Keep lines ≤
  80.
- Follow the global R standards: tidyverse style, self-explanatory
  names, **no comments except to explain a necessary workaround**,
  base-R patterns where they fit.
- **User-facing messages use `cli`**
  (`cli::cli_abort/cli_warn/cli_inform`), never
  `stop`/`warning`/`message`/`cat`. Use cli inline markup (`{.arg}`,
  `{.cls}`, `{.val}`, `{.fn}`, `{.run}`).
- Deprecations go through `lifecycle` (see
  [`brain_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)
  →
  [`ggseg_atlas()`](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.md)),
  not ad-hoc warnings.

## Documentation

- roxygen2 with **markdown enabled**; regenerate with
  [`devtools::document()`](https://devtools.r-lib.org/reference/document.html),
  never edit `man/*.Rd` or `NAMESPACE` by hand.
- Shared `@param` blocks live in
  [man-roxygen/](https://ggsegverse.github.io/man-roxygen)
  (`@template geom`, `@template geom_dots`) — reuse them for new
  geometry arguments rather than re-documenting.
- Use `@family` tags to keep atlases and accessors grouped in the
  reference index. Exported atlas builders carry full `@references` with
  `\doi{}`.
- Keep `README.Rmd` as the source of truth (knit to `README.md`); edit
  the `.Rmd`. Preserve existing vignette content — only change sections
  explicitly requested.

## Testing

- **testthat 3e**, `describe()`/`it()` structure (config:
  `Config/testthat/edition: 3`). Mirror file names: `R/foo.R` →
  `tests/testthat/test-foo.R`.
- **100% line coverage is a CI gate.** Ship every new function, branch,
  and conditional with a test that exercises it, in the same change.
  “Add tests later” is not acceptable here.
- Prefer focused expectations (`expect_s3_class`, `expect_identical`,
  `expect_error(.., "message")`). Match error messages on a stable
  substring.
- Keep test output clean (no stray prints/warnings); use `withr` for any
  state changes.
- **Do not namespace testthat inside `it()` bodies** —
  `tests/testthat.R` attaches it, so write
  `skip_if_not_installed("sf")`. The exception is a call inside a
  **top-level function** in a `helper-*.R` or test file: `testthat` is a
  Suggests, so `object_usage_linter` cannot resolve the bare symbol
  there and CI fails with “no visible global function definition”. Those
  few sites keep the `testthat::` prefix; it is not decoration.

## CI gates (all must be green before merge)

- **R-CMD-check** — multi-OS / multi-R matrix.
- **code-quality** — `air format --check` +
  [`lintr::lint_package()`](https://lintr.r-lib.org/reference/lint.html),
  **plus a `goodpractice` hard gate** running the union of all
  goodpractice and tidyverse checks (only
  `lintr_strings_as_factors_linter` is excluded; the package Depends on
  R ≥ 4.1.0 where `stringsAsFactors = FALSE` already).
- **test-coverage** — must stay at 100%.
- **ecosystem-check** (manual `workflow_dispatch`) — installs and
  `R CMD check`s `ggseg`, `ggseg3d`, and `ggseg.extra` against your
  branch. Run this for any change to the class, accessors, or atlas data
  shape to confirm you haven’t broken downstream packages.

Treat “merged with green CI” as done — not “code written”.

## Maintaining package infrastructure

- Update **`NEWS.md`** for every user-visible change, under the current
  development heading, grouped (e.g. *sf-optional migration*, *Internal
  & tooling*). Flag breaking changes explicitly.
- Update **`DESCRIPTION`** (and bump the dev version) when changing
  deps, exports surface, or metadata.
- `man/`, `NAMESPACE`, and `codemeta.json` are generated — regenerate,
  don’t hand-edit.

## Workflow expectations

- **Feature branches only** — never commit to `main` unless explicitly
  told.
- Stage paths explicitly; never `git add .`/`-A` (pre-existing WIP must
  not be swept in).
- Open a PR with a Summary, and shepherd it to green CI. Add a Test Plan
  section only for verification CI does not perform – manual checks,
  depends-only runs, snapshot acceptance rationale. Never restate checks
  CI already proves green (formatter, linter, test counts, check
  status).
- Local pre-PR loop: `air format .` →
  [`devtools::document()`](https://devtools.r-lib.org/reference/document.html)
  → [`devtools::test()`](https://devtools.r-lib.org/reference/test.html)
  →
  [`lintr::lint_package()`](https://lintr.r-lib.org/reference/lint.html)
  →
  [`devtools::check()`](https://devtools.r-lib.org/reference/check.html).
  Fix the formatter/linter before committing; do not suppress lints to
  paper over a failure.
