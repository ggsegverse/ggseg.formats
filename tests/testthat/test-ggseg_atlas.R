make_poly <- function(coords) {
  sf::st_polygon(list(matrix(coords, ncol = 2, byrow = TRUE)))
}

describe("ggseg_atlas class", {
  it("dk is a ggseg_atlas", {
    expect_true(is_ggseg_atlas(dk()))
    expect_s3_class(dk(), "ggseg_atlas")
  })

  it("as_ggseg_atlas round-trips", {
    result <- as_ggseg_atlas(dk())
    expect_s3_class(result, "ggseg_atlas")
  })

  it("as.data.frame returns sf data", {
    df <- as.data.frame(dk())
    expect_s3_class(df, "data.frame")
    expect_true("geometry" %in% names(df))
    expect_true("region" %in% names(df))
    expect_true("hemi" %in% names(df))
    expect_true("view" %in% names(df))
  })

  it("print method works", {
    expect_s3_class(atlas_core(dk()), "tbl_df")
    expect_snapshot(print(dk()))
  })

  it("print caps core rows at n", {
    expect_snapshot(print(dk(), n = 3))
    expect_snapshot(print(dk(), n = 6))
  })

  it("atlas_regions returns character vector", {
    regions <- atlas_regions(dk())
    expect_type(regions, "character")
    expect_gt(length(regions), 0)
  })

  it("atlas_labels returns character vector", {
    labels <- atlas_labels(dk())
    expect_type(labels, "character")
    expect_gt(length(labels), 0)
  })

  it("atlas_views returns character vector", {
    views <- atlas_views(dk())
    expect_type(views, "character")
    expect_true(all(c("lateral", "medial") %in% views))
  })

  it("aseg atlas works", {
    expect_true(is_ggseg_atlas(aseg()))
    df <- as.data.frame(aseg())
    expect_s3_class(df, "data.frame")
  })
})


describe("is_*_atlas helpers", {
  it("is_cortical_atlas identifies cortical atlases", {
    expect_true(is_cortical_atlas(dk()))
    expect_false(is_cortical_atlas(aseg()))
    expect_false(is_cortical_atlas(tracula()))
    expect_false(is_cortical_atlas(list()))
  })

  it("is_subcortical_atlas identifies subcortical atlases", {
    expect_true(is_subcortical_atlas(aseg()))
    expect_false(is_subcortical_atlas(dk()))
    expect_false(is_subcortical_atlas(tracula()))
    expect_false(is_subcortical_atlas(NULL))
  })

  it("is_tract_atlas identifies tract atlases", {
    expect_true(is_tract_atlas(tracula()))
    expect_false(is_tract_atlas(dk()))
    expect_false(is_tract_atlas(aseg()))
    expect_false(is_tract_atlas("string"))
  })

  it("is_cerebellar_atlas identifies cerebellar atlases", {
    sf_geom <- sf::st_sf(
      label = "left_I-IV",
      view = "flatmap",
      geometry = sf::st_sfc(
        make_poly(c(0, 0, 1, 0, 1, 1, 0, 0))
      )
    )
    cer <- ggseg_atlas(
      atlas = "suit_lobules",
      type = "cerebellar",
      core = data.frame(
        hemi = "left",
        region = "I-IV",
        label = "left_I-IV",
        display = "lobules I-IV"
      ),
      data = ggseg_data_cerebellar(geom = sf_geom)
    )
    expect_true(is_cerebellar_atlas(cer))
    expect_false(is_cerebellar_atlas(dk()))
    expect_false(is_cerebellar_atlas(aseg()))
    expect_false(is_cerebellar_atlas(NULL))
  })

  it("is_flatmap_atlas identifies the unfolded-sheet atlases", {
    expect_true(is_flatmap_atlas(suit()))
    expect_true(is_flatmap_atlas(hippocampal_atlas_fixture()))
    expect_false(is_flatmap_atlas(dk()))
    expect_false(is_flatmap_atlas(aseg()))
    expect_false(is_flatmap_atlas(tracula()))
    expect_false(is_flatmap_atlas("string"))
  })

  it("is_hippocampal_atlas identifies hippocampal atlases", {
    hip <- hippocampal_atlas_fixture()
    expect_true(is_hippocampal_atlas(hip))
    expect_s3_class(hip, "hippocampal_atlas")
    expect_identical(atlas_type(hip), "hippocampal")
    expect_false(is_hippocampal_atlas(dk()))
    expect_false(is_hippocampal_atlas(suit()))
    expect_false(is_hippocampal_atlas(NULL))
  })

  it("is_ggseg_atlas matches all subtypes", {
    expect_true(is_ggseg_atlas(dk()))
    expect_true(is_ggseg_atlas(aseg()))
    expect_true(is_ggseg_atlas(tracula()))
  })

  it("rejects objects with faked class", {
    fake <- structure(list(x = 1), class = "ggseg_atlas")
    expect_false(is_ggseg_atlas(fake))

    fake_cortical <- structure(
      list(x = 1),
      class = c("cortical_atlas", "ggseg_atlas")
    )
    expect_false(is_cortical_atlas(fake_cortical))
  })
})


describe("cerebellar atlas construction and data.frame conversion", {
  make_cerebellar_atlas <- function() {
    sf_geom <- sf::st_sf(
      label = c("left_I-IV", "vermis_VI", "right_Crus-I"),
      view = "flatmap",
      geometry = sf::st_sfc(
        make_poly(c(0, 0, 1, 0, 1, 1, 0, 0)),
        make_poly(c(2, 0, 3, 0, 3, 1, 2, 0)),
        make_poly(c(4, 0, 5, 0, 5, 1, 4, 0))
      )
    )
    ggseg_atlas(
      atlas = "suit_lobules",
      type = "cerebellar",
      core = data.frame(
        hemi = c("left", "midline", "right"),
        region = c("I-IV", "VI", "Crus-I"),
        label = c("left_I-IV", "vermis_VI", "right_Crus-I"),
        display = c("lobules I-IV", "vermis VI", "Crus I")
      ),
      data = ggseg_data_cerebellar(geom = sf_geom)
    )
  }

  it("creates a valid cerebellar atlas", {
    atlas <- make_cerebellar_atlas()
    expect_s3_class(atlas, "cerebellar_atlas")
    expect_s3_class(atlas, "ggseg_atlas")
    expect_identical(atlas_type(atlas), "cerebellar")
    expect_identical(nrow(atlas_core(atlas)), 3L)
  })

  it("as.data.frame preserves the midline hemisphere and its label", {
    atlas <- make_cerebellar_atlas()
    df <- as.data.frame(atlas)
    expect_true("midline" %in% df$hemi)
    expect_true("left" %in% df$hemi)
    expect_true("right" %in% df$hemi)
    expect_identical(df$label[df$hemi == "midline"], "vermis_VI")
    expect_identical(nrow(df), 3L)
  })

  it("as.data.frame does not filter NA hemi for cerebellar", {
    sf_geom <- sf::st_sf(
      label = "midline_dentate",
      view = "flatmap",
      geometry = sf::st_sfc(
        make_poly(c(0, 0, 1, 0, 1, 1, 0, 0))
      )
    )
    atlas <- ggseg_atlas(
      atlas = "test",
      type = "cerebellar",
      core = data.frame(
        hemi = NA_character_,
        region = "dentate",
        label = "midline_dentate",
        display = "dentate nucleus"
      ),
      data = ggseg_data_cerebellar(geom = sf_geom)
    )
    df <- as.data.frame(atlas)
    expect_identical(nrow(df), 1L)
    expect_true(is.na(df$hemi[1]))
  })

  it("type mismatch errors correctly", {
    vertices <- data.frame(label = "lh_frontal")
    vertices$vertices <- list(1L:3L)
    expect_error(
      ggseg_atlas(
        atlas = "test",
        type = "cerebellar",
        core = data.frame(
          hemi = "left",
          region = "frontal",
          label = "lh_frontal",
          display = "frontal"
        ),
        data = ggseg_data_cortical(vertices = vertices)
      ),
      "requires.*ggseg_data_cerebellar"
    )
  })
})


describe("ggseg_atlas constructor validation", {
  it("errors when atlas is not a single string", {
    core <- data.frame(
      hemi = "left",
      region = "frontal",
      label = "lh_frontal",
      display = "frontal"
    )
    vertices <- data.frame(label = "lh_frontal")
    vertices$vertices <- list(1L:3L)

    expect_error(
      ggseg_atlas(
        atlas = c("a", "b"),
        type = "cortical",
        core = core,
        data = ggseg_data_cortical(vertices = vertices)
      ),
      "single character string"
    )
  })

  it("errors when core missing required columns", {
    core <- data.frame(hemi = "left", name = "frontal")
    vertices <- data.frame(label = "lh_frontal")
    vertices$vertices <- list(1L:3L)

    expect_error(
      ggseg_atlas(
        atlas = "test",
        type = "cortical",
        core = core,
        data = ggseg_data_cortical(vertices = vertices)
      ),
      "must contain columns"
    )
  })

  it("errors when data is not ggseg_atlas_data", {
    core <- data.frame(
      hemi = "left",
      region = "frontal",
      label = "lh_frontal",
      display = "frontal"
    )
    expect_error(
      ggseg_atlas(
        atlas = "test",
        type = "cortical",
        core = core,
        data = list(sf = NULL)
      ),
      "ggseg_atlas_data"
    )
  })

  it("errors when data type mismatches atlas type", {
    core <- data.frame(
      hemi = NA,
      region = "hippocampus",
      label = "hippocampus",
      display = "hippocampus"
    )
    meshes <- data.frame(label = "hippocampus")
    meshes$mesh <- list(list(
      vertices = data.frame(x = 1:10, y = 1:10, z = 1:10),
      faces = data.frame(i = 1:3, j = 2:4, k = 3:5)
    ))
    expect_error(
      ggseg_atlas(
        atlas = "test",
        type = "cortical",
        core = core,
        data = ggseg_data_subcortical(meshes = meshes)
      ),
      "requires.*ggseg_data_cortical"
    )
  })
})


describe("deprecated wrappers", {
  it("brain_atlas() warns about deprecation", {
    core <- data.frame(
      hemi = "left",
      region = "frontal",
      label = "lh_frontal",
      display = "frontal"
    )
    vertices <- data.frame(label = "lh_frontal")
    vertices$vertices <- list(1L:3L)

    lifecycle::expect_deprecated(
      brain_atlas(
        atlas = "test",
        type = "cortical",
        core = core,
        data = ggseg_data_cortical(vertices = vertices)
      )
    )
  })

  it("is_brain_atlas() warns about deprecation", {
    lifecycle::expect_deprecated(is_brain_atlas(dk()))
  })
})


describe("the sf seam", {
  it("attach_sfc() gives a frame sf's own accessors accept", {
    g <- polygons_to_sf(atlas_geom(dk()))
    geometry <- g$geometry
    bare <- g
    bare$geometry <- NULL
    class(bare) <- "data.frame"

    out <- attach_sfc(bare, geometry)

    expect_s3_class(out, "sf")
    expect_identical(attr(out, "sf_column"), "geometry")
    expect_s3_class(out$geometry, "sfc")
    expect_identical(sf::st_geometry(out), geometry)
    expect_named(attr(out, "agr"), setdiff(names(out), "geometry"))
  })

  it("attach_sfc() puts the column where the caller asks", {
    df <- data.frame(a = 1:2, b = 3:4, c = 5:6)
    geometry <- structure(list(1, 2), class = c("sfc_POINT", "sfc"))

    expect_named(
      attach_sfc(df, geometry, after = 2L),
      c("a", "b", "geometry", "c")
    )
    expect_named(
      attach_sfc(df, geometry, after = 0L),
      c("geometry", "a", "b", "c")
    )
  })

  it("reorder_sfc() permutes and keeps the sfc attributes", {
    geometry <- polygons_to_sf(atlas_geom(dk()))$geometry
    i <- rev(seq_along(geometry))

    out <- reorder_sfc(geometry, i)

    expect_s3_class(out, "sfc")
    expect_identical(attributes(out), attributes(geometry))
    expect_identical(unclass(out)[[1]], unclass(geometry)[[length(geometry)]])
  })

  it("as.data.frame() keeps the geometry column an sfc", {
    # Every base-R frame op strips a different part of the sf representation.
    for (atlas in list(dk(), aseg())) {
      out <- as.data.frame(atlas)
      expect_s3_class(out, "sf")
      expect_s3_class(out$geometry, "sfc")
      expect_identical(attr(out, "sf_column"), "geometry")
      expect_identical(nrow(out), length(out$geometry))
    }
  })
})


describe("as.data.frame.ggseg_atlas", {
  it("infers hemi from label prefixes", {
    sf_geom <- sf::st_sf(
      label = c("lh_frontal", "rh_parietal"),
      view = c("lateral", "lateral"),
      geometry = sf::st_sfc(make_polygon(), make_polygon2())
    )
    core <- data.frame(
      region = c("frontal", "parietal"),
      label = c("lh_frontal", "rh_parietal"),
      display = c("frontal", "parietal")
    )
    vertices <- data.frame(label = c("lh_frontal", "rh_parietal"))
    vertices$vertices <- list(1L:3L, 4L:6L)

    atlas <- ggseg_atlas(
      atlas = "test",
      type = "cortical",
      core = core,
      data = ggseg_data_cortical(geom = sf_geom, vertices = vertices)
    )

    df <- as.data.frame(atlas)
    expect_true("hemi" %in% names(df))
    expect_true(all(df$hemi %in% c("left", "right")))
  })

  it("places context geometry last in row order", {
    sf_geom <- sf::st_sf(
      label = c("lh_medialwall", "lh_frontal"),
      view = c("lateral", "lateral"),
      geometry = sf::st_sfc(make_polygon(), make_polygon2())
    )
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
      data = ggseg_data_cortical(geom = sf_geom, vertices = vertices)
    )

    df <- as.data.frame(atlas)
    last_label <- df$label[nrow(df)]
    expect_identical(last_label, "lh_frontal")
  })

  it("errors when atlas has no 2D geometry", {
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
    expect_error(as.data.frame(atlas), "no 2D geometry")
  })
})


describe("as.list.ggseg_atlas", {
  it("returns the five atlas components", {
    out <- as.list(dk())
    expect_type(out, "list")
    expect_identical(
      sort(names(out)),
      sort(c("atlas", "type", "palette", "core", "data"))
    )
    expect_identical(out$atlas, atlas_name(dk()))
    expect_identical(out$type, "cortical")
  })
})


describe("plot.ggseg_atlas", {
  it("plots a cortical sf atlas without error", {
    local_null_pdf()
    expect_no_error(plot(dk()))
  })

  it("plots a subcortical atlas without error", {
    local_null_pdf()
    expect_no_error(plot(aseg()))
  })

  it("plots a tract atlas without error", {
    local_null_pdf()
    expect_no_error(plot(tracula()))
  })

  it("plots a cerebellar atlas without error", {
    local_null_pdf()
    expect_no_error(plot(suit()))
  })

  it("draws polygons with holes via polypath", {
    theta <- seq(0, 2 * pi, length.out = 60)
    outer <- cbind(10 * cos(theta), 10 * sin(theta))
    outer[60, ] <- outer[1, ]
    inner <- cbind(3 * cos(rev(theta)), 3 * sin(rev(theta)))
    inner[60, ] <- inner[1, ]
    donut <- sf::st_polygon(list(outer, inner))
    sf_geom <- sf::st_sf(
      label = "lh_frontal",
      view = "lateral",
      geometry = sf::st_sfc(donut)
    )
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
      data = ggseg_data_cortical(
        geom = sf_geom,
        vertices = data.frame(label = "lh_frontal", vertices = I(list(1L:3L)))
      )
    )
    local_null_pdf()
    expect_no_error(plot(atlas))
  })

  it("forwards styling overrides through dots", {
    local_null_pdf()
    expect_no_error(plot(dk(), border = "black", lwd = 1))
  })

  it("plots an atlas with no palette using generated colours", {
    sf_geom <- sf::st_sf(
      label = c("lh_frontal", "rh_parietal"),
      view = c("lateral", "lateral"),
      geometry = sf::st_sfc(
        make_poly(c(0, 0, 1, 0, 1, 1, 0, 0)),
        make_poly(c(5, 0, 6, 0, 6, 1, 5, 0))
      )
    )
    core <- data.frame(
      hemi = c("left", "right"),
      region = c("frontal", "parietal"),
      label = c("lh_frontal", "rh_parietal"),
      display = c("frontal", "parietal")
    )
    atlas <- ggseg_atlas(
      atlas = "test",
      type = "subcortical",
      core = core,
      data = ggseg_data_subcortical(geom = sf_geom)
    )
    expect_null(atlas_palette(atlas))
    local_null_pdf()
    expect_no_error(plot(atlas))
  })
})


describe("print.ggseg_atlas rendering branches", {
  it("prints a tract atlas (centerlines)", {
    expect_snapshot(print(tracula()))
  })

  it("prints a subcortical atlas (meshes)", {
    expect_snapshot(print(aseg()))
  })

  it("prints a cortical atlas (vertices)", {
    expect_snapshot(print(dk()))
  })

  it("prints an atlas with no 3D geometry as none", {
    sf_geom <- sf::st_sf(
      label = "lh_frontal",
      view = "lateral",
      geometry = sf::st_sfc(make_poly(c(0, 0, 1, 0, 1, 1, 0, 0)))
    )
    core <- data.frame(
      hemi = "left",
      region = "frontal",
      label = "lh_frontal",
      display = "frontal"
    )
    atlas <- ggseg_atlas(
      atlas = "test",
      type = "cerebellar",
      core = core,
      data = ggseg_data_cerebellar(geom = sf_geom)
    )
    expect_snapshot(print(atlas))
  })

  it("prints a polygon atlas summary with views", {
    poly_atlas <- as_polygon_atlas(dk())
    expect_snapshot(print(poly_atlas))
  })
})


describe("as_sf_for_data_frame empty geometry", {
  it("errors when raw sf data has zero rows", {
    empty_sf <- sf::st_sf(
      label = character(0),
      view = character(0),
      geometry = sf::st_sfc()
    )
    atlas <- structure(
      list(
        atlas = "test",
        type = "subcortical",
        palette = NULL,
        core = NULL,
        data = empty_sf
      ),
      class = c("subcortical_atlas", "ggseg_atlas", "list")
    )
    expect_error(as.data.frame(atlas), "no 2D geometry")
  })
})


describe("is_ggseg3d_atlas", {
  it("returns TRUE for data.frame with ggseg_3d column", {
    x <- data.frame(ggseg_3d = 1)
    expect_true(is_ggseg3d_atlas(x))
  })

  it("returns FALSE for data.frame without ggseg_3d column", {
    x <- data.frame(a = 1)
    expect_false(is_ggseg3d_atlas(x))
  })

  it("returns FALSE for non-data.frame", {
    expect_false(is_ggseg3d_atlas(list(ggseg_3d = 1)))
  })
})


describe("ggseg_atlas constructor validation", {
  it("errors on vector atlas name", {
    core <- data.frame(
      hemi = "left",
      region = "frontal",
      label = "lh_frontal",
      display = "frontal"
    )
    vertices <- data.frame(label = "lh_frontal")
    vertices$vertices <- list(1L:3L)
    expect_error(
      ggseg_atlas(
        atlas = c("a", "b"),
        type = "cortical",
        core = core,
        data = ggseg_data_cortical(vertices = vertices)
      ),
      "single character string"
    )
  })
})


describe("as.data.frame.ggseg_atlas edge cases", {
  it("maps palette colours to result", {
    df <- as.data.frame(dk())
    expect_true("colour" %in% names(df))
    expect_false(all(is.na(df$colour)))
  })

  it("handles sf with hemi column via core merge", {
    sf_geom <- sf::st_sf(
      label = c("lh_frontal", NA_character_),
      view = c("lateral", "lateral"),
      hemi = c("left", NA_character_),
      geometry = sf::st_sfc(make_polygon(), make_polygon2())
    )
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
      data = ggseg_data_cortical(
        geom = sf_geom,
        vertices = data.frame(label = "lh_frontal", vertices = I(list(1L:3L)))
      )
    )
    df <- as.data.frame(atlas)
    expect_true("hemi" %in% names(df))
    expect_identical(df$hemi[df$label == "lh_frontal"], "left")
  })

  it("backfills sf hemi when core hemi is NA", {
    sf_geom <- sf::st_sf(
      label = c("lh_frontal", "context"),
      view = c("lateral", "lateral"),
      hemi = c("left", "bg"),
      geometry = sf::st_sfc(make_polygon(), make_polygon2())
    )
    core <- data.frame(
      hemi = NA_character_,
      region = "frontal",
      label = "lh_frontal",
      display = "frontal"
    )
    atlas <- ggseg_atlas(
      atlas = "test",
      type = "subcortical",
      core = core,
      data = ggseg_data_subcortical(geom = sf_geom)
    )
    df <- as.data.frame(atlas)
    frontal_row <- df[df$label == "lh_frontal", ]
    expect_identical(frontal_row$hemi, "left")
  })

  it("removes rows with missing hemi for cortical atlas", {
    sf_geom <- sf::st_sf(
      label = c("lh_frontal", "no_prefix"),
      view = c("lateral", "lateral"),
      geometry = sf::st_sfc(make_polygon(), make_polygon2())
    )
    core <- data.frame(
      hemi = c("left", NA_character_),
      region = c("frontal", "unknown"),
      label = c("lh_frontal", "no_prefix"),
      display = c("frontal", "unknown")
    )
    atlas <- ggseg_atlas(
      atlas = "test",
      type = "cortical",
      core = core,
      data = ggseg_data_cortical(
        geom = sf_geom,
        vertices = data.frame(
          label = c("lh_frontal", "no_prefix"),
          vertices = I(list(1L:3L, 4L:6L))
        )
      )
    )
    df <- as.data.frame(atlas)
    expect_false("no_prefix" %in% df$label)
  })
})


describe("ggseg_atlas constructor: non-data.frame core", {
  it("errors when core is not a data.frame", {
    vertices <- data.frame(label = "lh_frontal")
    vertices$vertices <- list(1L:3L)
    expect_error(
      ggseg_atlas(
        atlas = "test",
        type = "cortical",
        core = list(hemi = "left", region = "frontal", label = "lh_frontal"),
        data = ggseg_data_cortical(vertices = vertices)
      ),
      "must be a data.frame"
    )
  })
})


describe("as.data.frame with legacy data structure", {
  it("handles data as raw sf (not ggseg_atlas_data)", {
    sf_geom <- sf::st_sf(
      label = "lh_frontal",
      view = "lateral",
      geometry = sf::st_sfc(make_polygon())
    )
    core <- data.frame(
      hemi = "left",
      region = "frontal",
      label = "lh_frontal",
      display = "frontal"
    )
    atlas <- structure(
      list(
        atlas = "test",
        type = "cortical",
        palette = c(lh_frontal = "#FF0000"),
        core = core,
        data = sf_geom
      ),
      class = c("cortical_atlas", "ggseg_atlas", "list")
    )
    df <- as.data.frame(atlas)
    expect_s3_class(df, "data.frame")
    expect_true("lh_frontal" %in% df$label)
  })

  it("handles NULL core", {
    sf_geom <- sf::st_sf(
      label = "lh_frontal",
      view = "lateral",
      geometry = sf::st_sfc(make_polygon())
    )
    atlas <- structure(
      list(
        atlas = "test",
        type = "subcortical",
        palette = NULL,
        core = NULL,
        data = sf_geom
      ),
      class = c("subcortical_atlas", "ggseg_atlas", "list")
    )
    df <- as.data.frame(atlas)
    expect_s3_class(df, "data.frame")
    expect_true("lh_frontal" %in% df$label)
  })
})

describe("as.list() keeps the build record", {
  it("round-trips provenance through the legacy list recipe", {
    # structure(as.list(a), class = ...) is the documented legacy copy.
    record <- list(pipeline = "mine", created = "2026-01-01")
    atlas <- set_atlas_provenance(dk(), record)

    legacy <- legacy_list_atlas(atlas)

    expect_identical(atlas_provenance(as_ggseg_atlas(legacy)), record)
  })

  it("stays five slots for an atlas with no provenance", {
    expect_named(
      as.list(dk()),
      c("atlas", "type", "palette", "core", "data")
    )
  })
})

describe("the atlas interface is accessors only", {
  # `$` is removed, not deprecated.
  it("refuses every way into the slots but the accessors", {
    atlas <- dk()

    expect_error(atlas$core)
    expect_error(atlas[["core"]])
    expect_error(unclass(atlas)$core)
  })

  it("keeps type read-only", {
    atlas <- dk()

    expect_error(S7::prop(atlas, "type") <- "tract")
    # set_atlas_type() cannot make the type disagree with the class.
    expect_error(set_atlas_type(atlas, "tract"), "ggseg_data_tract")
  })
})


describe("set_atlas_core() holds the invariants on a legacy atlas", {
  it("refuses a duplicated label it used to accept in silence", {
    legacy <- legacy_list_atlas(dk())
    dupe <- atlas_core(legacy)[c(1, 1), , drop = FALSE]

    expect_error(set_atlas_core(legacy, dupe))
  })

  it("refuses a hemi outside the vocabulary", {
    legacy <- legacy_list_atlas(dk())
    core <- atlas_core(legacy)
    core$hemi[1] <- "vermis"

    expect_error(set_atlas_core(legacy, core))
  })

  it("upgrades a legacy atlas it accepts", {
    legacy <- legacy_list_atlas(dk())
    core <- atlas_core(legacy)[1:10, , drop = FALSE]

    result <- set_atlas_core(legacy, core)

    expect_true(is_ggseg_atlas(result))
    expect_identical(nrow(atlas_core(result)), 10L)
  })
})

describe("assert_atlas_core()", {
  it("passes a real atlas's core", {
    expect_silent(assert_atlas_core(atlas_core(dk()), "dk"))
  })

  it("refuses something that is not a data.frame", {
    expect_error(assert_atlas_core(list(region = "a"), "mine"), "data.frame")
  })

  it("names the missing schema columns", {
    expect_error(
      assert_atlas_core(data.frame(region = "a"), "mine"),
      "label"
    )
  })

  it("refuses a duplicated label, as the constructor does", {
    dupe <- data.frame(region = c("a", "a"), label = c("x", "x"))
    expect_error(
      assert_atlas_core(dupe, "mine"),
      class = "ggseg.formats_duplicate_labels"
    )
  })

  it("is the same gate the constructor applies", {
    # The constructor must not grow a second copy of these rules.
    dupe <- data.frame(region = c("a", "a"), label = c("x", "x"))
    expect_error(
      ggseg_atlas(
        atlas = "mine",
        type = "cortical",
        core = dupe,
        data = ggseg_data_cortical(geom = NULL, vertices = NULL)
      ),
      class = "ggseg.formats_duplicate_labels"
    )
  })
})

describe("atlas_types()", {
  it("names every type an atlas can carry", {
    expect_setequal(
      atlas_types(),
      c(
        "cortical",
        "subcortical",
        "tract",
        "cerebellar",
        "white_matter",
        "hippocampal"
      )
    )
  })

  it("covers the bundled atlases' own types", {
    expect_true(all(
      vapply(list(dk(), aseg()), atlas_type, character(1)) %in% atlas_types()
    ))
  })

  it("splits the vocabulary by geometry provenance", {
    expect_setequal(
      atlas_types(from_volume = FALSE),
      c("tract", "hippocampal")
    )
    expect_false("tract" %in% atlas_types(from_volume = TRUE))
  })

  it("partitions the vocabulary, losing and inventing nothing", {
    # The point of the filter is that a sixth type cannot slip through
    # unclassified, so assert the partition rather than either literal list.
    expect_setequal(
      c(atlas_types(from_volume = TRUE), atlas_types(from_volume = FALSE)),
      atlas_types()
    )
    expect_length(
      intersect(
        atlas_types(from_volume = TRUE),
        atlas_types(from_volume = FALSE)
      ),
      0L
    )
  })

  it("leaves the unfiltered call untouched", {
    expect_identical(atlas_types(from_volume = NULL), atlas_types())
  })

  it("rejects a from_volume that is not a single TRUE or FALSE", {
    expect_error(atlas_types(from_volume = NA), "single")
    expect_error(atlas_types(from_volume = c(TRUE, FALSE)), "single")
    expect_error(atlas_types(from_volume = "yes"), "single")
  })
})


describe("ggseg_atlas() documentation keeps up with the vocabulary", {
  # The vocabulary itself is pinned above, which is why this drifted: the
  # vector was tested and the prose was not. `type` was documented as
  # "exactly four values" for weeks after it became five.
  #
  # The source tree has man/ and no installed help; R CMD check runs against
  # an installed package with help/ and no man/. Take whichever is there.
  atlas_rd <- function() {
    source_root <- test_path("..", "..")
    if (dir.exists(file.path(source_root, "man"))) {
      tools::Rd_db(dir = source_root)[["ggseg_atlas.Rd"]]
    } else {
      tools::Rd_db("ggseg.formats")[["ggseg_atlas.Rd"]]
    }
  }

  # Rd2txt() hard-wraps, so a phrase can straddle a line break. Collapsing
  # runs of whitespace keeps a match from depending on where roxygen wrapped.
  rd_text <- function(rd) {
    gsub(
      "\\s+",
      " ",
      paste(utils::capture.output(tools::Rd2txt(rd)), collapse = " ")
    )
  }

  # Scoped to the `data` argument rather than the whole page: the examples
  # also name a constructor, which would mask its absence from the argument.
  rd_argument <- function(rd, name) {
    tag <- function(x) attr(x, "Rd_tag") %||% ""
    tags <- vapply(rd, tag, character(1))
    args <- rd[[which(tags == "\\arguments")[1]]]
    items <- Filter(function(x) identical(tag(x), "\\item"), args)
    named <- vapply(
      items,
      function(x) paste(unlist(x[[1]]), collapse = ""),
      character(1)
    )
    item <- items[[which(named == name)[1]]]
    gsub("\\s+", " ", paste(unlist(item[[2]]), collapse = " "))
  }

  it("names every constructor the type vocabulary implies", {
    # Derived from atlas_types() rather than from the exports, so a sixth
    # type fails this the day it is added. Asking the exports instead
    # misclassified ggseg_data_tract(), which deprecates an argument.
    rd <- rd_argument(atlas_rd(), "data")

    for (fn in paste0("ggseg_data_", atlas_types())) {
      expect_match(rd, fn, fixed = TRUE)
    }
  })

  it("does not pin the vocabulary size in prose", {
    # A spelled-out count goes stale in silence; atlas_types() cannot.
    expect_no_match(
      rd_text(atlas_rd()),
      "exactly (two|three|four|five|six) values"
    )
  })
})


describe("a reshaping verb carries through every slot it does not change", {
  # The slot list comes from the class, not from a literal: a slot added
  # later is covered by this the day it is declared, which is what the four
  # hand-rolled rebuilders that once dropped `provenance` could not be.
  carried_slots <- function(atlas) {
    changed <- c("type", "core", "data", "palette")
    S7::props(atlas)[setdiff(S7::prop_names(atlas), changed)]
  }

  fully_populated <- function() {
    atlas <- ggseg_atlas(
      atlas = "spaced",
      type = "subcortical",
      palette = atlas_palette(aseg()),
      core = atlas_core(aseg()),
      data = atlas_data(aseg()),
      space = "mni305"
    )
    set_atlas_provenance(
      atlas,
      list(pipeline = "ggseg.formats::test 1.0", created = "2026-12-22")
    )
  }

  verbs <- list(
    atlas_region_remove = function(x) {
      atlas_region_remove(x, atlas_labels(x)[1])
    },
    atlas_region_keep = function(x) {
      atlas_region_keep(x, atlas_labels(x)[1])
    },
    atlas_region_contextual = function(x) {
      atlas_region_contextual(x, paste0("^", atlas_labels(x)[1], "$"))
    },
    atlas_view_gather = function(x) atlas_view_gather(x),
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
    set_atlas_type = function(x) set_atlas_type(x, "subcortical"),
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
      it(paste(verb_name, "leaves the carried slots untouched"), {
        before <- fully_populated()
        out <- suppressMessages(suppressWarnings(verb(before)))

        # A verb that silently no-ops would carry every slot trivially.
        # Retyping to the same type and filling an already-filled `display`
        # are deliberate no-ops; every other row must change the atlas.
        if (!verb_name %in% c("set_atlas_type", "migrate_atlas_display")) {
          expect_false(identical(rlang::hash(out), rlang::hash(before)))
        }
        expect_identical(carried_slots(out), carried_slots(before))
      })
    })
  }
})


describe("flatmap-ness is declared by the class hierarchy", {
  it("holds for every type parented to flatmap_atlas, and no other", {
    ancestry <- function(cls) {
      out <- character()
      while (inherits(cls, "S7_class")) {
        out <- c(out, cls@name)
        cls <- cls@parent
      }
      out
    }
    flat <- vapply(
      atlas_types(),
      function(type) {
        "flatmap_atlas" %in% ancestry(atlas_class_for_type(type))
      },
      logical(1)
    )
    expect_setequal(names(flat)[flat], c("cerebellar", "hippocampal"))
  })

  it("agrees with the predicate on the bundled atlases", {
    expect_true(is_flatmap_atlas(suit()))
    expect_true(is_flatmap_atlas(hippunfold()))
    expect_false(is_flatmap_atlas(dk()))
    expect_false(is_flatmap_atlas(aseg()))
    expect_false(is_flatmap_atlas(tracula()))
  })

  it("answers for an atlas stored before the class existed", {
    # A serialised S7 object keeps the hierarchy it was built with. Reading
    # flatmap-ness off the instance called every published cerebellar atlas
    # a non-flatmap, so it is read off the type instead.
    stored <- hippocampal_atlas_fixture()
    class(stored) <- setdiff(
      class(stored),
      c("flatmap_atlas", "ggseg.formats::flatmap_atlas")
    )

    expect_false(inherits(stored, "flatmap_atlas"))
    expect_true(is_flatmap_atlas(stored))
  })

  it("declares every type explicitly, flatmap or not", {
    # The silent miss that caused the defect was a type added without saying
    # which it was, so the default must not be a quiet "no".
    parents <- vapply(
      atlas_types(),
      function(type) atlas_class_for_type(type)@parent@name,
      character(1)
    )
    expect_true(all(
      parents %in% c("flatmap_atlas", "ggseg_atlas", "subcortical_atlas")
    ))
  })
})
