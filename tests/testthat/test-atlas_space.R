describe("atlas_spaces()", {
  it("is a closed vocabulary", {
    expect_identical(atlas_spaces(), c("mni305", "mni152", "suit"))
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

  it("is NULL for an atlas serialised before the property existed", {
    # The bundled atlases predate it, and S7::prop() errors on a missing
    # property rather than returning NULL. Unknown must not become an error.
    expect_null(atlas_space(dk()))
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
    # S7 refuses a property the serialised object does not carry.
    expect_error(
      S7::set_props(aseg(), space = "mni305"),
      "Property not found"
    )
  })
})
