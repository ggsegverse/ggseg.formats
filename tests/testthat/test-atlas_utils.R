make_test_atlas <- function(polygons = FALSE) {
  # nolint start: object_usage_linter. ring*/rings_as_geom are defined in
  # helper-polygons.R, which lintr does not see from this file.
  spec <- list(
    ring("lh_frontal", "lateral", c(0, 0, 1, 0, 1, 1, 0, 0)),
    ring("lh_parietal", "lateral", c(2, 2, 4, 2, 4, 4, 2, 2)),
    ring("rh_frontal", "medial", c(5, 5, 8, 5, 8, 8, 5, 5)),
    ring("lh_unknown", "lateral", c(0, 0, 10, 0, 10, 10, 0, 0))
  )
  core <- data.frame(
    hemi = c("left", "left", "right"),
    region = c("frontal", "parietal", "frontal"),
    label = c("lh_frontal", "lh_parietal", "rh_frontal"),
    display = c("frontal", "parietal", "frontal")
  )
  palette <- c(
    lh_frontal = "#FF0000",
    lh_parietal = "#00FF00",
    rh_frontal = "#0000FF"
  )
  vertices <- data.frame(
    label = c("lh_frontal", "lh_parietal", "rh_frontal")
  )
  vertices$vertices <- list(1L:3L, 4L:6L, 7L:9L)

  ggseg_atlas(
    atlas = "test",
    type = "cortical",
    core = core,
    palette = palette,
    data = ggseg_data_cortical(
      geom = rings_as_geom(spec, polygons),
      vertices = vertices
    )
  )
  # nolint end
}

make_multiview_atlas <- function(
  polygons = FALSE,
  views = c("axial_1", "axial_2", "sagittal")
) {
  # nolint start: object_usage_linter. Helpers live in helper-polygons.R.
  core_labels <- c(
    "lh_frontal",
    "lh_parietal",
    "lh_temporal",
    "lh_occipital",
    "lh_insula",
    "rh_frontal",
    "rh_parietal",
    "rh_temporal",
    "rh_occipital",
    "rh_insula"
  )
  small_labels <- c("lh_insula", "rh_insula")
  ctx <- rep(c("ctx_left", "ctx_left", "ctx_right"), length.out = length(views))

  spec <- list()
  for (v_idx in seq_along(views)) {
    x_base <- (v_idx - 1) * 40
    for (i in seq_along(core_labels)) {
      sz <- if (core_labels[i] %in% small_labels) 0.5 else 2
      spec <- c(
        spec,
        list(ring_square(
          core_labels[i],
          views[v_idx],
          x_base + (i - 1) * 3,
          0,
          sz
        ))
      )
    }
    spec <- c(spec, list(ring_square(ctx[v_idx], views[v_idx], x_base, 5, 4)))
  }

  core <- data.frame(
    hemi = c(rep("left", 5), rep("right", 5)),
    region = rep(
      c("frontal", "parietal", "temporal", "occipital", "insula"),
      2
    ),
    label = core_labels,
    display = rep(
      c("frontal", "parietal", "temporal", "occipital", "insula"),
      2
    )
  )

  palette <- setNames(
    c(
      "#FF0000",
      "#00FF00",
      "#0000FF",
      "#FFFF00",
      "#FF00FF",
      "#00FFFF",
      "#800000",
      "#008000",
      "#000080",
      "#808000"
    ),
    core_labels
  )

  ggseg_atlas(
    atlas = "test",
    type = "cortical",
    core = core,
    palette = palette,
    data = ggseg_data_cortical(geom = rings_as_geom(spec, polygons))
  )
  # nolint end
}

make_cortical_hemi_atlas <- function(polygons = FALSE) {
  # nolint start: object_usage_linter. Helpers live in helper-polygons.R.
  lh_labels <- c("lh_frontal", "lh_parietal")
  rh_labels <- c("rh_frontal", "rh_parietal")
  views <- c("lateral", "medial")

  spec <- list()
  for (v in views) {
    for (i in seq_along(lh_labels)) {
      x <- (match(v, views) - 1) * 20 + (i - 1) * 3
      spec <- c(spec, list(ring_square(lh_labels[i], v, x, 0, 2)))
    }
    for (i in seq_along(rh_labels)) {
      x <- (match(v, views) - 1) * 20 + 10 + (i - 1) * 3
      spec <- c(spec, list(ring_square(rh_labels[i], v, x, 0, 2)))
    }
  }

  core <- data.frame(
    hemi = c("left", "left", "right", "right"),
    region = c("frontal", "parietal", "frontal", "parietal"),
    label = c(lh_labels, rh_labels),
    display = c("frontal", "parietal", "frontal", "parietal")
  )

  palette <- c(
    lh_frontal = "#FF0000",
    lh_parietal = "#00FF00",
    rh_frontal = "#0000FF",
    rh_parietal = "#FFFF00"
  )

  ggseg_atlas(
    atlas = "test_cortical",
    type = "cortical",
    core = core,
    palette = palette,
    data = ggseg_data_cortical(geom = rings_as_geom(spec, polygons))
  )
  # nolint end
}


rep_name <- function(polygons) if (polygons) "polygons" else "sf"


# atlas_regions ----

describe("atlas_regions", {
  it("returns the region column in core row order, repeats retained", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_regions(atlas)
    expect_identical(result, c("frontal", "parietal", "frontal"))
  })

  it("excludes context-only geometry (labels in geometry but not in core)", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_regions(atlas)
    expect_false("unknown" %in% result)
  })

  it("works with data.frame", {
    df <- data.frame(region = c("frontal", "parietal", "frontal"))
    result <- atlas_regions(df)
    expect_identical(result, c("frontal", "parietal", "frontal"))
  })

  it("works with ggseg_atlas", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_regions(atlas)
    expect_true("frontal" %in% result)
    expect_true("parietal" %in% result)
  })
})


# atlas_labels ----

describe("atlas_labels", {
  it("returns the label column in core row order", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_labels(atlas)
    expect_identical(result, c("lh_frontal", "lh_parietal", "rh_frontal"))
  })

  it("works with data.frame", {
    df <- data.frame(label = c("lh_frontal", "rh_frontal"))
    expect_identical(atlas_labels(df), c("lh_frontal", "rh_frontal"))
  })

  it("dispatches on data.frame like the rest of the trio", {
    df <- data.frame(label = "a", region = "b", display = "c")
    expect_identical(atlas_labels(df), "a")
    expect_identical(atlas_regions(df), "b")
    expect_identical(atlas_display(df), "c")
  })

  it("is row-aligned with atlas_regions() and atlas_display()", {
    atlas <- make_test_atlas(polygons = TRUE)
    expect_length(atlas_labels(atlas), nrow(atlas_core(atlas)))
    expect_length(atlas_regions(atlas), nrow(atlas_core(atlas)))
    expect_length(atlas_display(atlas), nrow(atlas_core(atlas)))
    i <- 3L
    expect_identical(atlas_labels(atlas)[i], "rh_frontal")
    expect_identical(atlas_regions(atlas)[i], "frontal")
    expect_identical(atlas_display(atlas)[i], "frontal")
  })

  it("retains NA labels", {
    core <- data.frame(
      hemi = c("left", "left"),
      region = c("frontal", "unknown"),
      label = c("lh_frontal", NA),
      display = c("frontal", "unknown")
    )
    vertices <- data.frame(label = c("lh_frontal", NA))
    vertices$vertices <- list(1L:3L, 4L:6L)
    atlas <- ggseg_atlas(
      atlas = "test",
      type = "cortical",
      core = core,
      data = ggseg_data_cortical(vertices = vertices)
    )
    expect_identical(atlas_labels(atlas), c("lh_frontal", NA))
  })
})


# atlas_views ----

describe("atlas_views", {
  for (polygons in c(FALSE, TRUE)) {
    it(paste0("returns unique view names [", rep_name(polygons), "]"), {
      atlas <- make_multiview_atlas(polygons = polygons)
      result <- atlas_views(atlas)
      expect_identical(result, c("axial_1", "axial_2", "sagittal"))
    })
  }

  it("reads views from polygons when sf is absent", {
    atlas <- make_test_atlas(polygons = TRUE)
    expect_identical(atlas_views(atlas), c("lateral", "medial"))
  })

  it("returns NULL when no 2D data", {
    atlas <- make_test_atlas(polygons = TRUE)
    atlas@data$geom <- NULL
    expect_null(atlas_views(atlas))
  })

  it("rejects a non-atlas instead of failing on the $ operator", {
    expect_error(atlas_views(42), "must be a")
    expect_error(atlas_views("dk"), "must be a")
  })
})


# atlas_type ----

describe("atlas_type", {
  it("returns type from brain_atlas", {
    atlas <- make_test_atlas(polygons = TRUE)
    expect_identical(atlas_type(atlas), "cortical")
  })
})


# get_col ----

describe("get_col", {
  it("returns the column unchanged, repeats and NA retained", {
    df <- data.frame(region = c("c", "a", "b", NA, "a"), label = 1:5)
    expect_identical(get_col(df, "region"), c("c", "a", "b", NA, "a"))
  })

  it("returns a zero-length character vector for an absent column", {
    expect_identical(get_col(data.frame(), "region"), character(0))
  })

  it("errors with invalid type", {
    expect_error(get_col(data.frame(), "invalid"))
  })
})


# guess_type ----

describe("guess_type", {
  it("guesses cortical from medial/lateral views", {
    df <- data.frame(type = NA, view = c("medial", "lateral"))
    expect_warning(
      result <- guess_type(df),
      "attempting to guess"
    )
    expect_identical(result, "cortical")
  })

  it("guesses subcortical when no medial/lateral views", {
    df <- data.frame(type = NA, view = c("axial", "sagittal"))
    expect_warning(
      result <- guess_type(df),
      "attempting to guess"
    )
    expect_identical(result, "subcortical")
  })
})


# atlas_region_remove ----

describe("the region verbs on a pattern that matches nothing", {
  # A mistyped pattern used to do its nothing silently.
  it("says so rather than removing nothing quietly", {
    atlas <- make_test_atlas(polygons = TRUE)

    expect_warning(
      result <- atlas_region_remove(atlas, "no_such_region"),
      "No regions matched"
    )
    expect_identical(atlas_core(result), atlas_core(atlas))
  })

  it("says so rather than making nothing contextual", {
    atlas <- make_test_atlas(polygons = TRUE)

    expect_warning(
      result <- atlas_region_contextual(atlas, "no_such_region"),
      "No regions matched"
    )
    expect_identical(atlas_core(result), atlas_core(atlas))
  })

  it("warns that keeping nothing leaves the atlas empty", {
    atlas <- make_test_atlas(polygons = TRUE)

    expect_warning(
      result <- atlas_region_keep(atlas, "no_such_region"),
      "no regions"
    )
    expect_identical(nrow(atlas_core(result)), 0L)
  })

  it("stays silent when the pattern matches", {
    atlas <- make_test_atlas(polygons = TRUE)

    expect_no_warning(atlas_region_remove(atlas, "parietal"))
    expect_no_warning(atlas_region_contextual(atlas, "parietal"))
    expect_no_warning(atlas_region_keep(atlas, "parietal"))
  })
})


describe("atlas_region_remove", {
  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "removes matching regions from core, palette, geometry, and vertices [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_test_atlas(polygons = polygons)
        result <- atlas_region_remove(atlas, "parietal")

        expect_false("lh_parietal" %in% atlas_core(result)$label)
        expect_false("lh_parietal" %in% names(atlas_palette(result)))
        expect_false("lh_parietal" %in% atlas_data(result)$geom$label)
        expect_false("lh_parietal" %in% atlas_data(result)$vertices$label)
      }
    )
  }

  it("matches on label when specified", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_region_remove(atlas, "^lh_f", match_on = "label")

    expect_false("lh_frontal" %in% atlas_core(result)$label)
    expect_identical(nrow(atlas_core(result)), 2L)
  })

  it("preserves NA regions in core", {
    atlas <- make_test_atlas(polygons = TRUE)
    atlas@core$region[1] <- NA
    expect_warning(
      result <- atlas_region_remove(atlas, "nonexistent"),
      "No regions matched"
    )
    expect_identical(nrow(atlas_core(result)), 3L)
  })
})


# cerebellar region ops (vertices + meshes) ----

make_cerebellar_atlas <- function(polygons = FALSE) {
  # nolint start: object_usage_linter. Helpers live in helper-polygons.R.
  spec <- list(
    ring("lobule_I", "flatmap", c(0, 0, 1, 0, 1, 1, 0, 0)),
    ring("dentate", "nuclei", c(2, 2, 4, 2, 4, 4, 2, 2))
  )
  core <- data.frame(
    hemi = c(NA, NA),
    region = c("lobule I", "dentate"),
    label = c("lobule_I", "dentate"),
    display = c("lobule I", "dentate nucleus")
  )
  vertices <- data.frame(label = "lobule_I")
  vertices$vertices <- list(1L:3L)
  meshes <- data.frame(label = "dentate")
  meshes$mesh <- list(list(
    vertices = data.frame(x = 1:4, y = 1:4, z = 1:4),
    faces = data.frame(i = 1L, j = 2L, k = 3L)
  ))

  ggseg_atlas(
    atlas = "cb",
    type = "cerebellar",
    core = core,
    data = ggseg_data_cerebellar(
      geom = rings_as_geom(spec, polygons),
      vertices = vertices,
      meshes = meshes
    )
  )
  # nolint end
}

describe("cerebellar region ops preserve vertices + meshes", {
  it("atlas_region_remove keeps deep-nuclei meshes and cerebellar type", {
    cb <- make_cerebellar_atlas(polygons = TRUE)
    expect_warning(
      result <- atlas_region_remove(cb, "nonexistent"),
      "No regions matched"
    )

    expect_identical(atlas_type(result), "cerebellar")
    expect_s3_class(atlas_data(result), "ggseg_data_cerebellar")
    expect_true("dentate" %in% atlas_data(result)$meshes$label)
    expect_true("lobule_I" %in% atlas_data(result)$vertices$label)
  })

  it("atlas_region_remove drops a removed structure from both 3D payloads", {
    cb <- make_cerebellar_atlas(polygons = TRUE)
    result <- atlas_region_remove(cb, "dentate", match_on = "label")

    expect_identical(atlas_type(result), "cerebellar")
    expect_false("dentate" %in% atlas_data(result)$meshes$label)
    expect_true("lobule_I" %in% atlas_data(result)$vertices$label)
  })

  it("atlas_region_keep keeps cerebellar type and the kept structure", {
    cb <- make_cerebellar_atlas(polygons = TRUE)
    result <- atlas_region_keep(cb, "dentate", match_on = "label")

    expect_identical(atlas_type(result), "cerebellar")
    expect_true("dentate" %in% atlas_data(result)$meshes$label)
    expect_false("lobule_I" %in% atlas_data(result)$vertices$label)
  })
})


# atlas_region_contextual ----

describe("atlas_region_contextual", {
  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "removes from core and palette but keeps geometry [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_test_atlas(polygons = polygons)
        result <- atlas_region_contextual(atlas, "parietal")

        expect_false("lh_parietal" %in% atlas_core(result)$label)
        expect_false("lh_parietal" %in% names(atlas_palette(result)))
        expect_true("lh_parietal" %in% atlas_data(result)$geom$label)
      }
    )
  }

  it("removes from 3D data", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_region_contextual(atlas, "parietal")
    expect_false("lh_parietal" %in% atlas_data(result)$vertices$label)
  })

  it("matches on label when specified", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_region_contextual(atlas, "^lh_f", match_on = "label")
    expect_identical(nrow(atlas_core(result)), 2L)
    expect_identical(atlas_core(result)$label, c("lh_parietal", "rh_frontal"))
  })

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "draws contextual geometry rows before remaining core rows [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_test_atlas(polygons = polygons)
        result <- atlas_region_contextual(atlas, "parietal")
        geom <- atlas_data(result)$geom
        is_core <- geom$label %in% atlas_core(result)$label
        # the demoted region (lh_parietal) was in the middle; it must now lead
        expect_identical(geom$label[1], "lh_parietal")
        expect_lt(max(which(!is_core)), min(which(is_core)))
      }
    )
  }

  it("matches case-insensitively by default", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_region_contextual(atlas, "FRONTAL")
    expect_false(any(grepl("frontal", atlas_core(result)$region, fixed = TRUE)))
  })

  it("respects ignore.case = FALSE", {
    atlas <- make_test_atlas(polygons = TRUE)
    # no region matches the upper-case pattern, so nothing is demoted
    expect_warning(
      result <- atlas_region_contextual(atlas, "FRONTAL", ignore.case = FALSE),
      "No regions matched"
    )
    expect_identical(nrow(atlas_core(result)), nrow(atlas_core(atlas)))
  })

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "retains every geometry row after demoting a region [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_test_atlas(polygons = polygons)
        result <- atlas_region_contextual(atlas, "parietal")
        # demoting only moves rows behind core; no geometry is dropped or added
        expect_setequal(
          atlas_data(result)$geom$label,
          atlas_data(atlas)$geom$label
        )
        expect_identical(
          nrow(atlas_data(result)$geom),
          nrow(atlas_data(atlas)$geom)
        )
        # the demoted region keeps its geometry
        expect_true("lh_parietal" %in% atlas_data(result)$geom$label)
      }
    )
  }

  it("operates on a polygon-only atlas without sf", {
    poly <- make_test_atlas(polygons = TRUE)
    expect_null(atlas_data(poly)$sf)

    result <- atlas_region_contextual(poly, "parietal")
    expect_null(atlas_data(result)$sf)
    expect_s3_class(atlas_data(result)$geom, "brain_polygons")
    # demoted geometry retained, dropped from core, drawn first (behind core)
    expect_true("lh_parietal" %in% atlas_data(result)$geom$label)
    expect_false("lh_parietal" %in% atlas_core(result)$label)
    is_core <- atlas_data(result)$geom$label %in% atlas_core(result)$label
    expect_lt(max(which(!is_core)), min(which(is_core)))
  })
})


describe("atlas_view_keep", {
  it("re-packs the layout, as atlas_view_remove does", {
    atlas <- aseg()
    views <- atlas_views(atlas)
    span <- function(x) {
      xs <- unlist(lapply(atlas_geom(x)$geometry, `[[`, "x"))
      max(xs) - min(xs)
    }
    kept <- atlas_view_keep(atlas, views[c(1, 3)])
    expect_identical(span(kept), span(atlas_view_gather(kept)))
    expect_lt(span(kept), span(atlas))
  })
})


# atlas_region_op ----

describe("atlas_region_op", {
  make_op_atlas <- function() {
    outer <- sf::st_polygon(list(matrix(
      c(0, 0, 10, 0, 10, 10, 0, 10, 0, 0),
      ncol = 2,
      byrow = TRUE
    )))
    inner <- sf::st_polygon(list(matrix(
      c(3, 3, 7, 3, 7, 7, 3, 7, 3, 3),
      ncol = 2,
      byrow = TRUE
    )))
    sf_geom <- sf::st_sf(
      label = c("cortex", "wm"),
      view = c("v1", "v1"),
      geometry = sf::st_sfc(outer, inner)
    )
    core <- data.frame(
      hemi = c(NA, NA),
      region = c("cortex", "wm"),
      label = c("cortex", "wm"),
      display = c("cortex", "white matter")
    )
    ggseg_atlas(
      atlas = "op",
      type = "subcortical",
      palette = c(cortex = "#aaaaaa", wm = "#bbbbbb"),
      core = core,
      data = ggseg_data_subcortical(geom = sf_geom, meshes = NULL)
    )
  }

  area_of <- function(atlas, lbl) {
    g <- atlas_data(atlas)$geom$geometry[atlas_data(atlas)$geom$label == lbl]
    as.numeric(sum(sf::st_area(g)))
  }
  holes_of <- function(atlas, lbl) {
    g <- atlas_data(atlas)$geom$geometry[[which(
      atlas_data(atlas)$geom$label == lbl
    )[1]]]
    if (inherits(g, "MULTIPOLYGON")) {
      sum(vapply(g, length, integer(1))) - length(g)
    } else if (inherits(g, "POLYGON")) {
      length(g) - 1
    } else {
      NA_integer_
    }
  }

  it("difference punches y out of x as a hole", {
    r <- atlas_region_op(
      make_op_atlas(),
      "cortex",
      "wm",
      action = "difference",
      into = "ribbon"
    )
    expect_identical(holes_of(r, "ribbon"), 1)
    expect_identical(area_of(r, "ribbon"), 100 - 16)
  })

  it("x and y accept selectors", {
    # The backdrop is context; wm stays core.
    base <- make_op_atlas()
    # The validator spans properties, so core and palette move together.
    base_core <- atlas_core(base)
    base_palette <- atlas_palette(base)
    S7::props(base) <- list(
      core = base_core[base_core$label != "cortex", , drop = FALSE],
      palette = base_palette[names(base_palette) != "cortex"]
    )

    r <- atlas_region_op(
      base,
      x = context(),
      y = regions(),
      action = "difference",
      into = "ribbon"
    )
    expect_identical(holes_of(r, "ribbon"), 1)
    expect_identical(area_of(r, "ribbon"), 100 - 16)
  })

  it("intersection keeps only the overlap", {
    r <- atlas_region_op(
      make_op_atlas(),
      "cortex",
      "wm",
      action = "intersection",
      into = "ov"
    )
    expect_identical(area_of(r, "ov"), 16)
  })

  it("union merges both operands", {
    r <- atlas_region_op(
      make_op_atlas(),
      "cortex",
      "wm",
      action = "union",
      into = "both"
    )
    expect_identical(area_of(r, "both"), 100)
  })

  it("leaves the input regions in place", {
    r <- atlas_region_op(
      make_op_atlas(),
      "cortex",
      "wm",
      action = "difference",
      into = "ribbon"
    )
    expect_true(all(c("cortex", "wm") %in% atlas_data(r)$geom$label))
  })

  it("result is contextual without a colour", {
    r <- atlas_region_op(
      make_op_atlas(),
      "cortex",
      "wm",
      action = "difference",
      into = "ribbon"
    )
    expect_false("ribbon" %in% atlas_core(r)$label)
    expect_false("ribbon" %in% names(atlas_palette(r)))
    expect_true("ribbon" %in% atlas_data(r)$geom$label)
  })

  it("colour registers the result in core and palette", {
    r <- atlas_region_op(
      make_op_atlas(),
      "cortex",
      "wm",
      action = "difference",
      into = "ribbon",
      colour = "#123456"
    )
    expect_true("ribbon" %in% atlas_core(r)$label)
    expect_identical(atlas_palette(r)[["ribbon"]], "#123456")
  })

  it("draws a contextual result behind core regions", {
    r <- atlas_region_op(
      make_op_atlas(),
      "cortex",
      "wm",
      action = "difference",
      into = "ribbon"
    )
    sf <- atlas_data(r)$geom
    is_core <- sf$label %in% atlas_core(r)$label
    expect_lt(max(which(!is_core)), min(which(is_core)))
  })

  it("writes the result into the polygons slot too", {
    r <- atlas_region_op(
      make_op_atlas(),
      "cortex",
      "wm",
      action = "difference",
      into = "ribbon"
    )
    # the result region is added alongside the untouched operands
    expect_setequal(atlas_data(r)$geom$label, c("cortex", "wm", "ribbon"))
  })

  it("operates on a polygon-only atlas and stays polygon-only", {
    poly <- as_polygon_atlas(make_op_atlas())
    expect_null(atlas_data(poly)$sf)

    r <- atlas_region_op(
      poly,
      "cortex",
      "wm",
      action = "difference",
      into = "ribbon"
    )
    expect_null(atlas_data(r)$sf)
    expect_true("ribbon" %in% atlas_data(r)$geom$label)

    rehydrated <- as_sf_atlas(r)
    g <- atlas_data(rehydrated)$geom$geometry[
      atlas_data(rehydrated)$geom$label == "ribbon"
    ]
    expect_identical(as.numeric(sum(sf::st_area(g))), 100 - 16)
  })

  it("matches sf-backed and polygon-only results", {
    sf_res <- atlas_region_op(
      make_op_atlas(),
      "cortex",
      "wm",
      action = "intersection",
      into = "ov"
    )
    poly_res <- atlas_region_op(
      as_polygon_atlas(make_op_atlas()),
      "cortex",
      "wm",
      action = "intersection",
      into = "ov"
    )
    poly_sf <- atlas_data(as_sf_atlas(poly_res))$geom
    sf_area <- as.numeric(sum(sf::st_area(
      atlas_data(sf_res)$geom$geometry[atlas_data(sf_res)$geom$label == "ov"]
    )))
    poly_area <- as.numeric(sum(sf::st_area(
      poly_sf$geometry[poly_sf$label == "ov"]
    )))
    expect_identical(sf_area, poly_area)
  })
})


# atlas_region_rename ----

describe("atlas_region_rename", {
  it("renames matching regions with string replacement", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_region_rename(
      atlas,
      "frontal",
      "prefrontal",
      match_on = "region"
    )
    non_parietal <- atlas_core(result)$region != "parietal"
    expect_true(all(atlas_core(result)$region[non_parietal] == "prefrontal"))
  })

  it("renames matching regions with function", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_region_rename(atlas, ".*", toupper, match_on = "region")
    expect_true(all(atlas_core(result)$region %in% c("FRONTAL", "PARIETAL")))
  })

  it("does not modify labels", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_region_rename(atlas, "frontal", "prefrontal")
    expect_identical(atlas_core(result)$label, atlas_core(atlas)$label)
  })

  it("preserves NA regions", {
    atlas <- make_test_atlas(polygons = TRUE)
    atlas@core$region[1] <- NA
    result <- atlas_region_rename(
      atlas,
      "parietal",
      "PARIETAL",
      match_on = "region"
    )
    expect_true(is.na(atlas_core(result)$region[1]))
  })

  it("picks rows by label and edits the region they already have", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_region_rename(atlas, "^lh_", toupper)
    lh <- grepl("^lh_", atlas_core(atlas)$label)

    expect_identical(
      atlas_core(result)$region[lh],
      toupper(atlas_core(atlas)$region[lh])
    )
    expect_identical(
      atlas_core(result)$region[!lh],
      atlas_core(atlas)$region[!lh]
    )
    expect_identical(atlas_core(result)$label, atlas_core(atlas)$label)
  })

  it("substitutes a string in the region, not in the label it matched", {
    atlas <- make_test_atlas(polygons = TRUE)
    atlas@core$region <- atlas_core(atlas)$label

    stripped <- atlas_region_rename(atlas, "^[lr]h_", "")
    again <- atlas_region_rename(stripped, "al$", "AL")

    expect_identical(
      atlas_core(stripped)$region,
      sub("^[lr]h_", "", atlas_core(atlas)$label)
    )
    expect_identical(
      atlas_core(again)$region,
      sub("al$", "AL", atlas_core(stripped)$region)
    )
  })

  it("sets a region outright through a function", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_region_rename(atlas, "^lh_frontal$", \(region) "anterior")

    expect_identical(
      atlas_core(result)$region[atlas_core(result)$label == "lh_frontal"],
      "anterior"
    )
  })

  it("warns when a string matches labels but changes no region", {
    atlas <- make_test_atlas(polygons = TRUE)

    expect_snapshot(result <- atlas_region_rename(atlas, "^lh_", "left "))
    expect_identical(atlas_core(result)$region, atlas_core(atlas)$region)
  })

  it("warns when the pattern matches no row, function replacement too", {
    atlas <- make_test_atlas(polygons = TRUE)

    expect_warning(
      result <- atlas_region_rename(atlas, "nosuchpattern", toupper),
      "No regions matched"
    )
    expect_identical(atlas_core(result)$region, atlas_core(atlas)$region)
  })

  it("rejects an unknown match_on", {
    atlas <- make_test_atlas(polygons = TRUE)
    expect_error(atlas_region_rename(atlas, "frontal", "f", match_on = "nope"))
  })
})


# atlas_region_keep ----

describe("atlas_region_keep", {
  it("keeps only matching regions in core and palette", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_region_keep(atlas, "frontal")

    expect_identical(nrow(atlas_core(result)), 2L)
    expect_true(all(atlas_core(result)$region == "frontal"))
    expect_length(atlas_palette(result), 2)
  })

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "preserves geometry for surface continuity [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_test_atlas(polygons = polygons)
        result <- atlas_region_keep(atlas, "frontal")
        expect_identical(
          nrow(atlas_data(result)$geom),
          nrow(atlas_data(atlas)$geom)
        )
      }
    )
  }

  it("filters 3D data", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_region_keep(atlas, "frontal")
    expect_identical(nrow(atlas_data(result)$vertices), 2L)
  })

  it("matches on label", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_region_keep(atlas, "^lh_", match_on = "label")
    expect_identical(nrow(atlas_core(result)), 2L)
  })
})


# atlas_core_add ----

describe("atlas_core_add", {
  it("joins metadata columns to core", {
    atlas <- make_test_atlas(polygons = TRUE)
    meta <- data.frame(
      region = c("frontal", "parietal"),
      lobe = c("frontal", "parietal")
    )
    result <- atlas_core_add(atlas, meta)
    expect_true("lobe" %in% names(atlas_core(result)))
    expect_identical(
      atlas_core(result)$lobe,
      c("frontal", "parietal", "frontal")
    )
  })

  it("joins by custom column", {
    atlas <- make_test_atlas(polygons = TRUE)
    meta <- data.frame(
      label = "lh_frontal",
      network = "DMN"
    )
    result <- atlas_core_add(atlas, meta, by = "label")
    expect_true("network" %in% names(atlas_core(result)))
    expect_identical(atlas_core(result)$network[1], "DMN")
    expect_true(is.na(atlas_core(result)$network[2]))
  })

  it("never adds rows to core", {
    atlas <- make_test_atlas(polygons = TRUE)
    meta <- data.frame(
      region = c("frontal", "parietal"),
      lobe = c("frontal", "parietal")
    )
    result <- atlas_core_add(atlas, meta)
    expect_identical(nrow(atlas_core(result)), nrow(atlas_core(atlas)))
  })

  it("errors when data has duplicate join keys", {
    atlas <- make_test_atlas(polygons = TRUE)
    meta <- data.frame(
      region = c("frontal", "frontal"),
      lobe = c("a", "b")
    )
    expect_error(atlas_core_add(atlas, meta), "unique")
  })
})


# atlas_view_remove ----

describe("atlas_view_remove", {
  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0("removes matching views from geometry [", rep_name(polygons), "]"),
      {
        atlas <- make_multiview_atlas(polygons = polygons)
        result <- atlas_view_remove(atlas, "axial_1")
        expect_false("axial_1" %in% atlas_views(result))
        expect_true("axial_2" %in% atlas_views(result))
      }
    )
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0("removes multiple views with vector [", rep_name(polygons), "]"),
      {
        atlas <- make_multiview_atlas(polygons = polygons)
        result <- atlas_view_remove(atlas, c("axial_1", "axial_2"))
        expect_identical(atlas_views(result), "sagittal")
      }
    )
  }

  it("warns when no 2D data", {
    atlas <- make_test_atlas(polygons = TRUE)
    atlas@data$geom <- NULL
    expect_warning(atlas_view_remove(atlas, "lateral"), "no 2D geometry")
  })

  it("removes views from a polygon-only atlas without sf", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_view_remove(atlas, "medial")
    expect_null(atlas_data(result)$sf)
    expect_false("medial" %in% atlas_views(result))
    expect_true("lateral" %in% atlas_views(result))
  })

  for (polygons in c(FALSE, TRUE)) {
    it(paste0("warns when all views removed [", rep_name(polygons), "]"), {
      atlas <- make_multiview_atlas(polygons = polygons)
      expect_warning(
        expect_warning(
          atlas_view_remove(atlas, ".*", match = "pattern"),
          "All views removed"
        ),
        "no 2D geometry"
      )
    })
  }
})


# atlas_view_keep ----

describe("atlas_view_keep", {
  for (polygons in c(FALSE, TRUE)) {
    it(paste0("keeps only matching views [", rep_name(polygons), "]"), {
      atlas <- make_multiview_atlas(polygons = polygons)
      result <- atlas_view_keep(atlas, "sagittal")
      expect_identical(atlas_views(result), "sagittal")
    })
  }

  for (polygons in c(FALSE, TRUE)) {
    it(paste0("keeps multiple views with vector [", rep_name(polygons), "]"), {
      atlas <- make_multiview_atlas(polygons = polygons)
      result <- atlas_view_keep(atlas, c("axial_1", "sagittal"))
      expect_identical(
        sort(atlas_views(result)),
        c("axial_1", "sagittal")
      )
    })
  }

  it("refuses an sf atlas without sf, as atlas_view_remove does", {
    atlas <- make_multiview_atlas(polygons = FALSE)
    local_mocked_bindings(has_sf = function() FALSE)
    # Without the guard this reaches reposition_views().
    expect_error(atlas_view_keep(atlas, "sagittal"), "atlas_view_keep")
  })

  for (polygons in c(FALSE, TRUE)) {
    it(paste0("warns when no views match [", rep_name(polygons), "]"), {
      atlas <- make_multiview_atlas(polygons = polygons)
      expect_warning(
        expect_warning(
          atlas_view_keep(atlas, "nonexistent"),
          "matched no view in this atlas"
        ),
        "No views matched"
      )
    })
  }
})


describe("the deprecated pruning wrappers", {
  it("restate their replacement's signature exactly", {
    # Each wrapper spells out the real verb's defaults by hand.
    expect_identical(
      formals(atlas_view_remove_region),
      formals(atlas_prune_region)
    )
    expect_identical(
      formals(atlas_view_remove_small),
      formals(atlas_prune_small)
    )
    expect_identical(formals(atlas_view_select), formals(atlas_prune_weak))
    expect_identical(formals(relabel_atlas), formals(atlas_relabel))
  })

  it("forwards ignore.case rather than only declaring it", {
    # formals() sees the declared argument, not whether it is passed.
    atlas <- make_case_atlas(polygons = TRUE)
    pattern <- "^lh_area_1$"

    wrapped <- suppressWarnings(
      atlas_view_remove_region(atlas, pattern, ignore.case = FALSE)
    )
    direct <- atlas_prune_region(atlas, pattern, ignore.case = FALSE)

    expect_identical(case_geom_labels(wrapped), case_geom_labels(direct))
  })

  it("warn, naming their replacement, and forward their arguments", {
    # relabel_atlas() is the only one renamed for findability.
    mapping <- c("Left-Thalamus" = "lh_thalamus")

    lifecycle::expect_deprecated(
      old <- relabel_atlas(aseg(), mapping),
      regexp = "atlas_relabel"
    )
    expect_identical(old, atlas_relabel(aseg(), mapping))

    # The mapping has to travel.
    expect_false(identical(atlas_relabel(aseg(), mapping), aseg()))
  })
})


describe("atlas_view_remove_region (deprecated)", {
  it("warns, naming the new verb, and forwards every argument", {
    atlas <- make_multiview_atlas()

    lifecycle::expect_deprecated(
      old <- atlas_view_remove_region(atlas, "lh_frontal"),
      regexp = "atlas_prune_region"
    )
    expect_identical(old, atlas_prune_region(atlas, "lh_frontal"))

    # `match_on` and `views` both have to travel.
    one_view <- atlas_views(atlas)[1]
    by_region <- suppressWarnings(atlas_view_remove_region(
      atlas,
      "^frontal$",
      match_on = "region",
      views = one_view
    ))
    expected <- atlas_prune_region(
      atlas,
      "^frontal$",
      match_on = "region",
      views = one_view
    )
    # Deliberately matches nothing, which now warns.
    as_label <- expect_warning(
      atlas_prune_region(atlas, "^frontal$", views = one_view),
      "No regions matched"
    )
    unscoped <- atlas_prune_region(atlas, "^frontal$", match_on = "region")

    # Both comparisons must be able to differ.
    expect_false(identical(expected, as_label))
    expect_false(identical(expected, unscoped))
    expect_identical(by_region, expected)
  })
})


describe("atlas_view_remove_small (deprecated)", {
  it("warns, naming the new verb, and forwards every argument", {
    atlas <- make_multiview_atlas()

    lifecycle::expect_deprecated(
      old <- atlas_view_remove_small(atlas, min_area = 10),
      regexp = "atlas_prune_small"
    )
    expect_identical(old, atlas_prune_small(atlas, min_area = 10))

    # `scope` has to travel too.
    by_piece <- suppressWarnings(atlas_view_remove_small(
      atlas,
      min_area = 10,
      scope = "piece"
    ))
    expected <- atlas_prune_small(atlas, min_area = 10, scope = "piece")
    by_region <- atlas_prune_small(atlas, min_area = 10, scope = "region")

    expect_false(identical(expected, by_region))
    expect_identical(by_piece, expected)
  })
})


# atlas_prune_region ----

describe("atlas_prune_region", {
  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "removes region from geometry only, keeps core and palette [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_multiview_atlas(polygons = polygons)
        result <- atlas_prune_region(atlas, "lh_frontal")

        expect_false("lh_frontal" %in% atlas_data(result)$geom$label)
        expect_true("lh_frontal" %in% atlas_core(result)$label)
        expect_true("lh_frontal" %in% names(atlas_palette(result)))
      }
    )
  }

  for (polygons in c(FALSE, TRUE)) {
    it(paste0("matches on region via core lookup [", rep_name(polygons), "]"), {
      atlas <- make_multiview_atlas(polygons = polygons)
      result <- atlas_prune_region(atlas, "frontal", match_on = "region")

      expect_false("lh_frontal" %in% atlas_data(result)$geom$label)
      expect_false("rh_frontal" %in% atlas_data(result)$geom$label)
      expect_true("lh_parietal" %in% atlas_data(result)$geom$label)
    })
  }

  for (polygons in c(FALSE, TRUE)) {
    it(paste0("preserves NA-label rows [", rep_name(polygons), "]"), {
      atlas <- make_multiview_atlas(polygons = polygons)
      atlas@data$geom$label[1] <- NA
      n_na <- sum(is.na(atlas_data(atlas)$geom$label))
      result <- atlas_prune_region(atlas, "insula")
      expect_identical(sum(is.na(atlas_data(result)$geom$label)), n_na)
    })
  }

  for (polygons in c(FALSE, TRUE)) {
    it(paste0("preserves context geometry labels [", rep_name(polygons), "]"), {
      atlas <- make_multiview_atlas(polygons = polygons)
      result <- atlas_prune_region(atlas, "ctx_left")
      expect_false("ctx_left" %in% atlas_data(result)$geom$label)
    })
  }
})


# atlas_prune_weak ----

# Three views over two bilateral regions.
make_prune_weak_spec_atlas <- function(spec, core, polygons = FALSE) {
  # nolint start: object_usage_linter. Helpers live in helper-polygons.R.
  square <- function(label, view, x_off, size) {
    ring(
      label,
      view,
      c(
        x_off,
        0,
        x_off + size,
        0,
        x_off + size,
        size,
        x_off,
        size,
        x_off,
        0
      )
    )
  }

  all_views <- unique(spec$view)
  x_off <- (match(spec$view, all_views) - 1) * 40 + seq_len(nrow(spec)) * 0.01
  rings <- Map(square, spec$label, spec$view, x_off, spec$size)

  ggseg_atlas(
    atlas = "test",
    type = "cortical",
    core = core,
    palette = stats::setNames(
      rep("#FF0000", nrow(core)),
      core$label
    ),
    data = ggseg_data_cortical(geom = rings_as_geom(rings, polygons))
  )
  # nolint end
}

make_prune_weak_atlas <- function(
  polygons = FALSE,
  context_only_view = FALSE
) {
  # nolint start: object_usage_linter. Helpers live in helper-polygons.R.
  square <- function(label, view, x_off, size) {
    ring(
      label,
      view,
      c(
        x_off,
        0,
        x_off + size,
        0,
        x_off + size,
        size,
        x_off,
        size,
        x_off,
        0
      )
    )
  }

  spec <- rbind(
    data.frame(label = "lh_frontal", view = "axial_1", size = 4),
    data.frame(label = "rh_frontal", view = "axial_1", size = 4),
    data.frame(label = "lh_frontal", view = "axial_2", size = 1),
    data.frame(label = "rh_frontal", view = "axial_2", size = 1),
    data.frame(label = "lh_temporal", view = "axial_1", size = 1),
    data.frame(label = "rh_temporal", view = "axial_1", size = 1),
    data.frame(label = "lh_temporal", view = "axial_2", size = 4),
    data.frame(label = "rh_temporal", view = "axial_2", size = 4),
    data.frame(label = "lh_frontal", view = "sagittal", size = 4),
    data.frame(label = "lh_temporal", view = "sagittal", size = 4),
    data.frame(label = "outline", view = "axial_1", size = 9),
    data.frame(label = "outline", view = "axial_2", size = 9),
    data.frame(label = "outline", view = "sagittal", size = 9)
  )

  all_views <- c("axial_1", "axial_2", "sagittal")
  if (context_only_view) {
    spec <- rbind(
      spec,
      data.frame(label = "outline", view = "coronal", size = 9)
    )
    all_views <- c(all_views, "coronal")
  }

  x_off <- (match(spec$view, all_views) - 1) *
    40 +
    seq_len(nrow(spec)) * 0.01
  rings <- Map(square, spec$label, spec$view, x_off, spec$size)

  core <- data.frame(
    hemi = c("left", "right", "left", "right"),
    region = c("frontal", "frontal", "temporal", "temporal"),
    label = c("lh_frontal", "rh_frontal", "lh_temporal", "rh_temporal"),
    display = c("frontal", "frontal", "temporal", "temporal")
  )

  ggseg_atlas(
    atlas = "test",
    type = "cortical",
    core = core,
    palette = setNames(
      c("#FF0000", "#00FF00", "#0000FF", "#FFFF00"),
      core$label
    ),
    data = ggseg_data_cortical(geom = rings_as_geom(rings, polygons))
  )
  # nolint end
}

describe("atlas_view_select (deprecated)", {
  it("warns, and delegates to atlas_prune_weak", {
    atlas <- make_prune_weak_atlas()

    lifecycle::expect_deprecated(
      suppressMessages(old <- atlas_view_select(atlas)),
      # Pin the name the warning points at: that is the rename's point.
      regexp = "atlas_prune_weak"
    )
    suppressMessages(new <- atlas_prune_weak(atlas))

    expect_identical(old, new)
  })

  it("forwards its arguments rather than falling back on the defaults", {
    atlas <- make_prune_weak_atlas()

    # `threshold` reaches the new verb.
    suppressWarnings(
      expect_error(
        atlas_view_select(atlas, threshold = 1.5),
        "between 0 and 1"
      )
    )

    # `weights` reaches it too, and has to change the answer.
    w <- c(sagittal = 0.1)
    suppressWarnings(
      suppressMessages(weighted <- atlas_view_select(atlas, weights = w))
    )
    suppressMessages(expected <- atlas_prune_weak(atlas, weights = w))
    suppressMessages(unweighted <- atlas_prune_weak(atlas))

    expect_false(identical(expected, unweighted))
    expect_identical(weighted, expected)
  })
})


describe("atlas_prune_weak region keying", {
  views_of <- function(atlas, label) {
    flat <- polygons_unnest(atlas_polygons(atlas))
    sort(unique(flat$view[flat$label == label]))
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "keeps a pair together when their per-label best views disagree [",
        rep_name(polygons),
        "]"
      ),
      {
        # The shared fixture is symmetric, so both keyings agree on it.
        spec <- rbind(
          data.frame(label = "lh_frontal", view = "axial_1", size = 4),
          data.frame(label = "rh_frontal", view = "axial_1", size = 1),
          data.frame(label = "lh_frontal", view = "axial_2", size = 1),
          data.frame(label = "rh_frontal", view = "axial_2", size = 4)
        )
        core <- data.frame(
          hemi = c("left", "right"),
          region = c("frontal", "frontal"),
          label = c("lh_frontal", "rh_frontal"),
          display = c("frontal", "frontal")
        )
        atlas <- make_prune_weak_spec_atlas(spec, core, polygons = polygons)

        result <- suppressMessages(atlas_prune_weak(atlas))

        expect_setequal(views_of(result, "lh_frontal"), c("axial_1", "axial_2"))
        expect_setequal(views_of(result, "rh_frontal"), c("axial_1", "axial_2"))
      }
    )
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "keeps a label whose region's chosen views do not hold it [",
        rep_name(polygons),
        "]"
      ),
      {
        # The region is largest in the view holding only its left label.
        spec <- rbind(
          data.frame(label = "lh_frontal", view = "view_a", size = 4),
          data.frame(label = "rh_frontal", view = "view_b", size = 1)
        )
        core <- data.frame(
          hemi = c("left", "right"),
          region = c("frontal", "frontal"),
          label = c("lh_frontal", "rh_frontal"),
          display = c("frontal", "frontal")
        )
        atlas <- make_prune_weak_spec_atlas(spec, core, polygons = polygons)

        result <- suppressMessages(atlas_prune_weak(atlas, threshold = 0.6))

        expect_identical(views_of(result, "rh_frontal"), "view_b")
        expect_identical(views_of(result, "lh_frontal"), "view_a")
      }
    )
  }
})


describe("atlas_prune_weak label escaping", {
  views_of <- function(atlas, label) {
    flat <- polygons_unnest(atlas_polygons(atlas))
    sort(unique(flat$view[flat$label == label]))
  }

  # ggsegBrainnetome ships `lh_V5-MT+_L`; `+` needs escaping.
  for (bad in c("lh_V5-MT+_L", "lh_area(1_L")) {
    for (polygons in c(FALSE, TRUE)) {
      it(
        paste0(
          "prunes a label holding regex metacharacters: ",
          bad,
          " [",
          rep_name(polygons),
          "]"
        ),
        {
          spec <- rbind(
            data.frame(label = bad, view = "view_a", size = 4),
            data.frame(label = bad, view = "view_b", size = 1),
            data.frame(label = "rh_other", view = "view_a", size = 1),
            data.frame(label = "rh_other", view = "view_b", size = 4)
          )
          core <- data.frame(
            hemi = c("left", "right"),
            region = c("metachar", "other"),
            label = c(bad, "rh_other"),
            display = c("metachar", "other")
          )
          atlas <- make_prune_weak_spec_atlas(spec, core, polygons = polygons)

          result <- suppressMessages(atlas_prune_weak(atlas))

          # Both views keep a region, so neither is dropped whole.
          expect_setequal(atlas_views(result), c("view_a", "view_b"))
          expect_identical(views_of(result, bad), "view_a")
          expect_identical(views_of(result, "rh_other"), "view_b")
        }
      )
    }
  }

  # An unescaped `.` is a wildcard.
  it("does not prune a label the unescaped pattern would over-match", {
    spec <- rbind(
      data.frame(label = "lh_a.c", view = "view_a", size = 4),
      data.frame(label = "lh_a.c", view = "view_b", size = 1),
      data.frame(label = "lh_abc", view = "view_a", size = 4),
      data.frame(label = "lh_abc", view = "view_b", size = 4)
    )
    core <- data.frame(
      hemi = c("left", "left"),
      region = c("dotted", "plain"),
      label = c("lh_a.c", "lh_abc"),
      display = c("dotted", "plain")
    )
    atlas <- make_prune_weak_spec_atlas(spec, core, polygons = TRUE)

    result <- suppressMessages(atlas_prune_weak(atlas))

    expect_identical(views_of(result, "lh_a.c"), "view_a")
    expect_setequal(views_of(result, "lh_abc"), c("view_a", "view_b"))
  })
})


describe("atlas_prune_weak", {
  views_of <- function(atlas, label) {
    flat <- polygons_unnest(atlas_polygons(atlas))
    sort(unique(flat$view[flat$label == label]))
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "drops a view that draws only context [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_prune_weak_atlas(
          polygons = polygons,
          context_only_view = TRUE
        )
        expect_true("coronal" %in% atlas_views(atlas))

        expect_message(result <- atlas_prune_weak(atlas))

        expect_false("coronal" %in% atlas_views(result))
        expect_setequal(
          atlas_views(result),
          c("axial_1", "axial_2", "sagittal")
        )
      }
    )
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "drops a context-only view at every threshold [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_prune_weak_atlas(
          polygons = polygons,
          context_only_view = TRUE
        )
        for (threshold in c(0, 0.5, 1)) {
          expect_message(
            result <- atlas_prune_weak(atlas, threshold = threshold)
          )
          expect_false("coronal" %in% atlas_views(result))
        }
      }
    )
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "drops a region from views where it is only a sliver [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_prune_weak_atlas(polygons = polygons)
        expect_message(
          result <- atlas_prune_weak(atlas),
          "Regions drawn per view"
        )

        expect_false("axial_2" %in% views_of(result, "rh_frontal"))
        expect_true("axial_1" %in% views_of(result, "rh_frontal"))
        expect_false("axial_1" %in% views_of(result, "rh_temporal"))
        expect_true("axial_2" %in% views_of(result, "rh_temporal"))
      }
    )
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "keeps left and right of a region in the same views [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_prune_weak_atlas(polygons = polygons)
        expect_message(result <- atlas_prune_weak(atlas))

        for (region in c("frontal", "temporal")) {
          expect_identical(
            setdiff(views_of(result, paste0("lh_", region)), "sagittal"),
            views_of(result, paste0("rh_", region))
          )
        }
      }
    )
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "keeps a single-hemisphere view competitive [",
        rep_name(polygons),
        "]"
      ),
      {
        # Sagittal holds half the area of a bilateral view.
        atlas <- make_prune_weak_atlas(polygons = polygons)
        expect_message(result <- atlas_prune_weak(atlas, threshold = 0.9))

        expect_true("sagittal" %in% views_of(result, "lh_frontal"))
        expect_true("sagittal" %in% views_of(result, "lh_temporal"))
      }
    )
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "honours explicit weights over the automatic ones [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_prune_weak_atlas(polygons = polygons)
        expect_message(
          result <- atlas_prune_weak(
            atlas,
            threshold = 0.9,
            weights = c(sagittal = 0.1)
          )
        )

        expect_false("sagittal" %in% views_of(result, "lh_frontal"))
      }
    )
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0("never drops a region from every view [", rep_name(polygons), "]"),
      {
        atlas <- make_prune_weak_atlas(polygons = polygons)
        expect_message(result <- atlas_prune_weak(atlas, threshold = 1))

        for (label in atlas_labels(result)) {
          expect_gt(length(views_of(result, label)), 0)
        }
      }
    )
  }

  for (polygons in c(FALSE, TRUE)) {
    it(paste0("leaves context geometry alone [", rep_name(polygons), "]"), {
      atlas <- make_prune_weak_atlas(polygons = polygons)
      expect_message(result <- atlas_prune_weak(atlas, threshold = 1))

      expect_setequal(views_of(result, "outline"), views_of(atlas, "outline"))
    })
  }

  for (polygons in c(FALSE, TRUE)) {
    it(paste0("preserves core and palette [", rep_name(polygons), "]"), {
      atlas <- make_prune_weak_atlas(polygons = polygons)
      expect_message(result <- atlas_prune_weak(atlas))

      expect_identical(atlas_core(result), atlas_core(atlas))
      expect_identical(atlas_palette(result), atlas_palette(atlas))
    })
  }

  for (polygons in c(FALSE, TRUE)) {
    it(paste0("rejects an out-of-range threshold [", rep_name(polygons), "]"), {
      atlas <- make_prune_weak_atlas(polygons = polygons)
      expect_error(atlas_prune_weak(atlas, threshold = 1.5), "between 0 and 1")
      expect_error(atlas_prune_weak(atlas, threshold = -1), "between 0 and 1")
    })
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "rejects weights naming an unknown view [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_prune_weak_atlas(polygons = polygons)
        expect_error(
          atlas_prune_weak(atlas, weights = c(coronal = 2)),
          "Unknown view"
        )
      }
    )
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "warns and returns the atlas unchanged when there is no 2D geometry [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_prune_weak_atlas(polygons = polygons)
        atlas@data$geom <- NULL
        atlas@data$sf <- NULL

        expect_warning(result <- atlas_prune_weak(atlas), "no 2D geometry")
        expect_identical(result, atlas)
      }
    )
  }
})


# atlas_prune_small ----

describe("atlas_prune_small", {
  n_pieces <- function(x) {
    flat <- polygons_unnest(if (is_ggseg_atlas(x)) atlas_polygons(x) else x)
    length(unique(paste(flat$label, flat$view)))
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "removes small polygons below threshold [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_multiview_atlas(polygons = polygons)
        n_before <- n_pieces(atlas)
        expect_message(
          result <- atlas_prune_small(atlas, min_area = 2),
          "Removed"
        )
        n_after <- n_pieces(result)
        expect_lt(n_after, n_before)
      }
    )
  }

  for (polygons in c(FALSE, TRUE)) {
    it(paste0("never removes context geometries [", rep_name(polygons), "]"), {
      atlas <- make_multiview_atlas(polygons = polygons)
      ctx_labels <- setdiff(
        atlas_polygons(atlas)$label,
        c(atlas_core(atlas)$label, NA)
      )
      expect_message(
        result <- atlas_prune_small(atlas, min_area = 2),
        "Removed"
      )
      remaining_labels <- unique(atlas_polygons(result)$label)
      expect_true(all(ctx_labels %in% remaining_labels))
    })
  }

  for (polygons in c(FALSE, TRUE)) {
    it(paste0("scopes to specific views [", rep_name(polygons), "]"), {
      atlas <- make_multiview_atlas(polygons = polygons)
      expect_message(
        result_all <- atlas_prune_small(atlas, min_area = 2),
        "Removed"
      )
      expect_message(
        result_axial <- atlas_prune_small(
          atlas,
          min_area = 2,
          views = c("axial_1", "axial_2")
        ),
        "Removed"
      )

      expect_gte(n_pieces(result_axial), n_pieces(result_all))
    })
  }

  it("preserves core and palette", {
    atlas <- make_multiview_atlas(polygons = TRUE)
    expect_message(
      result <- atlas_prune_small(atlas, min_area = 2),
      "Removed"
    )
    expect_identical(atlas_core(result), atlas_core(atlas))
    expect_identical(atlas_palette(result), atlas_palette(atlas))
  })

  it("warns when no 2D data", {
    atlas <- make_test_atlas(polygons = TRUE)
    atlas@data$geom <- NULL
    expect_warning(
      atlas_prune_small(atlas, min_area = 1),
      "no 2D geometry"
    )
  })

  it("removes small geometries from a polygon-only atlas", {
    poly <- make_multiview_atlas(polygons = TRUE)
    expect_message(
      result <- atlas_prune_small(poly, min_area = 2),
      "Removed"
    )
    expect_null(atlas_data(result)$sf)

    expect_lt(
      n_pieces(atlas_data(result)$geom),
      n_pieces(atlas_data(poly)$geom)
    )
  })
})


# atlas_view_gather ----

describe("atlas_view_gather", {
  it("repositions views without gaps", {
    atlas <- make_multiview_atlas()
    trimmed <- atlas_view_remove(atlas, "axial_2")
    result <- atlas_view_gather(trimmed)

    expect_s3_class(atlas_data(result)$geom, "sf")
    expect_identical(
      sort(unique(atlas_data(result)$geom$view)),
      sort(unique(atlas_data(trimmed)$geom$view))
    )
  })

  it("warns when no 2D data", {
    atlas <- make_test_atlas(polygons = TRUE)
    atlas@data$geom <- NULL
    expect_warning(atlas_view_gather(atlas), "no 2D geometry")
  })

  it("repositions a polygon-only atlas without sf", {
    poly <- make_multiview_atlas(polygons = TRUE)
    result <- atlas_view_gather(poly)

    expect_null(atlas_data(result)$sf)
    expect_s3_class(atlas_data(result)$geom, "brain_polygons")

    # each hemi+view group occupies a disjoint horizontal band (packed left
    # to right with gaps); the exact ordering is representation-dependent.
    flat <- polygons_unnest(atlas_data(result)$geom)
    hemi <- rep("", nrow(flat))
    hemi[grepl("^lh", flat$label)] <- "left"
    hemi[grepl("^rh", flat$label)] <- "right"
    groups <- split(seq_len(nrow(flat)), paste(hemi, flat$view))
    ranges <- lapply(groups, function(idx) range(flat$x[idx]))
    ordered <- ranges[order(vapply(ranges, `[`, numeric(1), 1))]
    for (i in seq_len(length(ordered) - 1)) {
      expect_lte(ordered[[i]][2], ordered[[i + 1]][1])
    }
  })

  it("keeps cortical hemi+view groups spatially coherent", {
    atlas <- make_cortical_hemi_atlas()
    result <- atlas_view_gather(atlas)

    sf <- atlas_data(result)$geom
    for (v in unique(sf$view)) {
      lh_rows <- sf[sf$view == v & grepl("^lh_", sf$label), ]
      rh_rows <- sf[sf$view == v & grepl("^rh_", sf$label), ]
      if (nrow(lh_rows) > 0 && nrow(rh_rows) > 0) {
        lh_bbox <- sf::st_bbox(lh_rows)
        rh_bbox <- sf::st_bbox(rh_rows)
        expect_true(
          lh_bbox["xmax"] < rh_bbox["xmin"] ||
            rh_bbox["xmax"] < lh_bbox["xmin"]
        )
      }
    }
  })
})


# atlas_view_reorder ----

describe("atlas_view_reorder", {
  for (polygons in c(FALSE, TRUE)) {
    it(paste0("reorders views as specified [", rep_name(polygons), "]"), {
      atlas <- make_multiview_atlas(polygons = polygons)
      result <- atlas_view_reorder(atlas, c("sagittal", "axial_2", "axial_1"))

      views_in_order <- atlas_views(result)
      expect_identical(views_in_order, c("sagittal", "axial_2", "axial_1"))
    })
  }

  for (polygons in c(FALSE, TRUE)) {
    it(paste0("appends unspecified views at end [", rep_name(polygons), "]"), {
      atlas <- make_multiview_atlas(polygons = polygons)
      result <- atlas_view_reorder(atlas, "sagittal")

      views_in_order <- atlas_views(result)
      expect_identical(views_in_order[1], "sagittal")
      expect_length(views_in_order, 3)
    })
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "appends all current views when given only nonexistent ones [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_multiview_atlas(polygons = polygons)
        expect_warning(
          result <- atlas_view_reorder(atlas, "nonexistent"),
          "names no view in this atlas"
        )
        expect_length(atlas_views(result), 3)
      }
    )
  }

  it("reorders cortical views with hemi sub-groups", {
    atlas <- make_cortical_hemi_atlas()
    result <- atlas_view_reorder(atlas, c("medial", "lateral"))

    views_in_order <- unique(atlas_data(result)$geom$view)
    expect_identical(views_in_order, c("medial", "lateral"))

    sf <- atlas_data(result)$geom
    medial_bbox <- sf::st_bbox(sf[sf$view == "medial", ])
    lateral_bbox <- sf::st_bbox(sf[sf$view == "lateral", ])
    expect_lt(medial_bbox["xmax"], lateral_bbox["xmin"])
  })
})


# polygon-only view operations ----

describe("view operations on polygon-only atlases", {
  poly_views <- function(atlas) {
    unique(polygons_unnest(atlas_data(atlas)$geom)$view)
  }

  it("atlas_context_remove drops context geometry without sf", {
    poly <- make_test_atlas(polygons = TRUE)
    result <- atlas_context_remove(poly)
    expect_null(atlas_data(result)$sf)
    expect_false("lh_unknown" %in% atlas_data(result)$geom$label)
    expect_setequal(atlas_data(result)$geom$label, atlas_core(result)$label)
  })

  it("atlas_view_keep keeps only matching views without sf", {
    poly <- make_multiview_atlas(polygons = TRUE)
    result <- atlas_view_keep(poly, "axial_1")
    expect_null(atlas_data(result)$sf)
    expect_identical(poly_views(result), "axial_1")
  })

  it("atlas_prune_region drops a region's geometry without sf", {
    poly <- make_test_atlas(polygons = TRUE)
    result <- atlas_prune_region(poly, "lh_frontal", match_on = "label")
    expect_null(atlas_data(result)$sf)
    expect_false("lh_frontal" %in% atlas_data(result)$geom$label)
    # core is untouched by a view-only removal
    expect_true("lh_frontal" %in% atlas_core(result)$label)
  })

  it("atlas_prune_region by region matches sf-path geometry", {
    atlas <- make_multiview_atlas()
    sf_res <- atlas_prune_region(atlas, "frontal", match_on = "region")
    poly_res <- atlas_prune_region(
      as_polygon_atlas(atlas),
      "frontal",
      match_on = "region"
    )
    expect_setequal(
      unique(atlas_data(sf_res)$geom$label),
      atlas_data(poly_res)$geom$label
    )
  })

  it("atlas_view_reorder lays views out in the requested order", {
    poly <- make_cortical_hemi_atlas(polygons = TRUE)
    result <- atlas_view_reorder(poly, c("medial", "lateral"))
    expect_null(atlas_data(result)$sf)

    flat <- polygons_unnest(atlas_data(result)$geom)
    medial_xmax <- max(flat$x[flat$view == "medial"])
    lateral_xmin <- min(flat$x[flat$view == "lateral"])
    expect_lte(medial_xmax, lateral_xmin)
  })
})


# context ordering in as.data.frame ----

describe("as.data.frame context ordering", {
  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "places context geometries before non-context [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_test_atlas(polygons = polygons)
        df <- as.data.frame(atlas)

        is_ctx <- !df$label %in% atlas_core(atlas)$label | is.na(df$label)
        ctx_positions <- which(is_ctx)
        non_ctx_positions <- which(!is_ctx)

        if (length(ctx_positions) > 0 && length(non_ctx_positions) > 0) {
          expect_lt(max(ctx_positions), min(non_ctx_positions))
        }
      }
    )
  }

  it("works with atlas that has no context geometry", {
    atlas <- make_test_atlas()
    keep <- atlas_data(atlas)$geom$label %in% atlas_core(atlas)$label
    atlas@data$geom <- atlas_data(atlas)$geom[keep, ]
    df <- as.data.frame(atlas)
    expect_s3_class(df, "sf")
    expect_identical(nrow(df), 3L)
  })
})


describe("subclass preservation", {
  it("manipulation functions preserve cortical_atlas subclass", {
    atlas <- make_test_atlas(polygons = TRUE)
    expect_s3_class(atlas, "cortical_atlas")

    expect_s3_class(
      atlas_region_remove(atlas, "parietal"),
      "cortical_atlas"
    )
    expect_s3_class(
      atlas_region_keep(atlas, "frontal"),
      "cortical_atlas"
    )
    expect_s3_class(
      atlas_region_contextual(atlas, "parietal"),
      "cortical_atlas"
    )
    expect_s3_class(
      atlas_region_rename(atlas, "frontal", "front"),
      "cortical_atlas"
    )
    expect_s3_class(
      atlas_core_add(atlas, data.frame(region = "frontal", score = 1)),
      "cortical_atlas"
    )
  })

  it("view functions preserve cortical_atlas subclass", {
    atlas <- make_multiview_atlas(polygons = TRUE)
    expect_s3_class(atlas, "cortical_atlas")

    expect_s3_class(
      atlas_view_remove(atlas, "sagittal"),
      "cortical_atlas"
    )
    expect_s3_class(
      atlas_view_keep(atlas, c("axial_1", "axial_2")),
      "cortical_atlas"
    )
    expect_s3_class(
      atlas_prune_region(atlas, "lh_frontal"),
      "cortical_atlas"
    )
    expect_message(
      removed <- atlas_prune_small(atlas, min_area = 2),
      "Removed"
    )
    expect_s3_class(removed, "cortical_atlas")
    expect_s3_class(atlas_view_gather(atlas), "cortical_atlas")
    expect_warning(
      reordered <- atlas_view_reorder(
        atlas,
        c("sagittal", "axial_1", "coronal_2")
      ),
      "names no view in this atlas"
    )
    expect_s3_class(reordered, "cortical_atlas")
  })

  it("bundled atlases have correct subclasses", {
    expect_true(is_cortical_atlas(dk()))
    expect_s3_class(dk(), "cortical_atlas")
    expect_s3_class(dk(), "ggseg_atlas")
    expect_true(is_subcortical_atlas(aseg()))
    expect_s3_class(aseg(), "subcortical_atlas")
    expect_true(is_tract_atlas(tracula()))
    expect_s3_class(tracula(), "tract_atlas")
  })
})


describe("deprecated wrappers", {
  it("brain_regions() warns and returns regions", {
    lifecycle::expect_deprecated(
      result <- brain_regions(dk())
    )
    expect_type(result, "character")
    expect_gt(length(result), 0)
  })

  it("brain_labels() warns and returns labels", {
    lifecycle::expect_deprecated(
      result <- brain_labels(dk())
    )
    expect_type(result, "character")
    expect_gt(length(result), 0)
  })

  it("brain_views() warns and returns views", {
    lifecycle::expect_deprecated(
      result <- brain_views(dk())
    )
    expect_type(result, "character")
  })
})


describe("atlas_region_remove", {
  it("removes region from cortical atlas with vertices", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_region_remove(atlas, "frontal")
    expect_false("frontal" %in% atlas_regions(result))
    expect_true("parietal" %in% atlas_regions(result))
  })

  it("removes region by label pattern", {
    atlas <- make_test_atlas(polygons = TRUE)
    result <- atlas_region_remove(atlas, "lh_frontal", match_on = "label")
    labels <- atlas_labels(result)
    expect_false("lh_frontal" %in% labels)
    expect_true("rh_frontal" %in% labels)
  })
})


describe("atlas_region_contextual", {
  it("removes from core but keeps sf geometry", {
    atlas <- make_test_atlas()
    result <- atlas_region_contextual(atlas, "parietal")
    expect_false("parietal" %in% atlas_regions(result))
    sf_labels <- atlas_sf(result)$label
    expect_true("lh_parietal" %in% sf_labels)
  })
})


describe("atlas_prune_region", {
  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "removes region geometry from specific views [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_multiview_atlas(polygons = polygons)
        result <- atlas_prune_region(
          atlas,
          "frontal",
          match_on = "region",
          views = "axial_1"
        )
        flat <- polygons_unnest(atlas_polygons(result))
        frontal <- grepl("frontal", flat$label, ignore.case = TRUE)
        expect_false(any(frontal & flat$view == "axial_1"))
        expect_true(any(frontal & flat$view == "axial_2"))
      }
    )
  }

  for (polygons in c(FALSE, TRUE)) {
    it(paste0("removes by label pattern [", rep_name(polygons), "]"), {
      atlas <- make_multiview_atlas(polygons = polygons)
      result <- atlas_prune_region(
        atlas,
        "lh_frontal",
        match_on = "label"
      )
      expect_false("lh_frontal" %in% atlas_polygons(result)$label)
    })
  }

  it("warns when atlas has no 2D data", {
    core <- data.frame(
      hemi = "left",
      region = "frontal",
      label = "lh_frontal",
      display = "frontal"
    )
    vertices <- data.frame(label = "lh_frontal")
    vertices$vertices <- list(1L:3L)
    atlas <- ggseg_atlas(
      atlas = "test",
      type = "cortical",
      core = core,
      data = ggseg_data_cortical(vertices = vertices)
    )
    expect_warning(
      atlas_prune_region(atlas, "frontal"),
      "no 2D geometry"
    )
  })
})


describe("atlas_view_keep", {
  for (polygons in c(FALSE, TRUE)) {
    it(paste0("keeps only specified views [", rep_name(polygons), "]"), {
      atlas <- make_multiview_atlas(polygons = polygons)
      result <- atlas_view_keep(atlas, "axial_1")
      views <- atlas_views(result)
      expect_identical(views, "axial_1")
    })
  }

  for (polygons in c(FALSE, TRUE)) {
    it(paste0("warns when no views match [", rep_name(polygons), "]"), {
      atlas <- make_multiview_atlas(polygons = polygons)
      expect_warning(
        expect_warning(
          atlas_view_keep(atlas, "nonexistent"),
          "matched no view in this atlas"
        ),
        "No views matched"
      )
    })
  }

  it("warns when atlas has no 2D data", {
    core <- data.frame(
      hemi = "left",
      region = "frontal",
      label = "lh_frontal",
      display = "frontal"
    )
    vertices <- data.frame(label = "lh_frontal")
    vertices$vertices <- list(1L:3L)
    atlas <- ggseg_atlas(
      atlas = "test",
      type = "cortical",
      core = core,
      data = ggseg_data_cortical(vertices = vertices)
    )
    expect_warning(atlas_view_keep(atlas, "lateral"), "no 2D geometry")
  })
})


describe("atlas_view_reorder", {
  it("warns when atlas has no 2D data", {
    core <- data.frame(
      hemi = "left",
      region = "frontal",
      label = "lh_frontal",
      display = "frontal"
    )
    vertices <- data.frame(label = "lh_frontal")
    vertices$vertices <- list(1L:3L)
    atlas <- ggseg_atlas(
      atlas = "test",
      type = "cortical",
      core = core,
      data = ggseg_data_cortical(vertices = vertices)
    )
    expect_warning(atlas_view_reorder(atlas, "lateral"), "no 2D geometry")
  })

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "appends unmentioned views to end of order [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_multiview_atlas(polygons = polygons)
        result <- atlas_view_reorder(atlas, "sagittal")
        views <- atlas_views(result)
        expect_identical(views[1], "sagittal")
      }
    )
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0("warns when the geometry has no rows [", rep_name(polygons), "]"),
      {
        atlas <- make_multiview_atlas(polygons = polygons)
        atlas@data$geom <- atlas_data(atlas)$geom[0, ]
        expect_warning(
          result <- atlas_view_reorder(atlas, "lateral"),
          "No matching views"
        )
        expect_identical(result, atlas)
      }
    )
  }
})


describe("rebuild_atlas_data", {
  it("works with subcortical atlas sf", {
    result <- atlas_view_keep(aseg(), "axial_2")
    expect_s3_class(result, "ggseg_atlas")
    expect_s3_class(atlas_data(result), "ggseg_data_subcortical")
  })

  it("works with tract atlas sf", {
    result <- atlas_view_keep(tracula(), "sagittal")
    expect_s3_class(result, "ggseg_atlas")
    expect_s3_class(atlas_data(result), "ggseg_data_tract")
  })
})


describe("region verbs match on label by default", {
  it("selects by label, so a hemisphere prefix can be matched", {
    left <- atlas_region_keep(aseg(), "^Left-")

    expect_true(all(startsWith(atlas_core(left)$label, "Left-")))
    expect_gt(nrow(atlas_core(left)), 0)
  })

  it("does not match a region spelling that differs from the label", {
    expect_warning(
      unchanged <- atlas_region_remove(aseg(), "brain stem"),
      "Nothing was removed"
    )
    expect_true("Brain-Stem" %in% atlas_core(unchanged)$label)
  })

  it("matches the region key when asked to", {
    removed <- atlas_region_remove(aseg(), "brain stem", match_on = "region")
    contextual <- atlas_region_contextual(
      aseg(),
      "brain stem",
      match_on = "region"
    )
    kept <- atlas_region_keep(aseg(), "brain stem", match_on = "region")

    expect_false("Brain-Stem" %in% atlas_core(removed)$label)
    expect_false("Brain-Stem" %in% atlas_core(contextual)$label)
    expect_identical(atlas_core(kept)$label, "Brain-Stem")
  })

  it("renames by label too, setting the region through a function", {
    renamed <- atlas_region_rename(
      aseg(),
      "^Brain-Stem$",
      \(region) "brainstem"
    )

    expect_identical(
      atlas_core(renamed)$region[atlas_core(renamed)$label == "Brain-Stem"],
      "brainstem"
    )
    expect_identical(atlas_core(renamed)$label, atlas_core(aseg())$label)
  })

  it("rewrites the region text in place when asked to match region", {
    renamed <- atlas_region_rename(
      aseg(),
      "brain stem",
      "brainstem",
      match_on = "region"
    )

    expect_identical(
      atlas_core(renamed)$region[atlas_core(renamed)$label == "Brain-Stem"],
      "brainstem"
    )
  })
})


describe("atlas_region_remove with subcortical atlas", {
  it("removes matching regions from subcortical core, palette, and meshes", {
    result <- atlas_region_remove(aseg(), "Thalamus")
    expect_false(any(grepl(
      "Thalamus",
      atlas_core(result)$region,
      ignore.case = TRUE
    )))
    expect_false(any(grepl(
      "Thalamus",
      names(atlas_palette(result)),
      ignore.case = TRUE
    )))
    expect_false(any(grepl(
      "Thalamus",
      atlas_data(result)$meshes$label,
      ignore.case = TRUE
    )))
  })
})


describe("atlas_region_contextual with subcortical atlas", {
  it("removes region from core/palette but keeps sf geometry", {
    result <- atlas_region_contextual(aseg(), "Thalamus")
    expect_false(any(grepl(
      "Thalamus",
      atlas_core(result)$region,
      ignore.case = TRUE
    )))
    expect_false(any(grepl(
      "Thalamus",
      names(atlas_palette(result)),
      ignore.case = TRUE
    )))
    expect_s3_class(atlas_data(result), "ggseg_data_subcortical")
  })
})


describe("atlas_region_keep with subcortical atlas", {
  it("keeps only matching regions", {
    result <- atlas_region_keep(aseg(), "hippocampus")
    expect_true(all(grepl(
      "hippocampus",
      atlas_core(result)$region,
      ignore.case = TRUE
    )))
    expect_s3_class(atlas_data(result), "ggseg_data_subcortical")
  })
})


describe("atlas_prune_region matching by region", {
  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "removes region geometry via region column match [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_test_atlas(polygons = polygons)
        result <- atlas_prune_region(
          atlas,
          "frontal",
          match_on = "region"
        )
        remaining_labels <- atlas_data(result)$geom$label
        expect_false("lh_frontal" %in% remaining_labels)
        expect_false("rh_frontal" %in% remaining_labels)
        expect_true("lh_parietal" %in% remaining_labels)
      }
    )
  }

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "warns and drops the geometry when all region geometries are removed [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_test_atlas(polygons = polygons)
        expect_warning(
          expect_warning(
            atlas_prune_region(atlas, ".*", match_on = "label"),
            "All region geometries removed"
          ),
          "no 2D geometry"
        )
      }
    )
  }
})


describe("atlas_view_reorder with nonexistent views", {
  it("appends unmatched order entries but still reorders", {
    atlas <- make_test_atlas()
    expect_warning(
      result <- atlas_view_reorder(atlas, "nonexistent"),
      "names no view in this atlas"
    )
    expect_s3_class(result, "ggseg_atlas")
  })
})


describe("atlas_region_remove with tract atlas", {
  it("removes matching regions from tract core and palette", {
    before <- tracula()
    expect_true(any(grepl("cst", atlas_core(before)$label, fixed = TRUE)))

    result <- atlas_region_remove(before, "cst", match_on = "label")

    expect_false(any(grepl("cst", atlas_core(result)$label, fixed = TRUE)))
    expect_lt(nrow(atlas_core(result)), nrow(atlas_core(before)))
    expect_s3_class(atlas_data(result), "ggseg_data_tract")
  })

  it("removes sf labels matching the pattern directly", {
    result <- atlas_region_remove(tracula(), "cst")
    remaining_sf <- atlas_data(result)$geom$label
    expect_false(any(grepl(
      "cst",
      remaining_sf,
      ignore.case = TRUE
    )))
  })
})


describe("atlas_region_contextual with tract atlas", {
  it("keeps sf but removes from core/palette", {
    before <- tracula()

    result <- atlas_region_contextual(before, "cst", match_on = "label")

    expect_false(any(grepl("cst", atlas_core(result)$label, fixed = TRUE)))
    expect_true(any(grepl("cst", atlas_data(result)$geom$label, fixed = TRUE)))
    expect_s3_class(atlas_data(result), "ggseg_data_tract")
  })
})


describe("atlas_region_keep with tract atlas", {
  it("keeps only matching regions", {
    result <- atlas_region_keep(tracula(), "cst", match_on = "label")

    # Guard the vacuous pass: all() of nothing is TRUE.
    expect_gt(nrow(atlas_core(result)), 0L)
    expect_true(all(grepl("cst", atlas_core(result)$label, fixed = TRUE)))
    expect_s3_class(atlas_data(result), "ggseg_data_tract")
  })
})


describe("guess_type edge cases", {
  it("returns subcortical when view column has no medial/lateral", {
    x <- data.frame(view = c("axial", "coronal"))
    expect_warning(
      result <- guess_type(x),
      "Atlas type not set"
    )
    expect_identical(result, "subcortical")
  })

  it("returns subcortical when no view info at all", {
    x <- data.frame(a = 1)
    expect_warning(
      result <- guess_type(x),
      "Atlas type not set"
    )
    expect_identical(result, "subcortical")
  })

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "reads views from the modern $data$geom slot for a ggseg_atlas [",
        rep_name(polygons),
        "]"
      ),
      {
        spec <- list(ring("lh_frontal", "lateral", c(0, 0, 1, 0, 1, 1, 0, 0)))
        core <- data.frame(
          hemi = "left",
          region = "frontal",
          label = "lh_frontal",
          display = "frontal"
        )
        atlas <- ggseg_atlas(
          atlas = "test",
          type = "cortical",
          core = core,
          data = ggseg_data_cortical(geom = rings_as_geom(spec, polygons))
        )
        # No legacy $sf slot: the view is read from $data$geom.
        atlas <- legacy_list_atlas(atlas)
        atlas$type <- NULL
        expect_warning(
          result <- guess_type(atlas),
          "Atlas type not set"
        )
        expect_identical(result, "cortical")
      }
    )
  }

  it("falls back to the legacy bare $sf slot when $data is not unified", {
    legacy <- structure(
      list(
        atlas = "old",
        sf = sf::st_sf(
          label = "lh_frontal",
          view = "lateral",
          geometry = sf::st_sfc(make_polygon())
        )
      ),
      class = "brain_atlas"
    )
    expect_warning(
      result <- guess_type(legacy),
      "Atlas type not set"
    )
    expect_identical(result, "cortical")
  })
})


describe("brain_atlas S3 method dispatch", {
  it("atlas_regions works on brain_atlas class", {
    atlas <- legacy_list_atlas(dk())
    class(atlas) <- c("brain_atlas", "list")
    result <- atlas_regions(atlas)
    expect_type(result, "character")
    expect_gt(length(result), 0)
  })

  it("atlas_labels works on brain_atlas class", {
    atlas <- legacy_list_atlas(dk())
    class(atlas) <- c("brain_atlas", "list")
    result <- atlas_labels(atlas)
    expect_type(result, "character")
    expect_gt(length(result), 0)
  })

  it("atlas_type works on brain_atlas class", {
    atlas <- legacy_list_atlas(dk())
    class(atlas) <- c("brain_atlas", "list")
    result <- atlas_type(atlas)
    expect_identical(result, "cortical")
  })
})


describe("atlas_region_remove with no sf data", {
  it("returns NULL sf when atlas has no sf", {
    core <- data.frame(
      hemi = c("left", "right"),
      region = c("frontal", "parietal"),
      label = c("lh_frontal", "rh_parietal"),
      display = c("frontal", "parietal")
    )
    vertices <- data.frame(
      label = c("lh_frontal", "rh_parietal")
    )
    vertices$vertices <- list(1L:3L, 4L:6L)
    atlas <- ggseg_atlas(
      atlas = "test",
      type = "cortical",
      core = core,
      data = ggseg_data_cortical(vertices = vertices)
    )
    result <- atlas_region_remove(atlas, "frontal")
    expect_null(atlas_data(result)$sf)
    expect_identical(nrow(atlas_core(result)), 1L)
  })
})


# coverage backfill for atlas_utils.R ----

describe("atlas_region_op edge cases", {
  make_sq <- function(x, y, s = 2) {
    sf::st_polygon(list(matrix(
      c(x, y, x + s, y, x + s, y + s, x, y + s, x, y),
      ncol = 2,
      byrow = TRUE
    )))
  }

  make_simple_op_atlas <- function() {
    sf_geom <- sf::st_sf(
      label = c("cortex", "wm"),
      view = c("v1", "v1"),
      geometry = sf::st_sfc(make_sq(0, 0, 10), make_sq(3, 3, 4))
    )
    core <- data.frame(
      hemi = c(NA, NA),
      region = c("cortex", "wm"),
      label = c("cortex", "wm"),
      display = c("cortex", "white matter")
    )
    ggseg_atlas(
      atlas = "op",
      type = "subcortical",
      palette = c(cortex = "#aaaaaa", wm = "#bbbbbb"),
      core = core,
      data = ggseg_data_subcortical(geom = sf_geom, meshes = NULL)
    )
  }

  it("errors when into is not a single label", {
    expect_error(
      atlas_region_op(
        make_simple_op_atlas(),
        "cortex",
        "wm",
        action = "union",
        into = c("a", "b")
      ),
      "must be a single label",
      fixed = TRUE
    )
  })

  it("errors when the op produces no geometry", {
    expect_error(
      atlas_region_op(
        make_simple_op_atlas(),
        "cortex",
        "cortex",
        action = "difference",
        into = "empty"
      ),
      "produced no geometry",
      fixed = TRUE
    )
  })

  it("computes a symmetric difference", {
    r <- atlas_region_op(
      make_simple_op_atlas(),
      "cortex",
      "wm",
      action = "symdifference",
      into = "sd"
    )
    expect_true("sd" %in% atlas_data(r)$geom$label)
  })

  it("matches operands on the region column", {
    r <- atlas_region_op(
      make_simple_op_atlas(),
      "cortex",
      "wm",
      action = "union",
      into = "u",
      match_on = "region"
    )
    expect_true("u" %in% atlas_data(r)$geom$label)
  })

  it("errors when an atlas has no 2D geometry to operate on", {
    atlas <- make_simple_op_atlas()
    atlas@data$geom <- NULL
    expect_error(
      atlas_region_op(atlas, "cortex", "wm", action = "union", into = "u"),
      "no 2D geometry",
      fixed = TRUE
    )
  })

  it("skips views with no x geometry but keeps views with both", {
    sf_geom <- sf::st_sf(
      label = c("a", "b", "b"),
      view = c("v1", "v1", "v2"),
      geometry = sf::st_sfc(make_sq(0, 0), make_sq(1, 1), make_sq(0, 0))
    )
    core <- data.frame(
      hemi = c(NA, NA),
      region = c("a", "b"),
      label = c("a", "b"),
      display = c("a", "b")
    )
    atlas <- ggseg_atlas(
      atlas = "op",
      type = "subcortical",
      palette = c(a = "#aaaaaa", b = "#bbbbbb"),
      core = core,
      data = ggseg_data_subcortical(geom = sf_geom, meshes = NULL)
    )
    r <- atlas_region_op(atlas, "a", "b", action = "union", into = "u")
    expect_identical(
      unique(atlas_data(r)$geom$view[atlas_data(r)$geom$label == "u"]),
      "v1"
    )
  })

  it("intersects per view, dropping views with only x", {
    sf_geom <- sf::st_sf(
      label = c("a", "b", "a"),
      view = c("v1", "v1", "v2"),
      geometry = sf::st_sfc(make_sq(0, 0), make_sq(1, 1), make_sq(0, 0))
    )
    core <- data.frame(
      hemi = c(NA, NA),
      region = c("a", "b"),
      label = c("a", "b"),
      display = c("a", "b")
    )
    atlas <- ggseg_atlas(
      atlas = "op",
      type = "subcortical",
      palette = c(a = "#aaaaaa", b = "#bbbbbb"),
      core = core,
      data = ggseg_data_subcortical(geom = sf_geom, meshes = NULL)
    )
    r <- atlas_region_op(atlas, "a", "b", action = "intersection", into = "ix")
    expect_identical(
      unique(atlas_data(r)$geom$view[atlas_data(r)$geom$label == "ix"]),
      "v1"
    )
  })
})


describe("atlas_context_remove edge cases", {
  make_sq <- function(x, y, s = 2) {
    sf::st_polygon(list(matrix(
      c(x, y, x + s, y, x + s, y + s, x, y + s, x, y),
      ncol = 2,
      byrow = TRUE
    )))
  }

  it("returns the atlas unchanged when there is no 2D geometry", {
    core <- data.frame(hemi = NA, region = "a", label = "a", names = "a")
    vertices <- data.frame(label = "a")
    vertices$vertices <- list(1L:3L)
    atlas <- ggseg_atlas(
      atlas = "t",
      type = "cortical",
      palette = c(a = "#aaaaaa"),
      core = core,
      data = ggseg_data_cortical(vertices = vertices)
    )
    expect_identical(atlas_context_remove(atlas), atlas)
  })

  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "drops contextual geometry rows whose label is not in core [",
        rep_name(polygons),
        "]"
      ),
      {
        spec <- list(
          ring_square("a", "v1", 0, 0, 2),
          ring_square("b", "v1", 3, 3, 2),
          ring_square("ctx", "v1", 6, 6, 2)
        )
        core <- data.frame(
          hemi = c(NA, NA, NA),
          region = c("a", "b", "c"),
          label = c("a", "b", "ctx"),
          display = c("a", "b", "c")
        )
        atlas <- ggseg_atlas(
          atlas = "t",
          type = "subcortical",
          palette = c(a = "#aaaaaa", b = "#bbbbbb", ctx = "#cccccc"),
          core = core,
          data = ggseg_data_subcortical(
            geom = rings_as_geom(spec, polygons),
            meshes = NULL
          )
        )
        contextual <- atlas_region_contextual(atlas, "c")
        expect_true("ctx" %in% atlas_data(contextual)$geom$label)
        expect_false("ctx" %in% atlas_core(contextual)$label)

        result <- atlas_context_remove(contextual)
        expect_false("ctx" %in% atlas_data(result)$geom$label)
        expect_setequal(
          unique(atlas_data(result)$geom$label),
          atlas_core(result)$label
        )
      }
    )
  }
})


describe("atlas_views on a polygon atlas", {
  it("returns view names from polygon geometry", {
    poly <- as_polygon_atlas(dk())
    expect_setequal(atlas_views(poly), atlas_views(dk()))
  })
})


describe("polygon-only view removal and keeping", {
  it("removes views and warns when all views removed", {
    poly <- as_polygon_atlas(dk())
    result <- atlas_view_remove(poly, "lateral")
    expect_null(atlas_data(result)$sf)
    expect_false("lateral" %in% atlas_views(result))
    expect_true("medial" %in% atlas_views(result))

    expect_warning(
      expect_warning(
        atlas_view_remove(poly, ".*", match = "pattern"),
        "All views removed",
        fixed = TRUE
      ),
      "no 2D geometry",
      fixed = TRUE
    )
  })

  it("warns when no views match on keep", {
    poly <- as_polygon_atlas(dk())
    expect_warning(
      expect_warning(
        atlas_view_keep(poly, "zzz_nope"),
        "matched no view in this atlas"
      ),
      "No views matched",
      fixed = TRUE
    )
  })
})


describe("atlas_region_contextual on a polygon atlas", {
  it("keeps brain_polygons geometry and reorders context behind core", {
    poly <- as_polygon_atlas(dk())
    region <- unique(atlas_core(dk())$region)[1]
    result <- atlas_region_contextual(poly, region)
    expect_null(atlas_data(result)$sf)
    expect_s3_class(atlas_data(result)$geom, "brain_polygons")
    expect_false(region %in% atlas_core(result)$region)
  })
})


describe("atlas_view_gather sf early returns", {
  make_sq <- function(x, y, s = 2) {
    sf::st_polygon(list(matrix(
      c(x, y, x + s, y, x + s, y + s, x, y + s, x, y),
      ncol = 2,
      byrow = TRUE
    )))
  }

  it("returns the atlas unchanged when sf data has zero rows", {
    sf_geom <- sf::st_sf(
      label = "a",
      view = "v1",
      geometry = sf::st_sfc(make_sq(0, 0))
    )
    core <- data.frame(hemi = NA, region = "a", label = "a", names = "a")
    atlas <- ggseg_atlas(
      atlas = "x",
      type = "subcortical",
      palette = c(a = "#aaaaaa"),
      core = core,
      data = ggseg_data_subcortical(geom = sf_geom, meshes = NULL)
    )
    atlas@data$geom <- atlas_data(atlas)$geom[0, , drop = FALSE]
    expect_identical(atlas_view_gather(atlas), atlas)
  })

  it("casts a mixed-geometry sfc to multipolygon before packing", {
    geom <- sf::st_sfc(
      make_sq(0, 0),
      sf::st_multipolygon(list(list(matrix(
        c(2, 2, 3, 2, 3, 3, 2, 2),
        ncol = 2,
        byrow = TRUE
      ))))
    )
    expect_s3_class(geom, "sfc_GEOMETRY")
    sf_geom <- sf::st_sf(
      label = c("a", "b"),
      view = c("v1", "v2"),
      geometry = geom
    )
    core <- data.frame(
      hemi = c(NA, NA),
      region = c("a", "b"),
      label = c("a", "b"),
      display = c("a", "b")
    )
    atlas <- ggseg_atlas(
      atlas = "x",
      type = "subcortical",
      palette = c(a = "#aaaaaa", b = "#bbbbbb"),
      core = core,
      data = ggseg_data_subcortical(geom = sf_geom, meshes = NULL)
    )
    result <- atlas_view_gather(atlas)
    expect_s3_class(atlas_data(result)$geom, "sf")
  })
})


describe("reposition_views early returns", {
  it("returns the input when it is neither sf nor data.frame", {
    expect_identical(reposition_views(1L:5L), 1L:5L)
  })

  it("returns the input when it has zero rows", {
    empty <- data.frame(label = character(0), view = character(0))
    expect_identical(reposition_views(empty), empty)
  })
})


describe("rebuild_data_with_geom on a cerebellar atlas", {
  it("preserves vertices and meshes after region removal", {
    result <- atlas_region_remove(suit(), "I_IV")
    expect_s3_class(atlas_data(result), "ggseg_data_cerebellar")
    expect_false("I_IV" %in% atlas_core(result)$region)
    expect_false(is.null(atlas_data(result)$vertices))
    expect_false(is.null(atlas_data(result)$meshes))
  })
})


describe("prune_region_poly removing all geometry", {
  it("warns when all region geometries are removed", {
    poly <- as_polygon_atlas(dk())
    expect_warning(
      expect_warning(
        atlas_prune_region(poly, ".*", match_on = "label"),
        "All region geometries removed",
        fixed = TRUE
      ),
      "no 2D geometry",
      fixed = TRUE
    )
  })
})


describe("view_reorder_poly with no matching views", {
  it("warns once and still returns a polygon atlas", {
    poly <- as_polygon_atlas(dk())
    expect_warning(
      result <- atlas_view_reorder(poly, "zzz_nope"),
      "names no view in this atlas"
    )
    expect_null(atlas_data(result)$sf)
    expect_s3_class(atlas_geom(result), "brain_polygons")
  })

  it("warns and returns unchanged once every view is gone, like the sf path", {
    poly <- suppressWarnings(
      atlas_view_remove(as_polygon_atlas(dk()), views = atlas_views(dk()))
    )
    expect_null(atlas_geom(poly))
    expect_warning(
      result <- atlas_view_reorder(poly, "lateral"),
      "no 2D geometry"
    )
    expect_identical(result, poly)
  })
})


describe("view_reorder_group_order across atlas types", {
  it("returns the order unchanged for a non-cortical sf atlas", {
    atlas <- as_sf_atlas(aseg())
    views <- atlas_views(atlas)
    result <- atlas_view_reorder(atlas, views[2])
    expect_s3_class(atlas_data(result), "ggseg_data_subcortical")
    expect_identical(unique(atlas_data(result)$geom$view)[1], views[2])
  })

  it("expands a partial order into hemi groups for a cortical sf atlas", {
    result <- atlas_view_reorder(as_sf_atlas(dk()), "lateral")
    expect_identical(unique(atlas_data(result)$geom$view)[1], "lateral")
  })
})

describe("draw_context_first()", {
  it("returns the geometry unchanged when it is NULL or empty", {
    expect_null(draw_context_first(NULL, core_of(character(0))))
    poly <- atlas_polygons(as_polygon_atlas(dk()))
    empty <- poly[0, , drop = FALSE]
    expect_identical(nrow(draw_context_first(empty, core_of("lh_x"))), 0L)
  })

  it("restores the brain_polygons class after reordering", {
    poly <- atlas_polygons(as_polygon_atlas(dk()))
    out <- draw_context_first(poly, core_of(poly$label[1:2]))
    expect_s3_class(out, "brain_polygons")
  })

  it("restores the class when a plain-data.frame backing drops it", {
    plain <- structure(
      data.frame(label = c("a", "b"), x = c(0, 1)),
      class = c("brain_polygons", "data.frame")
    )
    out <- draw_context_first(plain, core_of("a"))
    expect_s3_class(out, "brain_polygons")
  })
})

describe("atlas_region_op() difference with no second operand", {
  it("returns the first operand's geometry when y matches nothing", {
    region <- unique(atlas_core(dk())$region)[1]
    res <- atlas_region_op(
      dk(),
      x = region,
      y = "zzz_no_such_region",
      action = "difference",
      into = "op_result",
      match_on = "region"
    )
    expect_s3_class(res, "ggseg_atlas")
    expect_true("op_result" %in% atlas_sf(res)$label)
  })
})

describe("rebuild_data_with_geom() cerebellar vertices-only branch", {
  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "rebuilds a cerebellar atlas that has vertices but no meshes [",
        rep_name(polygons),
        "]"
      ),
      {
        spec <- list(
          ring("left_lobule", "lateral", c(0, 0, 1, 0, 1, 1, 0, 0)),
          ring("right_lobule", "lateral", c(2, 0, 3, 0, 3, 1, 2, 0))
        )
        core <- data.frame(
          hemi = c("left", "right"),
          region = c("lobule", "lobule"),
          label = c("left_lobule", "right_lobule"),
          display = c("lobule", "lobule")
        )
        vertices <- data.frame(label = c("left_lobule", "right_lobule"))
        vertices$vertices <- list(1:3, 4:6)

        cb <- ggseg_atlas(
          atlas = "mini_cb",
          type = "cerebellar",
          core = core,
          data = ggseg_data_cerebellar(
            geom = rings_as_geom(spec, polygons),
            vertices = vertices
          )
        )

        res <- atlas_region_remove(cb, "left", match_on = "label")
        expect_s3_class(atlas_data(res), "ggseg_data_cerebellar")
        expect_null(atlas_data(res)$meshes)
        expect_false("left_lobule" %in% atlas_labels(res))
      }
    )
  }
})


describe("atlas_prune_small(scope = 'piece')", {
  # One region drawn as a big square plus a detached speck, in one view.
  speck_atlas <- function() {
    sq <- function(x0, y0, w) {
      list(cbind(
        c(x0, x0 + w, x0 + w, x0, x0),
        c(y0, y0, y0 + w, y0 + w, y0)
      ))
    }
    geom <- sf::st_sf(
      label = "a",
      view = "axial",
      geometry = sf::st_sfc(sf::st_multipolygon(list(
        sq(0, 0, 20),
        sq(100, 100, 2)
      )))
    )
    ggseg.formats::ggseg_atlas(
      atlas = "t",
      type = "subcortical",
      core = data.frame(
        hemi = "midline",
        region = "a",
        label = "a",
        display = "a",
        stringsAsFactors = FALSE
      ),
      data = ggseg.formats::ggseg_data_subcortical(geom = geom)
    )
  }
  total_area <- function(x) {
    sum(as.numeric(sf::st_area(atlas_geom(as_sf_atlas(x)))))
  }

  it("drops the speck and keeps the main piece", {
    result <- atlas_prune_small(speck_atlas(), 10, scope = "piece")
    # 20x20 kept, 2x2 speck dropped
    expect_identical(total_area(result), 400)
  })

  it("keeps the region present rather than removing it wholesale", {
    result <- atlas_prune_small(speck_atlas(), 10, scope = "piece")
    expect_identical(nrow(atlas_core(result)), 1L)
    expect_true("a" %in% atlas_labels(result))
  })

  it("never removes a region's largest piece, even below min_area", {
    # min_area far above everything: the biggest piece must still survive.
    result <- atlas_prune_small(speck_atlas(), 1e6, scope = "piece")
    expect_identical(total_area(result), 400)
  })

  it("leaves geometry untouched when nothing is small enough", {
    result <- atlas_prune_small(speck_atlas(), 1, scope = "piece")
    expect_identical(total_area(result), 404)
  })

  it("defaults to region scope", {
    expect_identical(
      atlas_prune_small(speck_atlas(), 10),
      atlas_prune_small(speck_atlas(), 10, scope = "region")
    )
  })
})


describe("how the prune verbs read `views`", {
  # The scope used to be pasted into a regex.
  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "a name inside another name scopes to its own view only [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_multiview_atlas(
          polygons = polygons,
          views = c("axial", "axial_2", "sagittal")
        )
        expect_identical(atlas_views_empty(atlas), character(0))

        expect_message(
          scoped <- atlas_prune_small(atlas, min_area = Inf, views = "axial"),
          "Removed"
        )
        expect_identical(atlas_views_empty(scoped), "axial")
      }
    )
  }

  it("scopes by pattern when asked", {
    atlas <- make_multiview_atlas(views = c("axial", "axial_2", "sagittal"))

    expect_message(
      scoped <- atlas_prune_small(
        atlas,
        min_area = Inf,
        views = "axial",
        match = "pattern"
      ),
      "Removed"
    )
    expect_setequal(atlas_views_empty(scoped), c("axial", "axial_2"))
  })

  it("warns on a scope that names no view, and prunes nothing", {
    atlas <- make_multiview_atlas()

    expect_warning(
      unscoped <- atlas_prune_region(atlas, ".", views = "no_such_view"),
      "matched no view"
    )
    expect_identical(atlas_views(unscoped), atlas_views(atlas))
    expect_identical(atlas_views_empty(unscoped), character(0))
  })

  it("reads \"a|b\" and c(\"a\", \"b\") as the same scope", {
    atlas <- make_multiview_atlas()

    # pattern = "." takes the context outlines too.
    joined <- atlas_prune_region(atlas, ".", views = "axial_1|sagittal")
    vectored <- atlas_prune_region(atlas, ".", views = c("axial_1", "sagittal"))
    expect_identical(atlas_views(joined), atlas_views(vectored))
    expect_setequal(
      setdiff(atlas_views(atlas), atlas_views(joined)),
      c("axial_1", "sagittal")
    )
  })

  it("leaves every view in scope when `views` is NULL", {
    atlas <- make_multiview_atlas()

    pruned <- atlas_prune_region(atlas, "^lh_frontal$", match_on = "label")
    expect_true("lh_frontal" %in% atlas_undrawn(pruned))
  })

  it("rejects a match mode it does not have", {
    atlas <- make_multiview_atlas()
    expect_error(
      atlas_prune_region(atlas, ".", views = "axial_1", match = "fuzzy")
    )
    expect_error(
      atlas_prune_small(atlas, min_area = 2, views = "axial_1", match = "fuzzy")
    )
  })
})


describe("how the view verbs read `views`", {
  # Exact by default: a view name can sit inside another.
  for (polygons in c(FALSE, TRUE)) {
    it(
      paste0(
        "a name inside another name takes only its own view [",
        rep_name(polygons),
        "]"
      ),
      {
        atlas <- make_multiview_atlas(
          polygons = polygons,
          views = c("axial", "axial_2", "sagittal")
        )

        kept <- atlas_view_keep(atlas, "axial")
        expect_identical(atlas_views(kept), "axial")

        dropped <- atlas_view_remove(atlas, "axial")
        expect_setequal(atlas_views(dropped), c("axial_2", "sagittal"))
      }
    )
  }

  it("match = \"pattern\" opts back into substring matching", {
    atlas <- make_multiview_atlas(views = c("axial", "axial_2", "sagittal"))
    kept <- atlas_view_keep(atlas, "axial", match = "pattern")
    expect_setequal(atlas_views(kept), c("axial", "axial_2"))
  })

  it("treats a regex metacharacter as an ordinary character", {
    atlas <- make_multiview_atlas()
    expect_warning(
      expect_warning(
        atlas_view_keep(atlas, "axial_."),
        "axial_\\."
      ),
      "No views matched"
    )
  })

  it("reads \"a|b\" and c(\"a\", \"b\") as the same request", {
    atlas <- make_multiview_atlas()
    joined <- atlas_view_keep(atlas, "axial_1|sagittal")
    vectored <- atlas_view_keep(atlas, c("axial_1", "sagittal"))
    expect_identical(atlas_views(joined), atlas_views(vectored))
    expect_setequal(atlas_views(joined), c("axial_1", "sagittal"))
  })

  it("ignores the case of a requested name", {
    atlas <- make_multiview_atlas()
    expect_no_warning(kept <- atlas_view_keep(atlas, "AXIAL_1"))
    expect_identical(atlas_views(kept), "axial_1")
  })

  it("rejects a match mode it does not have", {
    atlas <- make_multiview_atlas()
    expect_error(atlas_view_keep(atlas, "axial_1", match = "fuzzy"))
    expect_error(atlas_view_remove(atlas, "axial_1", match = "fuzzy"))
  })
})


describe("the view verbs on a view that does not exist", {
  it("names the half of an alternation that matched nothing", {
    expect_warning(
      expect_warning(
        atlas_view_keep(aseg(), "coronal_3|axial_3"),
        "coronal_3"
      ),
      "No views matched"
    )
  })

  it("names an unmatched element of a vector request", {
    # View names are read off the atlas, not written out.
    real <- atlas_views(aseg())[[1]]
    expect_warning(
      atlas_view_remove(aseg(), c(real, "no_such_view")),
      "no_such_view"
    )
  })

  it("stays silent when every element matches", {
    real <- atlas_views(aseg())[1:2]
    expect_no_warning(atlas_view_keep(aseg(), paste(real, collapse = "|")))
    expect_no_warning(atlas_view_remove(aseg(), real))
  })

  it("reports the atlas's actual views alongside the bad one", {
    expect_warning(
      atlas_view_reorder(aseg(), c("coronal_3", "sagittal")),
      "coronal_2"
    )
  })

  it("stays silent on a geometry-less atlas rather than blaming the views", {
    atlas <- ggseg_atlas(
      atlas = "test",
      type = "cortical",
      core = data.frame(
        hemi = "left",
        region = "frontal",
        label = "lh_frontal",
        display = "frontal"
      ),
      data = ggseg_data_cortical(
        vertices = local({
          v <- data.frame(label = "lh_frontal")
          v$vertices <- list(1L:3L)
          v
        })
      )
    )
    expect_warning(atlas_view_keep(atlas, "zzz"), "no 2D geometry")
  })
})


describe("atlas_prune_small() piece guard", {
  it("drops a speck in one view when the region is drawn in another", {
    # The guard exists so no region disappears.
    atlas <- aseg()
    before <- atlas_sf(atlas)
    label <- before$label[before$label %in% atlas_core(atlas)$label][1]
    views <- unique(before$view[before$label == label])
    skip_if(length(views) < 2, "needs a region drawn in two views")

    biggest <- max(as.numeric(sf::st_area(
      before$geometry[before$label == label]
    )))
    cleaned <- atlas_prune_small(
      atlas,
      min_area = biggest * 0.9,
      scope = "piece"
    )
    kept <- atlas_sf(cleaned)

    expect_true(label %in% kept$label)
    expect_lte(length(unique(kept$view[kept$label == label])), length(views))
  })
})


describe("atlas_prune_region() pattern guard", {
  it("warns instead of silently doing nothing when nothing matches", {
    expect_warning(
      result <- atlas_prune_region(dk(), "lh_nosuchlabel", match_on = "label"),
      "No regions matched"
    )
    expect_identical(result, dk())
  })

  # Atlas labels carry regex metacharacters.
  it("warns on a label whose metacharacters match nothing", {
    expect_warning(
      atlas_prune_region(dk(), "lh_V5-MT+_L", match_on = "label"),
      "No regions matched"
    )
  })

  it("aborts on a pattern the engine cannot compile", {
    expect_error(
      atlas_prune_region(dk(), "lh_area(1_L", match_on = "label"),
      "not a valid regular expression"
    )
  })

  it("stays silent for a pattern that matches outside the scoped views", {
    label <- atlas_core(dk())$label[[1]]
    views <- atlas_views(dk())

    expect_no_warning(
      atlas_prune_region(
        dk(),
        labels_to_pattern(label),
        match_on = "label",
        views = views[[1]]
      )
    )
  })
})


describe("atlas_prune_weak() and the no-match guard", {
  # The guard is scoped to the atlas, not the views being pruned.
  it("does not warn about unmatched regions on a real atlas", {
    expect_no_warning(suppressMessages(atlas_prune_weak(dk())))
  })
})

describe("the pattern guard across the region verbs", {
  # Only atlas_prune_region() had the guard at first.
  verbs <- list(
    atlas_region_remove = function(a, p) atlas_region_remove(a, p),
    atlas_region_keep = function(a, p) atlas_region_keep(a, p),
    atlas_region_contextual = function(a, p) atlas_region_contextual(a, p),
    atlas_region_rename = function(a, p) atlas_region_rename(a, p, "x"),
    atlas_prune_region = function(a, p) atlas_prune_region(a, p)
  )

  for (verb in names(verbs)) {
    it(paste0(verb, "() names the bad pattern instead of the engine error"), {
      expect_error(
        verbs[[verb]](dk(), "lh_area(1_L"),
        "not a valid regular expression"
      )
    })
  }
})


# ignore.case across the region verbs ----

describe("ignore.case on the pattern-driven region verbs", {
  it("atlas_region_remove() removes only the exact-case label", {
    atlas <- make_case_atlas()

    expect_identical(
      atlas_labels(atlas_region_remove(atlas, "^lh_area_1$")),
      "lh_other"
    )
    expect_identical(
      atlas_labels(
        atlas_region_remove(atlas, "^lh_area_1$", ignore.case = FALSE)
      ),
      c("lh_Area_1", "lh_other")
    )
  })

  for (polygons in c(TRUE, FALSE)) {
    it(
      paste0(
        "atlas_region_remove() keeps the other case's geometry (",
        if (polygons) "polygons" else "sf",
        ")"
      ),
      {
        kept <- atlas_region_remove(
          make_case_atlas(polygons = polygons),
          "^lh_area_1$",
          ignore.case = FALSE
        )
        geom_labels <- case_geom_labels(kept)

        expect_true("lh_Area_1" %in% geom_labels)
        expect_false("lh_area_1" %in% geom_labels)
      }
    )
  }

  it("atlas_region_remove() reports a context label it cannot match", {
    # The guard consults the geometry labels, which core does not carry.
    atlas <- make_case_atlas()

    expect_warning(
      unchanged <- atlas_region_remove(atlas, "^cortex$", ignore.case = FALSE),
      "No regions matched"
    )
    expect_identical(unchanged, atlas)
    expect_false(
      "Cortex" %in% case_geom_labels(atlas_region_remove(atlas, "^cortex$"))
    )
  })

  it("atlas_region_remove() reports a core label it cannot match", {
    # And the core column, for a pattern only the other case would hit.
    atlas <- make_case_atlas()

    expect_warning(
      unchanged <- atlas_region_remove(
        atlas,
        "^LH_AREA_1$",
        ignore.case = FALSE
      ),
      "No regions matched"
    )
    expect_identical(unchanged, atlas)
    expect_identical(
      atlas_labels(atlas_region_remove(atlas, "^LH_AREA_1$")),
      "lh_other"
    )
  })

  it("atlas_region_keep() keeps only the exact-case label", {
    atlas <- make_case_atlas()

    expect_setequal(
      atlas_labels(atlas_region_keep(atlas, "^lh_area_1$")),
      c("lh_Area_1", "lh_area_1")
    )
    expect_identical(
      atlas_labels(
        atlas_region_keep(atlas, "^lh_area_1$", ignore.case = FALSE)
      ),
      "lh_area_1"
    )
  })

  it("atlas_region_rename() renames only the exact-case region", {
    atlas <- make_case_atlas()

    expect_identical(
      atlas_core(
        atlas_region_rename(atlas, "^area_1$", "renamed", match_on = "region")
      )$region,
      c("renamed", "renamed", "Other_other")
    )
    expect_identical(
      atlas_core(
        atlas_region_rename(
          atlas,
          "^area_1$",
          "renamed",
          match_on = "region",
          ignore.case = FALSE
        )
      )$region,
      c("Area_1", "renamed", "Other_other")
    )
  })

  it("atlas_region_rename() selects rows by the exact case", {
    # A function replacement rewrites whatever rows were selected.
    atlas <- make_case_atlas()

    expect_identical(
      atlas_core(
        atlas_region_rename(
          atlas,
          "^area_1$",
          toupper,
          match_on = "region",
          ignore.case = FALSE
        )
      )$region,
      c("Area_1", "AREA_1", "Other_other")
    )
  })

  it("atlas_region_rename() substitutes in the exact case", {
    # `Other_other` holds the pattern in both cases, which is what tells the
    # substitution's `ignore.case` from the row selection's.
    atlas <- make_case_atlas()

    expect_identical(
      atlas_core(
        atlas_region_rename(
          atlas,
          "other",
          "X",
          match_on = "region",
          ignore.case = FALSE
        )
      )$region,
      c("Area_1", "area_1", "Other_X")
    )
  })

  it("atlas_prune_region() prunes only the exact-case label", {
    atlas <- make_case_atlas()
    drawn_in <- function(x, view) {
      flat <- polygons_unnest(atlas_polygons(x))
      sort(unique(flat$label[flat$view == view]))
    }

    both <- atlas_prune_region(atlas, "^lh_area_1$", views = "axial_1")
    one <- atlas_prune_region(
      atlas,
      "^lh_area_1$",
      views = "axial_1",
      ignore.case = FALSE
    )

    expect_identical(drawn_in(both, "axial_1"), c("Cortex", "lh_other"))
    expect_identical(
      drawn_in(one, "axial_1"),
      c("Cortex", "lh_Area_1", "lh_other")
    )
  })

  it("atlas_prune_region() prunes only the exact-case label on sf", {
    atlas <- make_case_atlas(polygons = FALSE)
    drawn_in <- function(x, view) {
      geom <- atlas_geom(x)
      sort(unique(geom$label[geom$view == view]))
    }

    both <- atlas_prune_region(atlas, "^lh_area_1$", views = "axial_1")
    one <- atlas_prune_region(
      atlas,
      "^lh_area_1$",
      views = "axial_1",
      ignore.case = FALSE
    )

    expect_identical(drawn_in(both, "axial_1"), c("Cortex", "lh_other"))
    expect_identical(
      drawn_in(one, "axial_1"),
      c("Cortex", "lh_Area_1", "lh_other")
    )
  })

  for (polygons in c(TRUE, FALSE)) {
    it(
      paste0(
        "atlas_prune_region() prunes only the exact-case region (",
        if (polygons) "polygons" else "sf",
        ")"
      ),
      {
        atlas <- make_case_atlas(polygons = polygons)
        drawn_in <- function(x, view) {
          geom <- atlas_geom(x)
          flat <- if (polygons) polygons_unnest(geom) else geom
          sort(unique(flat$label[flat$view == view]))
        }

        both <- atlas_prune_region(
          atlas,
          "^area_1$",
          match_on = "region",
          views = "axial_1"
        )
        one <- atlas_prune_region(
          atlas,
          "^area_1$",
          match_on = "region",
          views = "axial_1",
          ignore.case = FALSE
        )

        expect_identical(drawn_in(both, "axial_1"), c("Cortex", "lh_other"))
        expect_identical(
          drawn_in(one, "axial_1"),
          c("Cortex", "lh_Area_1", "lh_other")
        )
      }
    )
  }

  it("defaults to TRUE on every verb that takes it", {
    verbs <- c(
      "atlas_region_remove",
      "atlas_region_keep",
      "atlas_region_rename",
      "atlas_region_contextual",
      "atlas_prune_region"
    )
    defaults <- vapply(
      verbs,
      function(f) formals(get(f))[["ignore.case"]],
      logical(1)
    )

    expect_true(all(defaults))
  })
})


describe("apply_prune_weak() call volume", {
  # The loop used to re-pack every view, label by label.
  it("calls atlas_prune_region() once per view and batch, not per label", {
    view_names <- c("v1", "v2", "v3")
    keep <- matrix(
      FALSE,
      nrow = 600,
      ncol = 3,
      dimnames = list(paste0("lh_r", seq_len(600)), view_names)
    )
    keep[, "v1"] <- TRUE
    keep[1, "v2"] <- TRUE
    keep[2, "v3"] <- TRUE

    seen <- new.env(parent = emptyenv())
    seen$calls <- 0L
    local_mocked_bindings(
      atlas_prune_region = function(atlas, ...) {
        seen$calls <- seen$calls + 1L
        atlas
      }
    )
    apply_prune_weak("atlas", keep, view_names)

    # v1 drops nothing; v2 and v3 drop 599 labels each, two batches apiece.
    expect_identical(seen$calls, 4L)
  })
})


describe("view patterns are validated like region patterns", {
  it("names the argument and the way out, not the TRE internals", {
    # A region verb has always aborted cleanly here; a view verb let the bare
    # "invalid regular expression 'axial_['" through, naming neither `views`
    # nor `match` and reading like an internal fault rather than a typo.
    expect_error(
      atlas_view_keep(aseg(), "axial_[", match = "pattern"),
      "`views` is not a valid regular expression"
    )
    expect_error(
      atlas_view_keep(aseg(), "axial_[", match = "pattern"),
      "match = \"exact\""
    )
  })

  it("reports the term the caller wrote, not the joined alternation", {
    expect_error(
      atlas_view_keep(aseg(), c("axial", "coronal_("), match = "pattern"),
      "coronal_\\("
    )
  })

  it("leaves exact matching alone, where a bracket is just a name", {
    # Nothing compiles the string, so it is simply a view that does not exist.
    expect_warning(
      expect_warning(
        atlas_view_keep(aseg(), "axial_["),
        "matched no view"
      ),
      "No views matched"
    )
  })

  it("still takes a real regular expression", {
    views <- atlas_views(aseg())
    axial <- grep("axial", views, value = TRUE, fixed = TRUE)
    # Without these the subset assertion below passes on two empty sets.
    expect_gt(length(axial), 0L)
    expect_lt(length(axial), length(views))

    expect_setequal(
      atlas_views(atlas_view_keep(aseg(), ".*", match = "pattern")),
      views
    )
    expect_setequal(
      atlas_views(atlas_view_keep(aseg(), "axial", match = "pattern")),
      axial
    )
  })
})


describe("a verb removes only what its pattern resolved to", {
  it("leaves geometry alone when match_on = 'region' matches nothing", {
    # The pattern was read against geometry labels as well as against the
    # column asked for, so "^lh_" deleted every left-hemisphere geometry
    # while core kept all 70 rows and the atlas still validated.
    before <- dk()
    after <- suppressMessages(suppressWarnings(
      atlas_region_remove(before, "^lh_", match_on = "region")
    ))

    expect_identical(nrow(atlas_core(after)), nrow(atlas_core(before)))
    expect_identical(nrow(atlas_geom(after)), nrow(atlas_geom(before)))
    expect_length(atlas_undrawn(after), 0L)
  })

  it("removes both sides of a shared region, and nothing else", {
    after <- suppressMessages(suppressWarnings(
      atlas_region_remove(dk(), "^bankssts$", match_on = "region")
    ))

    expect_false(any(grepl("bankssts", atlas_labels(after), fixed = TRUE)))
    expect_identical(nrow(atlas_core(after)), nrow(atlas_core(dk())) - 2L)
    expect_length(atlas_undrawn(after), 0L)
  })
})


describe("atlas_prune_small scoping", {
  # `pattern` and `exclude` were resolved and then forwarded only under
  # `scope = "piece"`, so at the default scope they changed nothing and the
  # geometry the user scoped out was pruned anyway.
  it("honours exclude at the default scope", {
    full <- suppressMessages(atlas_prune_small(dk(), min_area = 1000))
    kept <- suppressMessages(
      atlas_prune_small(dk(), min_area = 1000, exclude = "^lh_")
    )

    expect_false(identical(atlas_geom(full), atlas_geom(kept)))
    left <- function(a) {
      sum(grepl("^lh_", unique(polygons_unnest(atlas_polygons(a))$label)))
    }
    expect_identical(left(kept), left(dk()))
  })

  it("honours pattern at the default scope", {
    scoped <- suppressMessages(
      atlas_prune_small(dk(), min_area = 1000, pattern = "^lh_")
    )
    right <- function(a) {
      sum(grepl("^rh_", unique(polygons_unnest(atlas_polygons(a))$label)))
    }
    expect_identical(right(scoped), right(dk()))
  })

  it("takes a selector function for pattern", {
    scoped <- suppressMessages(
      atlas_prune_small(dk(), min_area = 1000, pattern = context())
    )
    expect_identical(atlas_labels(scoped), atlas_labels(dk()))
  })

  it("refuses pattern and exclude together", {
    expect_no_warning(
      expect_error(
        atlas_prune_small(dk(), min_area = 1, pattern = "a", exclude = "b"),
        "only one of"
      )
    )
  })
})


describe("atlas_prune_small(labels) (deprecated)", {
  it("blames the caller, not the package", {
    caught <- new.env(parent = emptyenv())
    caught$msg <- character()
    suppressMessages(withCallingHandlers(
      atlas_prune_small(dk(), min_area = 1000, labels = "^lh_"),
      lifecycle_warning_deprecated = function(w) {
        caught$msg <- c(caught$msg, rlang::cnd_message(w, inherit = TRUE))
        invokeRestart("muffleWarning")
      }
    ))

    expect_length(caught$msg, 1L)
    expect_false(grepl("report the issue", caught$msg, fixed = TRUE))
  })

  it("warns and behaves as pattern", {
    expect_warning(
      old <- suppressMessages(
        atlas_prune_small(dk(), min_area = 1000, labels = "^lh_")
      ),
      class = "lifecycle_warning_deprecated"
    )
    new <- suppressMessages(
      atlas_prune_small(dk(), min_area = 1000, pattern = "^lh_")
    )
    expect_identical(atlas_geom(old), atlas_geom(new))
  })

  it("still accepts a selector function", {
    expect_warning(
      old <- suppressMessages(
        atlas_prune_small(dk(), min_area = 1000, labels = context())
      ),
      class = "lifecycle_warning_deprecated"
    )
    expect_identical(atlas_labels(old), atlas_labels(dk()))
  })

  it("refuses both names at once", {
    expect_no_warning(
      expect_error(
        atlas_prune_small(dk(), min_area = 1, pattern = "a", labels = "b"),
        "not both"
      )
    )
  })

  it("treats an explicit NULL as not supplied", {
    expect_no_warning(
      pruned <- suppressMessages(
        atlas_prune_small(dk(), min_area = 1e6, labels = NULL)
      ),
      class = "lifecycle_warning_deprecated"
    )
    expect_identical(
      atlas_geom(pruned),
      atlas_geom(suppressMessages(atlas_prune_small(dk(), min_area = 1e6)))
    )
  })

  it("accepts pattern alongside an explicit NULL labels", {
    expect_no_warning(
      scoped <- suppressMessages(
        atlas_prune_small(
          dk(),
          min_area = 1e6,
          pattern = "^lh_",
          labels = NULL
        )
      ),
      class = "lifecycle_warning_deprecated"
    )
    expect_identical(
      atlas_geom(scoped),
      atlas_geom(suppressMessages(
        atlas_prune_small(dk(), min_area = 1e6, pattern = "^lh_")
      ))
    )
  })
})


describe("atlas_view_remove_small() (deprecated)", {
  it("names itself, not atlas_prune_small(), in the labels warning", {
    caught <- new.env(parent = emptyenv())
    caught$seen <- character()
    suppressMessages(withCallingHandlers(
      atlas_view_remove_small(dk(), min_area = 1000, labels = "^lh_"),
      lifecycle_warning_deprecated = function(w) {
        caught$seen <- c(caught$seen, conditionMessage(w))
        invokeRestart("muffleWarning")
      }
    ))

    renamed <- grep(
      "`labels` argument",
      caught$seen,
      value = TRUE,
      fixed = TRUE
    )
    expect_length(renamed, 1L)
    expect_match(renamed, "atlas_view_remove_small", fixed = TRUE)
    expect_false(grepl("atlas_prune_small", renamed, fixed = TRUE))
  })

  it("behaves as atlas_prune_small(pattern)", {
    old <- suppressWarnings(suppressMessages(
      atlas_view_remove_small(dk(), min_area = 1000, labels = "^lh_")
    ))
    new <- suppressMessages(
      atlas_prune_small(dk(), min_area = 1000, pattern = "^lh_")
    )
    expect_identical(atlas_geom(old), atlas_geom(new))
  })
})


describe("atlas_region_semantics() and a region with no side", {
  it("does not call a per-hemisphere atlas shared because one row is NA", {
    # `hemi == side` is NA for a sideless region, so both sides picked up
    # NA_character_ and intersect() reported them as a shared region.
    core <- atlas_core(dk())
    core$region <- core$label
    core$hemi[1] <- NA_character_
    atlas <- suppressMessages(set_atlas_core(dk(), core))

    expect_identical(atlas_region_semantics(atlas), "per-hemisphere")
  })
})


describe("region verbs and the 2D geometry they leave behind", {
  geom_labels <- function(x) unique(atlas_polygons(x)$label)

  it("a cortical keep demotes the unkept parcels rather than deleting them", {
    kept <- atlas_region_keep(dk(), "superiorfrontal")

    expect_gt(length(atlas_labels(kept)), 0L)
    expect_setequal(geom_labels(kept), geom_labels(dk()))
    expect_setequal(
      atlas_context(kept),
      setdiff(geom_labels(dk()), atlas_labels(kept))
    )
    expect_setequal(names(atlas_palette(kept)), atlas_labels(kept))
    expect_setequal(unique(atlas_vertices(kept)$label), atlas_labels(kept))
  })

  it("a flatmap keep leaves the unfolded sheet whole", {
    kept <- atlas_region_keep(suit(), atlas_labels(suit())[1])

    expect_gt(length(atlas_labels(kept)), 0L)
    expect_setequal(geom_labels(kept), geom_labels(suit()))
    expect_setequal(names(atlas_palette(kept)), atlas_labels(kept))
  })

  it("a subcortical keep leaves the kept structures and the backdrop", {
    kept <- atlas_region_keep(aseg(), "hippocampus")

    expect_gt(length(atlas_labels(kept)), 0L)
    expect_setequal(
      geom_labels(kept),
      c(atlas_labels(kept), atlas_context(aseg()))
    )
    expect_setequal(names(atlas_palette(kept)), atlas_labels(kept))
    expect_setequal(unique(atlas_meshes(kept)$label), atlas_labels(kept))
  })

  it("a tract keep leaves the kept tracts and the backdrop", {
    kept <- atlas_region_keep(tracula(), "cst", match_on = "label")

    expect_gt(length(atlas_labels(kept)), 0L)
    expect_setequal(
      geom_labels(kept),
      c(atlas_labels(kept), atlas_context(tracula()))
    )
    expect_setequal(names(atlas_palette(kept)), atlas_labels(kept))
    expect_setequal(unique(atlas_centerlines(kept)$label), atlas_labels(kept))
  })

  it("a remove takes the region's geometry with it, whatever the type", {
    for (dropped in list(
      list(atlas = dk(), pattern = "superiorfrontal"),
      list(atlas = aseg(), pattern = "hippocampus"),
      list(atlas = tracula(), pattern = "cst")
    )) {
      left <- atlas_region_remove(dropped$atlas, dropped$pattern)

      expect_gt(length(atlas_labels(left)), 0L)
      expect_setequal(
        geom_labels(left),
        c(atlas_labels(left), atlas_context(dropped$atlas))
      )
      expect_setequal(names(atlas_palette(left)), atlas_labels(left))
    }
  })
})


describe("hippocampal region ops preserve vertices", {
  it("atlas_region_remove keeps the hippocampal type and the other label", {
    hip <- hippocampal_atlas_fixture(polygons = TRUE)
    result <- atlas_region_remove(hip, "right_CA1", match_on = "label")

    expect_identical(atlas_type(result), "hippocampal")
    expect_s3_class(atlas_data(result), "ggseg_data_hippocampal")
    expect_identical(atlas_data(result)$vertices$label, "left_CA1")
  })
})


describe("a flatmap keep leaves the sheet whole", {
  # Built from the constructor, not from the bundled atlas: a stored atlas
  # carries its own frozen class, so a sysdata fixture stays green even if
  # the type stops being parented to flatmap_atlas.
  it("keeps every region's geometry on a hippocampal atlas", {
    hip <- hippocampal_atlas_fixture(polygons = TRUE)
    kept <- atlas_region_keep(hip, "left_CA1", match_on = "label")

    expect_identical(atlas_labels(kept), "left_CA1")
    expect_setequal(
      unique(atlas_polygons(kept)$label),
      unique(atlas_polygons(hip)$label)
    )
    expect_setequal(atlas_context(kept), "right_CA1")
  })

  it("keeps it whole for an atlas stored before the class existed", {
    stored <- hippocampal_atlas_fixture(polygons = TRUE)
    class(stored) <- setdiff(
      class(stored),
      c("flatmap_atlas", "ggseg.formats::flatmap_atlas")
    )

    kept <- atlas_region_keep(stored, "left_CA1", match_on = "label")

    expect_setequal(
      unique(atlas_polygons(kept)$label),
      c("left_CA1", "right_CA1")
    )
  })
})
