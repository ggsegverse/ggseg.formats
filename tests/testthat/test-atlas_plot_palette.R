uniform_palette <- function(atlas, colour = "#000000") {
  stats::setNames(rep(colour, nrow(atlas_core(atlas))), atlas_core(atlas)$label)
}

describe("is_context_label()", {
  it("treats labels absent from core as context, and nothing else", {
    expect_identical(
      is_context_label(c("a", "b"), core_of("a")),
      c(FALSE, TRUE)
    )
  })

  it("never consults the label's name", {
    # The old rule demoted any label matching a reserved backdrop name, even
    # one sitting in core. That demoted a real parcel named `cerebellum` and
    # missed backdrop a third-party atlas named anything else. core decides.
    backdrop_names <- c(
      "cortex",
      "cortex_",
      "lh_unknown",
      "Background",
      "medial_wall",
      "cerebellum"
    )
    expect_false(any(
      is_context_label(backdrop_names, core_of(backdrop_names))
    ))
    expect_true(all(
      is_context_label(backdrop_names, core_of("something_else"))
    ))
  })

  it("is how the four template atlases express their backdrop", {
    # Each carries backdrop geometry with no core row, and no core row that is
    # not a parcel. They are the shape every other atlas is measured against.
    for (atlas in list(dk(), aseg(), tracula(), suit())) {
      core <- atlas_core(atlas)
      expect_false(anyNA(core$region))
      expect_false(any(is_context_label(core$label, core)))
    }
  })

  it("marks dk's medial wall as context, and its parcels as parcels", {
    core <- atlas_core(dk())
    expect_true(all(is_context_label(c("lh_unknown", "rh_unknown"), core)))
    expect_false(any(is_context_label(core$label, core)))
  })
})

describe("palette_is_usable()", {
  it("rejects a missing or empty palette", {
    expect_false(palette_is_usable(NULL, core = core_of(c("a", "b"))))
    expect_false(palette_is_usable(character(0), core = core_of(c("a", "b"))))
  })

  it("rejects a palette giving every region the same colour", {
    pal <- c(a = "#FF0000", b = "#FF0000", c = "#FF0000")
    expect_false(palette_is_usable(pal, core = core_of(names(pal))))
  })

  it("rejects an all-black palette", {
    pal <- c(a = "#000000", b = "#000000")
    expect_false(palette_is_usable(pal, core = core_of(names(pal))))
  })

  it("ignores case when comparing colours", {
    pal <- c(a = "#ff0000", b = "#FF0000")
    expect_false(palette_is_usable(pal, core = core_of(names(pal))))
  })

  it("accepts a palette whose regions differ", {
    pal <- c(a = "#FF0000", b = "#00FF00")
    expect_true(palette_is_usable(pal, core = core_of(names(pal))))
  })

  it("accepts a dark but varied palette", {
    pal <- c(a = "#010203", b = "#030201")
    expect_true(palette_is_usable(pal, core = core_of(names(pal))))
  })

  it("accepts a single-region palette, which cannot be uniform", {
    expect_true(palette_is_usable(c(a = "#000000"), core = core_of("a")))
  })

  it("does not let a grey medial wall rescue a uniform palette", {
    pal <- c(a = "#000000", b = "#000000", lh_unknown = "#BEBEBE")
    # The medial wall is backdrop because it has no core row, which is how dk
    # carries it. Only `a` and `b` are judged, and they are the same colour.
    expect_false(palette_is_usable(
      pal,
      core = core_of(c("a", "b")),
      labels = names(pal)
    ))
  })

  it("counts a missing entry as a distinguishing state", {
    pal <- c(a = "#000000")
    expect_true(palette_is_usable(
      pal,
      core = core_of(c("a", "b")),
      labels = c("a", "b")
    ))
  })
})

describe("fallback_palette()", {
  it("gives every region its own colour", {
    cols <- fallback_palette(c("a", "b", "c"), core_of(c("a", "b", "c")))
    expect_length(unique(cols[c("a", "b", "c")]), 3L)
    expect_true(all(grepl("^#[0-9A-Fa-f]{6}$", cols)))
  })

  it("keeps context grey", {
    cols <- fallback_palette(c("a", "cortex_", "lh_unknown"), core_of("a"))
    expect_identical(unname(cols["cortex_"]), context_fill_colour)
    expect_identical(unname(cols["lh_unknown"]), context_fill_colour)
    expect_false(unname(cols["a"]) == context_fill_colour)
  })

  it("is deterministic", {
    expect_identical(
      fallback_palette(letters, core_of(letters)),
      fallback_palette(letters, core_of(letters))
    )
  })
})

describe("atlas_plot_palette()", {
  it("errors on a non-atlas", {
    expect_error(atlas_plot_palette(list()), "ggseg_atlas")
  })

  it("returns a usable palette untouched", {
    expect_identical(atlas_plot_palette(dk()), atlas_palette(dk()))
    expect_identical(atlas_plot_palette(aseg()), atlas_palette(aseg()))
  })

  it("falls back with a warning naming the atlas for a uniform palette", {
    a <- suppressWarnings(set_atlas_palette(
      dk(),
      uniform_palette(dk(), "#FF0000")
    ))
    expect_warning(atlas_plot_palette(a), "dk")
    cols <- suppressWarnings(atlas_plot_palette(a))
    expect_gt(length(unique(cols[atlas_core(a)$label])), 1L)
  })

  it("falls back for an all-black palette", {
    a <- suppressWarnings(set_atlas_palette(dk(), uniform_palette(dk())))
    cols <- suppressWarnings(atlas_plot_palette(a))
    expect_false(any(cols[atlas_core(a)$label] == "#000000"))
  })

  it("keeps context grey when falling back", {
    a <- suppressWarnings(set_atlas_palette(aseg(), uniform_palette(aseg())))
    cols <- suppressWarnings(atlas_plot_palette(a))
    context <- setdiff(names(cols), atlas_core(a)$label)
    expect_gt(length(context), 0L)
    expect_true(all(cols[context] == context_fill_colour))
  })

  it("keeps the backdrop grey when falling back", {
    # aseg's `cortex` backdrop carries geometry and no core row, which is how
    # the template atlases express it. A uniform palette forces the fallback;
    # the backdrop must still come back grey rather than take a parcel colour.
    a <- suppressWarnings(set_atlas_palette(aseg(), uniform_palette(aseg())))
    cols <- suppressWarnings(atlas_plot_palette(a))
    expect_identical(unname(cols["cortex"]), context_fill_colour)
  })

  it("tells the atlas author when core carries the backdrop instead", {
    # The one way an atlas defeats the rule: put backdrop in core, where it is
    # then coloured and ordered as a parcel. The fix belongs to the atlas, so
    # the signal goes to its author at construction.
    extra <- atlas_core(aseg())[1, , drop = FALSE]
    extra$region <- "cortex"
    extra$label <- "cortex_"
    core <- rbind(atlas_core(aseg()), extra)
    expect_message(
      assert_atlas_core(core, "backdrop-in-core"),
      class = "ggseg.formats_core_context"
    )
  })

  it("stays silent for an atlas whose core is only parcels", {
    expect_no_message(assert_atlas_core(atlas_core(dk()), "dk-compliant"))
  })

  it("falls back silently when the atlas carries no palette at all", {
    a <- dk()
    a@palette <- NULL
    cols <- expect_no_warning(atlas_plot_palette(a))
    expect_gt(length(unique(cols[atlas_core(a)$label])), 1L)
  })
})

describe("plot.ggseg_atlas() with an unusable palette", {
  it("warns and draws distinguishable colours", {
    local_null_pdf()
    a <- suppressWarnings(set_atlas_palette(dk(), uniform_palette(dk())))
    expect_warning(plot(a), "usable colour palette")
  })

  it("leaves a well-formed palette alone", {
    local_null_pdf()
    expect_no_warning(plot(dk()))
  })
})
