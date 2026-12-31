describe("atlas_region_semantics()", {
  it("reports a shared region name as shared", {
    expect_identical(atlas_region_semantics(dk()), "shared")
  })

  it("reports a per-hemisphere naming as such", {
    # The source named parcels per hemisphere, so no name is shared.
    atlas <- dk()
    atlas@core$region <- paste0(
      substr(atlas_core(atlas)$hemi, 1, 1),
      "_",
      atlas_core(atlas)$region
    )
    expect_identical(atlas_region_semantics(atlas), "per-hemisphere")
  })

  it("says the question does not arise for a one-sided atlas", {
    # With one side, no name is shared between hemispheres.
    atlas <- dk()
    atlas@core$hemi <- "left"
    expect_identical(atlas_region_semantics(atlas), "unilateral")
  })

  it("is computed from core, so it cannot disagree with it", {
    atlas <- dk()
    expect_identical(atlas_region_semantics(atlas), "shared")
    atlas@core$region <- atlas_core(atlas)$label
    expect_identical(atlas_region_semantics(atlas), "per-hemisphere")
  })
})


describe("atlas_undrawn()", {
  it("is empty when every region is drawn", {
    expect_length(atlas_undrawn(aseg()), 0L)
    expect_length(atlas_undrawn(dk()), 0L)
  })

  it("names the regions left behind when views are narrowed", {
    # The sparsest view, found rather than assumed.
    atlas <- aseg()
    drawn <- atlas_geom(atlas)
    per_view <- table(unlist(lapply(
      drawn$geometry,
      function(g) unique(g$view)
    )))
    sparsest <- names(per_view)[which.min(per_view)]
    one <- atlas_view_keep(atlas, sparsest)
    undrawn <- atlas_undrawn(one)
    expect_gt(length(undrawn), 0)
    expect_true(all(undrawn %in% atlas_core(atlas)$label))
    expect_false(any(undrawn %in% atlas_undrawn(atlas)))
  })

  it("errors on a non-atlas", {
    expect_error(atlas_undrawn(data.frame(x = 1)), "ggseg_atlas")
  })
})

describe("atlas_context()", {
  it("returns the labels drawn but not held as regions", {
    ctx <- atlas_context(aseg())
    expect_gt(length(ctx), 0)
    expect_false(any(ctx %in% atlas_core(aseg())$label))
  })

  it("finds a cortical atlas's medial wall", {
    # dk draws the unlabelled medial wall under another spelling.
    expect_identical(atlas_context(dk()), c("lh_unknown", "rh_unknown"))
  })

  it("is empty when every drawn label is a region", {
    atlas <- dk()
    atlas <- atlas_context_remove(atlas)
    expect_length(atlas_context(atlas), 0L)
  })
})


describe("strip_hemi_affix()", {
  it("takes off exactly one affix, keeping the source's own", {
    # Glasser publishes `L_V1_ROI`; the label gains a hemi prefix.
    expect_identical(strip_hemi_affix("lh_L_V1_ROI"), "L_V1_ROI")
    expect_identical(
      strip_hemi_affix("left_Cerebelum_Crus1_L"),
      "Cerebelum_Crus1"
    )
  })

  it("takes a trailing affix off too", {
    expect_identical(strip_hemi_affix("G_Frontal_Sup-1-L"), "G_Frontal_Sup-1")
    expect_identical(strip_hemi_affix("Precentral_L"), "Precentral")
  })

  it("never strips a name to nothing", {
    expect_identical(strip_hemi_affix("Left"), "Left")
  })
})


describe("migrate_atlas_display()", {
  it("fills an absent column with the source name from the label", {
    # Verified against every atlas already carrying the column.
    atlas <- dk()
    atlas@core$display <- NULL

    expect_identical(
      atlas_display(migrate_atlas_display(atlas)),
      strip_hemi_affix(as.character(atlas_core(atlas)$label))
    )
  })

  it("never overwrites a curated display name", {
    # dk publishes 'Banks of Superior Temporal Sulcus'.
    atlas <- dk()
    curated <- atlas_display(atlas)[1]
    expect_identical(curated, "Banks of Superior Temporal Sulcus")
    expect_identical(atlas_display(migrate_atlas_display(atlas))[1], curated)
  })

  it("leaves an atlas that already carries display alone", {
    atlas <- dk()
    atlas@core$display[1] <- "something the source said"
    expect_identical(
      atlas_display(migrate_atlas_display(atlas))[1],
      "something the source said"
    )
  })

  it("replaces it when asked", {
    atlas <- dk()
    atlas@core$display[1] <- "wrong"
    expect_false(
      atlas_display(migrate_atlas_display(atlas, overwrite = TRUE))[1] ==
        "wrong"
    )
  })
})


describe("migrate_atlas_hemi()", {
  # The hemi vocabulary is an invariant of the class.
  it("maps the legacy spellings onto the vocabulary", {
    atlas <- legacy_list_atlas(dk())
    atlas$core$hemi[1] <- "middle"
    atlas$core$hemi[2] <- "vermis"

    expect_setequal(
      unique(migrate_atlas_hemi(atlas)$core$hemi),
      c("left", "right", "midline")
    )
  })

  it("leaves a conforming atlas alone", {
    atlas <- dk()
    expect_identical(
      atlas_core(migrate_atlas_hemi(atlas))$hemi,
      atlas_core(atlas)$hemi
    )
  })

  it("repairs an atlas that can no longer be constructed", {
    # ggsegAal's .aal3_cerebellum carries 'middle'.
    atlas <- legacy_list_atlas(dk())
    atlas$core$hemi[1] <- "middle"
    expect_error(
      assert_ggseg_atlas(atlas),
      class = "ggseg.formats_invalid_atlas"
    )
    expect_no_error(assert_ggseg_atlas(migrate_atlas_hemi(atlas)))
  })

  it("names the column when core has no hemi at all", {
    atlas <- legacy_list_atlas(dk())
    atlas$core$hemi <- NULL

    expect_error(migrate_atlas_hemi(atlas), "hemi")
  })

  it("keeps NA, which means no side applies", {
    atlas <- dk()
    atlas@core$hemi[1] <- NA_character_
    expect_true(is.na(atlas_core(migrate_atlas_hemi(atlas))$hemi[1]))
  })
})


describe("context() and regions()", {
  it("select exactly the backdrop, and exactly the regions", {
    atlas <- aseg()
    ctx <- context()(atlas)
    reg <- regions()(atlas)

    expect_true(all(grepl(ctx, atlas_context(atlas))))
    expect_false(any(grepl(ctx, atlas_core(atlas)$label)))
    expect_true(all(grepl(reg, atlas_core(atlas)$label)))
    expect_false(any(grepl(reg, atlas_context(atlas))))
  })

  it("matches nothing when there is no backdrop", {
    # An empty alternation would match everything.
    atlas <- atlas_context_remove(dk())
    expect_false(any(grepl(context()(atlas), atlas_core(atlas)$label)))
  })

  it("escapes a label that holds regex metacharacters", {
    # FreeSurfer spells its medial wall with a `+`.
    pattern <- labels_to_pattern("Background+FreeSurfer_Defined_Medial_Wall")
    expect_true(grepl(pattern, "Background+FreeSurfer_Defined_Medial_Wall"))
    expect_false(grepl(pattern, "BackgrounddFreeSurfer_Defined_Medial_Wall"))
  })

  it("refuses a label set this engine will not compile", {
    # How many branches compile is a property of the build: 2547 on macOS,
    # over 5000 on R-devel Linux. Find this engine's limit rather than
    # assuming one, so the test pins the guard and not the platform.
    n <- 2000L
    repeat {
      alternation <- paste0(
        "^(",
        paste(paste0("label_", seq_len(n)), collapse = "|"),
        ")$"
      )
      refused <- tryCatch(
        {
          grepl(alternation, "")
          FALSE
        },
        error = function(e) TRUE,
        warning = function(w) TRUE
      )
      if (refused || n > 64000L) {
        break
      }
      n <- n * 2L
    }
    skip_if(n > 64000L, "this engine compiles every alternation we can build")

    expect_error(
      labels_to_pattern(paste0("label_", seq_len(n))),
      "more than one pattern can match"
    )
  })

  it("reports that refusal without reprinting the pattern", {
    # grepl() reports a bad pattern by printing all of it, which for a real
    # atlas runs past 30,000 characters at the caller.
    msg <- tryCatch(
      check_pattern_compiles("^(", 5000L),
      error = conditionMessage
    )
    joined <- paste(msg, collapse = " ")
    expect_lt(nchar(joined), 500L)
    expect_false(grepl("^(", joined, fixed = TRUE))
  })

  it("still builds a pattern for a label count that does compile", {
    pattern <- labels_to_pattern(paste0("label_", seq_len(1000)))
    expect_true(grepl(pattern, "label_1"))
    expect_false(grepl(pattern, "label_9999"))
  })

  it("is accepted by a geometry verb in place of a pattern", {
    atlas <- aseg()
    expect_no_error(
      atlas_prune_small(
        atlas,
        min_area = 1,
        scope = "piece",
        exclude = context()
      )
    )
  })
})

describe("the published dispatch surface", {
  it("is exactly the set of methods consumers may rely on", {
    # REVIEW.md treats a narrowed S3 method as a breaking change.
    surface <- vapply(
      c(
        "as_ggseg_atlas",
        "atlas_display",
        "atlas_hemi",
        "atlas_labels",
        "atlas_regions",
        "atlas_type"
      ),
      function(generic) {
        methods <- as.character(utils::methods(generic))
        toString(sort(substring(methods, nchar(generic) + 2L)))
      },
      character(1)
    )
    expect_snapshot(print(surface))
  })

  it("includes the base generics, which the generic-keyed view cannot see", {
    # Keying on generic names is blind to new ones.
    classes <- c(
      "ggseg_atlas",
      "brain_atlas",
      "brain_polygons",
      "ggseg_sf",
      "mesh_space",
      "ggseg_data_cortical",
      "ggseg_data_subcortical",
      "ggseg_data_cerebellar",
      "ggseg_data_tract",
      "ggseg_data_white_matter",
      "ggseg_data_hippocampal"
    )
    # Only generics a consumer can actually reach.
    published <- c(
      getNamespaceExports("ggseg.formats"),
      "print",
      "plot",
      "format",
      "names",
      "as.list",
      "as.data.frame"
    )
    surface <- vapply(
      classes,
      function(cls) {
        methods <- as.character(utils::methods(class = cls))
        generics <- sub(paste0("[.]", cls, "$"), "", methods)
        toString(sort(generics[generics %in% published]))
      },
      character(1)
    )
    expect_snapshot(print(surface))
  })
})

describe("atlas_views_empty", {
  # The user's own edits leave a view drawing nothing. Keeping a region that
  # every view draws would leave none empty and pass these tests vacuously,
  # so the region is chosen for being absent from at least one view.
  stripped <- function(atlas) {
    drawn <- polygons_unnest(atlas_polygons(atlas))
    core <- atlas_core(atlas)
    # `atlas_regions()` returns one entry per core row, so the names would
    # repeat per hemisphere without this.
    views_drawing <- vapply(
      unique(atlas_regions(atlas)),
      function(region) {
        labels <- core$label[core$region == region]
        length(unique(drawn$view[drawn$label %in% labels]))
      },
      integer(1)
    )
    partial <- names(views_drawing)[views_drawing < length(atlas_views(atlas))]
    expect_gt(length(partial), 0L)
    suppressMessages(
      atlas_region_keep(
        atlas,
        paste0("^", partial[1], "$"),
        match_on = "region"
      )
    )
  }

  it("reports nothing for the shipped atlases", {
    expect_identical(atlas_views_empty(aseg()), character(0))
    expect_identical(atlas_views_empty(dk()), character(0))
  })

  it("names a view left with context but no region", {
    before <- aseg()
    after <- stripped(before)

    empty <- atlas_views_empty(after)

    # The view is still there: it has to be reported, not removed.
    expect_gt(length(empty), 0L)
    expect_in(empty, atlas_views(after))
    still_drawn <- unique(polygons_unnest(atlas_polygons(after))$view)
    expect_in(empty, still_drawn)
  })

  it("agrees across the sf and polygon backends", {
    poly <- stripped(aseg())
    sf_backed <- stripped(suppressMessages(as_sf_atlas(aseg())))

    expect_identical(
      sort(atlas_views_empty(poly)),
      sort(atlas_views_empty(sf_backed))
    )
  })

  it("composes with atlas_view_remove, which is the documented use", {
    after <- stripped(aseg())
    empty <- atlas_views_empty(after)

    cleared <- suppressMessages(atlas_view_remove(after, empty))

    expect_identical(atlas_views_empty(cleared), character(0))
    expect_false(any(empty %in% atlas_views(cleared)))
  })

  it("returns nothing without 2D geometry, and rejects non-atlases", {
    bare <- aseg()
    bare@data$geom <- NULL
    bare@data$sf <- NULL

    expect_identical(atlas_views_empty(bare), character(0))
    expect_error(atlas_views_empty(mtcars), "ggseg_atlas")
  })
})

describe("brain_join_keys()", {
  it("names only columns the core actually carries", {
    # A vocabulary naming a column no atlas has is useless.
    expect_setequal(
      intersect(brain_join_keys(), names(atlas_core(dk()))),
      brain_join_keys()
    )
  })

  it("puts the canonical key first", {
    expect_identical(brain_join_keys()[[1]], "label")
  })
})

describe("the hemi vocabulary is written once", {
  it("is the set the three validators enforce", {
    # These were three separate writings of one list.
    expect_identical(atlas_hemis(), c("left", "right", "midline"))

    bad <- data.frame(region = "a", label = "x", hemi = "sideways")
    expect_error(
      validate_core_hemi(bad, "mine"),
      class = "ggseg.formats_invalid_hemi"
    )
    expect_error(check_mesh_hemi("sideways"), "must be one of")
    expect_match(
      core_hemi_defect(bad),
      toString(atlas_hemis()),
      fixed = TRUE
    )
  })

  it("accepts every allowed value, and NA, in all three", {
    for (h in c(atlas_hemis(), NA_character_)) {
      core <- data.frame(region = "a", label = "x", hemi = h)
      expect_silent(validate_core_hemi(core, "mine"))
      expect_null(core_hemi_defect(core))
    }
    for (h in atlas_hemis()) {
      expect_identical(check_mesh_hemi(h), h)
    }
  })

  it("repairs the legacy spellings and leaves the rest to the parser", {
    # migrate_atlas_hemi() repairs a stored spelling, not a declared one.
    expect_setequal(names(legacy_hemi_map()), c("middle", "vermis", "mid"))
    expect_true(all(legacy_hemi_map() %in% atlas_hemis()))
    expect_identical(
      unname(hemi_aliases()[names(legacy_hemi_map())]),
      unname(legacy_hemi_map())
    )
  })
})
