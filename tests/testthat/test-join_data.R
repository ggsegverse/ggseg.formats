describe("resolve_join_keys()", {
  atlas <- data.frame(
    label = c("lh_a", "rh_a", "lh_b"),
    region = c("a", "a", "b"),
    hemi = c("left", "right", "left"),
    stringsAsFactors = FALSE
  )

  it("takes label alone when the data carries it", {
    # label is unique within an atlas, so region and hemi can only remove
    # matches. Joining by label AND a stale region matches nothing, and
    # left_join() drops the row.
    keys <- resolve_join_keys(
      data.frame(label = "lh_a", region = "WRONG", hemi = "right", p = 1),
      atlas
    )
    expect_identical(keys, "label")
  })

  it("falls back to region and hemi together", {
    keys <- resolve_join_keys(
      data.frame(region = "a", hemi = "left", p = 1),
      atlas
    )
    expect_identical(keys, c("region", "hemi"))
  })

  it("takes region alone, which reaches both hemispheres", {
    expect_identical(
      resolve_join_keys(data.frame(region = "a", p = 1), atlas),
      "region"
    )
  })

  it("aborts when nothing is shared", {
    expect_error(
      resolve_join_keys(data.frame(roi = "a", p = 1), atlas),
      class = "ggseg_no_join_keys"
    )
  })
})


describe("join_atlas_data()", {
  atlas <- data.frame(
    label = c("lh_a", "rh_a", "lh_b"),
    region = c("a", "a", "b"),
    hemi = c("left", "right", "left"),
    lobe = c("frontal", "frontal", "parietal"),
    stringsAsFactors = FALSE
  )

  it("reaches both hemispheres from one region value", {
    joined <- join_atlas_data(data.frame(region = "a", p = 7), atlas)
    expect_identical(joined$p[joined$region == "a"], c(7, 7))
    expect_true(is.na(joined$p[joined$region == "b"]))
  })

  it("matches on label even when the data's region disagrees", {
    # The case key precedence exists for.
    joined <- join_atlas_data(
      data.frame(label = "lh_a", region = "STALE", p = 3),
      atlas
    )
    expect_identical(joined$p[joined$label == "lh_a"], 3)
  })

  it("reports a row that matches no atlas row", {
    expect_warning(
      join_atlas_data(data.frame(region = c("a", "nowhere"), p = 1:2), atlas),
      class = "ggseg_unmatched_data"
    )
  })

  it("reports a combination that exists only in pieces", {
    # region "b" exists and hemi "right" exists, but not together: the kind
    # of row a single-key check waves through.
    expect_warning(
      join_atlas_data(
        data.frame(region = "b", hemi = "right", p = 1),
        atlas
      ),
      class = "ggseg_unmatched_data"
    )
  })

  it("says nothing when every row matches", {
    expect_no_warning(
      join_atlas_data(data.frame(region = c("a", "b"), p = 1:2), atlas)
    )
  })

  it("gives the caller's column the plain name and keeps the atlas's", {
    expect_warning(
      joined <- join_atlas_data(
        data.frame(region = "a", lobe = "mine", p = 1),
        atlas
      ),
      class = "ggseg_shadowed_columns"
    )

    expect_identical(unique(joined$lobe[joined$region == "a"]), "mine")
    expect_identical(unique(joined$atlas_lobe[joined$region == "a"]), "frontal")
    expect_false(any(grepl("lobe.x", names(joined), fixed = TRUE)))
  })

  it("tells the caller how to keep the atlas's name", {
    expect_warning(
      join_atlas_data(data.frame(region = "a", lobe = "mine", p = 1), atlas),
      "Rename the column"
    )
  })

  it("survives a caller who also brought atlas_lobe", {
    expect_warning(
      joined <- join_atlas_data(
        data.frame(region = "a", lobe = "mine", atlas_lobe = "also mine"),
        atlas
      ),
      class = "ggseg_shadowed_columns"
    )
    expect_false(anyDuplicated(names(joined)) > 0)
  })

  it("takes keys the caller already resolved", {
    joined <- join_atlas_data(
      data.frame(label = "lh_a", p = 1),
      atlas,
      keys = "label"
    )
    expect_identical(joined$p[joined$label == "lh_a"], 1)
  })
})


describe("check_core_column_names()", {
  it("refuses a name the plotting packages own", {
    # ggseg assigns `group` per polygon feature, so an atlas column of that
    # name is overwritten at draw time rather than drawn.
    expect_error(
      atlas_core_add(
        dk(),
        data.frame(region = atlas_regions(dk())[1], group = "x"),
        by = "region"
      ),
      class = "ggseg_reserved_core_column"
    )
  })

  it("names a replacement in the message", {
    expect_error(
      atlas_core_add(
        dk(),
        data.frame(region = atlas_regions(dk())[1], group = "x"),
        by = "region"
      ),
      "atlas_group"
    )
  })

  it("allows a classification of its own name", {
    added <- atlas_core_add(
      dk(),
      data.frame(region = unique(atlas_regions(dk())), network = "default"),
      by = "region"
    )
    expect_true("network" %in% names(atlas_core(added)))
  })
})
