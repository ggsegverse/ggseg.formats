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

  it("names hippunfold for a hippocampal atlas", {
    expect_identical(atlas_template(hippocampal_atlas_fixture()), "hippunfold")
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
    expect_true(all(
      atlas_templates() %in% c("fsaverage5", "suit", "hippunfold")
    ))
    expect_false("pial" %in% atlas_templates())
  })
})
