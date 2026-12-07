describe("resolve_join_keys()", {
  atlas <- data.frame(
    label = c("lh_a", "rh_a", "lh_b"),
    region = c("a", "a", "b"),
    hemi = c("left", "right", "left"),
    stringsAsFactors = FALSE
  )

  it("takes label alone when the data carries it", {
    # label is unique, so region and hemi can only remove matches.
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
    # The case key precedence exists for: the stale region is dropped, so
    # the row still lands and the atlas's own region survives it.
    expect_warning(
      joined <- join_atlas_data(
        data.frame(label = "lh_a", region = "STALE", p = 3),
        atlas
      ),
      class = "ggseg_shadowed_columns"
    )

    expect_identical(joined$p[joined$label == "lh_a"], 3)
    expect_false("STALE" %in% joined$region)
  })

  it("does not report rows as unmatched for an sf atlas", {
    # The atlas side is what `brain_join()` passes: `[` on sf keeps the
    # geometry column there too, and then nothing matches.
    skip_if_not_installed("sf")
    sf_atlas <- sf::st_sf(
      atlas[c("label", "region", "hemi", "lobe")],
      geometry = sf::st_sfc(lapply(
        seq_len(nrow(atlas)),
        function(i) sf::st_point(c(i, i))
      ))
    )

    expect_no_warning(
      warn_unmatched_atlas_data(
        data.frame(region = "a", p = 1),
        sf_atlas,
        keys = "region"
      ),
      class = "ggseg_unmatched_data"
    )
  })

  it("does not report an sf caller's rows as unmatched", {
    # `[` on sf keeps the geometry column, so a key built from it matches
    # nothing and every row looks unmatched.
    skip_if_not_installed("sf")
    values <- sf::st_sf(
      region = c("a", "b"),
      p = c(1, 2),
      geometry = sf::st_sfc(sf::st_point(c(0, 0)), sf::st_point(c(1, 1)))
    )

    expect_no_warning(
      warn_unmatched_atlas_data(values, atlas, keys = "region"),
      class = "ggseg_unmatched_data"
    )
  })

  it("reports a row that matches no atlas row", {
    expect_warning(
      join_atlas_data(data.frame(region = c("a", "nowhere"), p = 1:2), atlas),
      class = "ggseg_unmatched_data"
    )
  })

  it("reports a combination that exists only in pieces", {
    # region "b" and hemi "right" both exist, but not together.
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

  it("keeps the atlas's column and drops the caller's", {
    expect_warning(
      joined <- join_atlas_data(
        data.frame(region = "a", lobe = "mine", p = 1),
        atlas
      ),
      class = "ggseg_shadowed_columns"
    )

    # The atlas's value reaches every row, not just the one the caller
    # brought: a renderer reading `lobe` draws the whole brain.
    expect_identical(unique(joined$lobe[joined$region == "a"]), "frontal")
    expect_false(anyNA(joined$lobe))
    expect_false("atlas_lobe" %in% names(joined))
    expect_false(any(grepl("lobe.x", names(joined), fixed = TRUE)))
  })

  it("tells the caller how to plot their own column too", {
    expect_warning(
      join_atlas_data(data.frame(region = "a", lobe = "mine", p = 1), atlas),
      "Rename the column"
    )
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
    # ggseg assigns `group` per polygon feature.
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
