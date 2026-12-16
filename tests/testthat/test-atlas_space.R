describe("atlas_spaces()", {
  it("is a closed vocabulary", {
    expect_identical(atlas_spaces(), c("mni305", "mni152"))
  })

  it("does not overlap atlas_templates(), which is a different question", {
    # "suit" was in both until 2026-12-09. One token meaning two things is
    # what made the space rule keep being reopened; see atlas_template().
    expect_length(intersect(atlas_spaces(), atlas_templates()), 0L)
  })
})

describe("atlas_space()", {
  it("reads back what the atlas was built with", {
    atlas <- ggseg_atlas(
      atlas = "test",
      type = "subcortical",
      core = atlas_core(aseg()),
      data = atlas_data(aseg()),
      space = "mni305"
    )

    expect_identical(atlas_space(atlas), "mni305")
  })

  it("is NULL when the space was not recorded", {
    atlas <- ggseg_atlas(
      atlas = "test",
      type = "subcortical",
      core = atlas_core(aseg()),
      data = atlas_data(aseg())
    )

    expect_null(atlas_space(atlas))
  })

  it("reports mni305 for the bundled subcortical atlas", {
    # aseg is built from fsaverage5's own aseg, so its meshes are already
    # MNI305 and the declaration records that without moving them.
    expect_identical(atlas_space(aseg()), "mni305")
  })

  it("reports the space the bundled tract atlas was built in", {
    # tracula is the only bundled atlas that records one, and the value is
    # what makes it combinable in 3D. `make_tracula_atlas.R` declares the
    # input as mni152; `resolve_anatomical_space()` records where the
    # geometry ends up, which is mni305.
    expect_identical(atlas_space(tracula()), "mni305")
  })

  it("is NULL for a cortical atlas, which has no coordinates to place", {
    # dk carries vertex indices into fsaverage5, so it has a surface and no
    # space. Reading the unset property must stay NULL rather than erroring:
    # S7::prop() errors on a property a serialised atlas never declared.
    expect_null(atlas_space(dk()))
    expect_identical(atlas_template(dk()), "fsaverage5")
    expect_true(is_ggseg_atlas(dk()))
  })
})

describe("the space vocabulary is enforced", {
  it("refuses a space outside the vocabulary", {
    expect_error(
      ggseg_atlas(
        atlas = "test",
        type = "subcortical",
        core = atlas_core(aseg()),
        data = atlas_data(aseg()),
        space = "mni999"
      ),
      "must be one of"
    )
  })

  it("refuses a space that is not a single string", {
    expect_error(
      ggseg_atlas(
        atlas = "test",
        type = "subcortical",
        core = atlas_core(aseg()),
        data = atlas_data(aseg()),
        space = c("mni305", "mni152")
      ),
      "single string"
    )
  })

  it("refuses a bad space set directly on the object", {
    atlas <- ggseg_atlas(
      atlas = "test",
      type = "subcortical",
      core = atlas_core(aseg()),
      data = atlas_data(aseg()),
      space = "mni305"
    )

    expect_error(
      S7::set_props(atlas, space = "mni999"),
      "@space must be one of"
    )
  })

  it("cannot be set on an atlas serialised before the property existed", {
    # Which is why populating the field needs the atlas rebuilt, not patched:
    # the class vector is frozen into the serialised object, so S7 refuses a
    # property that version of the class never declared. Every bundled atlas
    # now carries the live class, so the constraint is shown on a constructed
    # fixture and holds for the third-party atlases it really governs.
    expect_error(
      S7::set_props(pre_space_atlas(), space = "mni305"),
      "Property not found"
    )
    expect_no_error(S7::set_props(dk(), space = "mni305"))
  })
})


describe("a rebuilt atlas keeps the space it was built in", {
  # Every verb rebuilds rather than edits, and a rebuild that forgets the
  # space un-declares anatomy that never moved: the regions or views changed,
  # the coordinates did not. ggseg3d::add_atlas() then refuses to combine an
  # atlas that really is in a known space.
  #
  # Table-driven on purpose: a verb added later that reconstructs without
  # carrying `space` fails here rather than in somebody's atlas build.
  in_space <- function() {
    ggseg_atlas(
      atlas = "spaced",
      type = "subcortical",
      palette = atlas_palette(aseg()),
      core = atlas_core(aseg()),
      data = atlas_data(aseg()),
      space = "mni305"
    )
  }

  verbs <- list(
    atlas_region_remove = function(x) {
      # On a label, not a region: `match_on` defaults to "label", so a region
      # name matches nothing and the verb returns its input untouched -- which
      # let this row pass while testing nothing.
      atlas_region_remove(x, atlas_labels(x)[1])
    },
    atlas_region_keep = function(x) {
      atlas_region_keep(x, atlas_labels(x)[1])
    },
    atlas_region_rename = function(x) {
      atlas_region_rename(
        x,
        atlas_regions(x)[1],
        "renamed",
        match_on = "region"
      )
    },
    atlas_core_add = function(x) {
      atlas_core_add(
        x,
        data.frame(label = atlas_labels(x), extra = 1),
        by = "label"
      )
    },
    atlas_relabel = function(x) {
      atlas_relabel(x, stats::setNames("renamed_label", atlas_labels(x)[1]))
    },
    atlas_structure_reorder = function(x) {
      atlas_structure_reorder(x, rev(atlas_labels(x)))
    },
    set_atlas_type = function(x) {
      set_atlas_type(x, "subcortical")
    },
    migrate_atlas_display = function(x) {
      core <- atlas_core(x)
      core$display <- NULL
      migrate_atlas_display(set_atlas_core(x, core))
    }
  )

  for (nm in names(verbs)) {
    local({
      verb_name <- nm
      verb <- verbs[[nm]]
      it(paste(verb_name, "carries the space through"), {
        before <- in_space()
        out <- suppressMessages(suppressWarnings(verb(before)))

        # A verb that silently no-ops would carry the space trivially.
        # set_atlas_type to the same type is deliberately one, so it is
        # exempt; every other row must actually change the atlas.
        if (!verb_name %in% c("set_atlas_type", "migrate_atlas_display")) {
          expect_false(identical(rlang::hash(out), rlang::hash(before)))
        }
        expect_identical(atlas_space(out), "mni305")
      })
    })
  }

  it("leaves an atlas with no space without one", {
    # Constructed rather than taken from the bundled set: every subcortical
    # atlas built here now declares one, and a cortical atlas is NULL for a
    # different reason, so a verb could special-case it and still pass.
    unrecorded <- ggseg_atlas(
      atlas = "test",
      type = "subcortical",
      core = atlas_core(aseg()),
      data = atlas_data(aseg())
    )
    plain <- suppressMessages(
      atlas_region_remove(unrecorded, atlas_labels(unrecorded)[1])
    )
    expect_null(atlas_space(plain))
  })
})


describe("the surface a vertex atlas is drawn on", {
  # One flatmap per structure, so the type names the surface rather than the
  # atlas recording it. A new unfolded anatomy arrives as its own type.
  it("follows from the atlas type", {
    expect_identical(atlas_template(dk()), "fsaverage5")
    expect_identical(atlas_template(suit()), "suit")
  })

  it("is absent for atlases that carry their own geometry", {
    expect_null(atlas_template(aseg()))
    expect_null(atlas_template(tracula()))
  })

  it("names only surfaces this package draws on", {
    expect_true(all(
      c(atlas_template(dk()), atlas_template(suit())) %in% atlas_templates()
    ))
  })

  it("survives a rebuild, because it is derived rather than stored", {
    out <- suppressMessages(atlas_region_remove(
      suit(),
      atlas_labels(suit())[1]
    ))
    expect_identical(atlas_template(out), "suit")
  })
})


describe("atlas_surface() is the former name", {
  it("warns and returns what atlas_template() does", {
    expect_warning(
      result <- atlas_surface(dk()),
      class = "lifecycle_warning_deprecated"
    )
    expect_identical(result, atlas_template(dk()))
  })

  it("warns and returns what atlas_templates() does", {
    expect_warning(
      result <- atlas_surfaces(),
      class = "lifecycle_warning_deprecated"
    )
    expect_identical(result, atlas_templates())
  })

  it("names a template, not one of a template's surfaces", {
    # fsaverage5 is a subject; pial, white and inflated are its surfaces.
    # Passing a template where a surface belongs was the category error.
    expect_true(all(atlas_templates() %in% c("fsaverage5", "suit")))
    expect_false("pial" %in% atlas_templates())
  })
})
