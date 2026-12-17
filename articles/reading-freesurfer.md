# Reading FreeSurfer output

FreeSurfer’s `recon-all` writes region-level measures – cortical
thickness, surface area, volume – into per-subject stats files, and its
`aparcstats2table` and `asegstats2table` commands summarise those across
subjects. ggseg.formats has three readers for them. This vignette is a
reference for what each one expects and what it gives back; for turning
the result into a figure, see
[`vignette("freesurfer-files", package = "ggseg")`](https://ggsegverse.github.io/ggseg/articles/freesurfer-files.html).

The chunks below are not evaluated, because they need a FreeSurfer
subjects directory.

``` r

library(ggseg.formats)
```

## One stats file at a time

[`read_freesurfer_stats()`](https://ggsegverse.github.io/ggseg.formats/reference/read_freesurfer_stats.md)
reads a single file:

``` r

stats_file <- file.path(Sys.getenv("SUBJECTS_DIR"), "bert/stats/lh.aparc.stats")

read_freesurfer_stats(stats_file)
```

You get one row per region and one column per measure, named from the
file’s own `# ColHeaders` line – so a `lh.aparc.stats` file gives 34
rows of `NumVert`, `SurfArea`, `GrayVol`, `ThickAvg` and the rest. The
reader checks that the header line and the table below it agree on the
number of columns, and errors rather than guessing if they don’t.

The region column arrives as `StructName` and is renamed to `label`,
which is the column the rest of the ecosystem joins on. Pass
`rename = FALSE` to keep FreeSurfer’s own spelling.

The file name carries the hemisphere, not the file contents, so the
labels come back bare: `bankssts`, not `lh_bankssts`. Prefix them
yourself, or use the next reader, which does it for you.

## Every subject at once

[`read_atlas_files()`](https://ggsegverse.github.io/ggseg.formats/reference/read_atlas_files.md)
walks a subjects directory recursively and reads every stats file whose
path matches a pattern:

``` r

read_atlas_files(Sys.getenv("SUBJECTS_DIR"), "aparc.stats$")
```

The result is the same measure columns as above, stacked, with a
`subject` column taken from the directory name and the hemisphere
already prefixed onto `label`.

Two things about the pattern are worth knowing. The trailing `$` is
doing real work: `"aparc.stats"` also matches `rh.aparc.a2009s.stats`,
so you would silently get two atlases mixed into one data frame. And the
pattern is matched against each file’s own name, not its path, so it
selects on atlas rather than on subject – narrow the subjects by
pointing `subjects_dir` at a smaller directory instead.

Whatever the pattern, only files ending in `.stats` are read, so a
pattern loose enough to reach a `.log` or a `.annot` will quietly skip
it rather than fail on it.

## Stats tables

[`read_freesurfer_table()`](https://ggsegverse.github.io/ggseg.formats/reference/read_freesurfer_table.md)
reads the wide tables produced by `aparcstats2table` and
`asegstats2table`, and returns them long:

``` r

read_freesurfer_table("aparc.volume.table")
```

Three columns: `subject`, `label`, `value`. Extra arguments go through
to [`read.table()`](https://rdrr.io/r/utils/read.table.html), except
`check.names`, which the reader needs to control so that FreeSurfer’s
label spellings survive –
[`read.table()`](https://rdrr.io/r/utils/read.table.html)’s default
would turn `rh_bankssts_volume` into a syntactic name.

These tables append the measure to every label, so `label` reads
`rh_bankssts_volume`. The `measure` argument strips that suffix and
renames `value` after it:

``` r

read_freesurfer_table("aparc.volume.table", measure = "volume")
```

Two caveats on what comes out. Tables carry whole-brain summary rows
alongside the regions – `eTIV` and `BrainSegVolNotVent` in an `aparc`
table – which match no atlas region and are left in for you to filter.
And `asegstats2table` uses FreeSurfer’s own subcortical spelling,
`Left-Thalamus-Proper`, where the bundled `aseg` atlas labels that
region `left_thalamus_proper`.
