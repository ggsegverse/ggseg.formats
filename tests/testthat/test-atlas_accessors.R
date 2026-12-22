describe("atlas_palette", {
  it("returns the palette from an atlas object", {
    pal <- atlas_palette(dk())
    expect_type(pal, "character")
    expect_gt(length(pal), 0)
    expect_true(all(grepl("^#", pal)))
  })

  it("errors when given an atlas name string instead of an object", {
    expect_error(atlas_palette("dk"), "must be a.*ggseg_atlas")
  })

  it("errors when the object is not an atlas", {
    expect_error(atlas_palette(data.frame(x = 1)), "must be a.*ggseg_atlas")
  })
})

describe("atlas_geom", {
  it("errors for non-ggseg_atlas input", {
    expect_error(atlas_geom(list()), "must be a")
  })
})

describe("atlas_geometry_type", {
  it("returns 'sf' for an sf atlas", {
    expect_identical(atlas_geometry_type(dk_sf_atlas()), "sf")
  })

  it("returns 'polygon' for a polygon atlas", {
    expect_identical(atlas_geometry_type(dk()), "polygon")
  })

  it("errors when the atlas has no recognised 2D geometry", {
    core <- data.frame(
      hemi = "left",
      region = "frontal",
      label = "lh_frontal",
      display = "frontal"
    )
    vertices <- data.frame(label = "lh_frontal")
    vertices$vertices <- list(1L:3L)

    atlas <- ggseg_atlas(
      atlas = "a",
      type = "cortical",
      core = core,
      data = ggseg_data_cortical(vertices = vertices)
    )

    expect_error(atlas_geometry_type(atlas), "no recognised 2D geometry")
  })
})

describe("atlas_polygons", {
  it("errors for non-ggseg_atlas input", {
    expect_error(atlas_polygons(list()), "must be a")
  })
})

describe("atlas_sf", {
  it("returns sf data from atlas", {
    sf_data <- atlas_sf(dk())
    expect_s3_class(sf_data, "sf")
  })

  it("has ggseg_sf as first class", {
    sf_data <- atlas_sf(dk())
    expect_identical(class(sf_data)[1], "ggseg_sf")
    expect_s3_class(sf_data, "sf")
  })

  it("prints without error and keeps its classes", {
    sf_data <- sf::st_sf(
      label = c("lh_a", "lh_b"),
      view = c("lateral", "medial"),
      geometry = sf::st_sfc(make_polygon(), make_polygon2())
    )
    class(sf_data) <- c("ggseg_sf", class(sf_data))
    expect_s3_class(sf_data, "ggseg_sf")
    expect_s3_class(sf_data, "sf")
    expect_snapshot(print(sf_data))
  })

  it("errors when atlas is not brain_atlas", {
    expect_error(atlas_sf(list()), "must be a")
  })

  it("errors when atlas has no 2D geometry", {
    atlas <- dk()
    atlas@data$geom <- NULL
    atlas@data$sf <- NULL
    expect_error(atlas_sf(atlas), "does not contain 2D geometry")
  })

  it("returns sf joined with core and palette", {
    sf_geom <- sf::st_sf(
      label = c("lh_frontal", "rh_frontal"),
      view = c("lateral", "lateral"),
      geometry = sf::st_sfc(
        make_polygon(),
        make_polygon2()
      )
    )
    core <- data.frame(
      hemi = c("left", "right"),
      region = c("frontal", "frontal"),
      label = c("lh_frontal", "rh_frontal"),
      display = c("frontal", "frontal")
    )
    palette <- c(lh_frontal = "#FF0000", rh_frontal = "#00FF00")

    atlas <- ggseg_atlas(
      atlas = "test",
      type = "cortical",
      palette = palette,
      core = core,
      data = ggseg_data_cortical(geom = sf_geom)
    )

    result <- atlas_sf(atlas)

    expect_s3_class(result, "sf")
    expect_identical(nrow(result), 2L)
    expect_true("hemi" %in% names(result))
    expect_true("region" %in% names(result))
    expect_true("colour" %in% names(result))
  })

  it("removes hemi/region from sf before merge", {
    sf_geom <- sf::st_sf(
      label = "lh_frontal",
      hemi = "left",
      region = "frontal",
      view = "lateral",
      geometry = sf::st_sfc(
        make_polygon()
      )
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
      data = ggseg_data_cortical(geom = sf_geom)
    )

    result <- atlas_sf(atlas)

    expect_true("hemi" %in% names(result))
    expect_true("region" %in% names(result))
  })

  it("draws contextual rows before core rows (not re-sorted by label)", {
    sf_geom <- sf::st_sf(
      label = c("lh_zzz", "lh_aaa", "lh_ctx"),
      view = "lateral",
      geometry = sf::st_sfc(
        make_polygon(),
        make_polygon2(),
        make_polygon(c(4, 0, 5, 0, 5, 1, 4, 0))
      )
    )
    core <- data.frame(
      hemi = "left",
      region = c("zzz", "aaa"),
      label = c("lh_zzz", "lh_aaa"),
      display = c("zzz", "aaa")
    )
    atlas <- ggseg_atlas(
      atlas = "test",
      type = "cortical",
      core = core,
      data = ggseg_data_cortical(geom = sf_geom)
    )

    # lh_zzz is demoted to context, so it must lead.
    demoted <- atlas_region_contextual(atlas, "zzz", match_on = "region")
    result <- atlas_sf(demoted)

    is_core <- result$label %in% atlas_core(demoted)$label
    expect_lt(max(which(!is_core)), min(which(is_core)))
    # alphabetical order (lh_aaa, lh_ctx, lh_zzz) would put a core row first;
    # guard against a regression to the merge() default sort.
    expect_true(is.unsorted(result$label))
  })
})


describe("atlas_vertices", {
  it("has ggseg_vertices as first class", {
    result <- atlas_vertices(dk())
    expect_identical(class(result)[1], "ggseg_vertices")
    expect_s3_class(result, "tbl_df")
  })

  it("prints without error and keeps its classes", {
    result <- atlas_vertices(dk())
    expect_s3_class(result, "ggseg_vertices")
    expect_s3_class(result, "tbl_df")
    expect_snapshot(print(result))
  })

  it("returns vertices joined with core and palette", {
    core <- data.frame(
      hemi = c("left", "right"),
      region = c("frontal", "frontal"),
      label = c("lh_frontal", "rh_frontal"),
      display = c("frontal", "frontal")
    )
    vertices <- data.frame(label = c("lh_frontal", "rh_frontal"))
    vertices$vertices <- list(1L:3L, 4L:6L)
    palette <- c(lh_frontal = "#FF0000", rh_frontal = "#00FF00")

    atlas <- ggseg_atlas(
      atlas = "test",
      type = "cortical",
      palette = palette,
      core = core,
      data = ggseg_data_cortical(vertices = vertices)
    )

    result <- atlas_vertices(atlas)

    expect_identical(nrow(result), 2L)
    expect_true("hemi" %in% names(result))
    expect_true("region" %in% names(result))
    expect_true("colour" %in% names(result))
    expect_identical(result$colour, c("#FF0000", "#00FF00"))
  })

  it("errors for atlas without vertices", {
    meshes <- data.frame(label = "hippocampus")
    meshes$mesh <- list(list(
      vertices = data.frame(x = 1:10, y = 1:10, z = 1:10),
      faces = data.frame(i = 1:3, j = 2:4, k = 3:5)
    ))
    core <- data.frame(
      hemi = NA,
      region = "hippocampus",
      label = "hippocampus",
      display = "hippocampus"
    )

    atlas <- ggseg_atlas(
      atlas = "test",
      type = "subcortical",
      core = core,
      data = ggseg_data_subcortical(meshes = meshes)
    )

    expect_error(atlas_vertices(atlas), "does not contain vertices")
  })

  it("returns vertices without colour column when no palette", {
    core <- data.frame(
      hemi = c("left", "right"),
      region = c("frontal", "frontal"),
      label = c("lh_frontal", "rh_frontal"),
      display = c("frontal", "frontal")
    )
    vertices <- data.frame(label = c("lh_frontal", "rh_frontal"))
    vertices$vertices <- list(1L:3L, 4L:6L)

    atlas <- ggseg_atlas(
      atlas = "test",
      type = "cortical",
      core = core,
      data = ggseg_data_cortical(vertices = vertices)
    )

    result <- atlas_vertices(atlas)

    expect_false("colour" %in% names(result))
  })

  it("errors for non-ggseg_atlas input", {
    expect_error(atlas_vertices(data.frame()), "must be a.*ggseg_atlas")
  })
})


describe("atlas_centerlines", {
  make_tract_atlas <- function() {
    centerlines <- data.frame(label = c("lh_af", "rh_af"))
    centerlines$points <- list(
      cbind(1:5, 1:5, 1:5),
      cbind(6:10, 1:5, 1:5)
    )
    centerlines$tangents <- list(
      cbind(rep(1, 5), 0, 0),
      cbind(rep(1, 5), 0, 0)
    )

    ggseg_atlas(
      atlas = "test",
      type = "tract",
      palette = c(lh_af = "#FF0000", rh_af = "#00FF00"),
      core = data.frame(
        hemi = c("left", "right"),
        region = c("af", "af"),
        label = c("lh_af", "rh_af"),
        display = c("af", "af")
      ),
      data = ggseg_data_tract(centerlines = centerlines)
    )
  }

  it("returns centerlines joined with core and palette", {
    result <- atlas_centerlines(make_tract_atlas())

    expect_identical(nrow(result), 2L)
    expect_identical(result$region, c("af", "af"))
    expect_identical(result$colour, c("#FF0000", "#00FF00"))
    expect_identical(dim(result$points[[1]]), c(5L, 3L))
  })

  it("errors on an atlas that has no centerlines", {
    expect_error(
      atlas_centerlines(aseg()),
      "does not contain tract centerlines"
    )
  })

  it("errors on a non-atlas", {
    expect_error(atlas_centerlines(data.frame(a = 1)), "must be a")
  })

  it("has ggseg_centerlines as first class, like the sibling accessors", {
    result <- atlas_centerlines(make_tract_atlas())
    expect_identical(class(result)[1], "ggseg_centerlines")
  })

  it("prints a summary instead of raw list-columns", {
    result <- atlas_centerlines(make_tract_atlas())
    header <- NULL
    rows <- capture.output(
      header <- capture.output(print(result), type = "message")
    )
    out <- paste(c(header, rows), collapse = "\n")
    expect_match(out, "ggseg_centerlines")
    expect_match(out, "Points per tract")
    # the points/tangents list-columns are summarised, not dumped
    expect_match(out, "<int [15]>", fixed = TRUE)
    expect_false(grepl("1, 2, 3, 4, 5", out, fixed = TRUE))
  })
})


describe("atlas_meshes", {
  it("has ggseg_meshes as first class", {
    result <- atlas_meshes(aseg())
    expect_identical(class(result)[1], "ggseg_meshes")
    expect_s3_class(result, "data.frame")
  })

  it("prints without error and keeps its classes", {
    result <- atlas_meshes(aseg())
    expect_s3_class(result, "ggseg_meshes")
    expect_s3_class(result, "tbl_df")
    expect_snapshot(print(result))
  })

  it("returns meshes joined with core and palette", {
    meshes <- data.frame(label = "hippocampus")
    meshes$mesh <- list(list(
      vertices = data.frame(x = 1:10, y = 1:10, z = 1:10),
      faces = data.frame(i = 1:3, j = 2:4, k = 3:5)
    ))
    core <- data.frame(
      hemi = NA,
      region = "hippocampus",
      label = "hippocampus",
      display = "hippocampus"
    )
    palette <- c(hippocampus = "#FF0000")

    atlas <- ggseg_atlas(
      atlas = "test",
      type = "subcortical",
      palette = palette,
      core = core,
      data = ggseg_data_subcortical(meshes = meshes)
    )

    result <- atlas_meshes(atlas)

    expect_identical(nrow(result), 1L)
    expect_true("colour" %in% names(result))
    expect_identical(result$colour, "#FF0000")
  })

  it("errors for atlas without meshes", {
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

    expect_error(atlas_meshes(atlas), "does not contain meshes")
  })

  it("returns meshes without colour column when no palette", {
    meshes <- data.frame(label = "hippocampus")
    meshes$mesh <- list(list(
      vertices = data.frame(x = 1:10, y = 1:10, z = 1:10),
      faces = data.frame(i = 1:3, j = 2:4, k = 3:5)
    ))
    core <- data.frame(
      hemi = NA,
      region = "hippocampus",
      label = "hippocampus",
      display = "hippocampus"
    )

    atlas <- ggseg_atlas(
      atlas = "test",
      type = "subcortical",
      core = core,
      data = ggseg_data_subcortical(meshes = meshes)
    )

    result <- atlas_meshes(atlas)

    expect_false("colour" %in% names(result))
  })

  it("errors for non-ggseg_atlas input", {
    expect_error(atlas_meshes(data.frame()), "must be a.*ggseg_atlas")
  })
})

describe("the accessors refuse a non-atlas", {
  it("names the class they need", {
    for (f in list(atlas_core, atlas_data, atlas_name)) {
      expect_error(f(42), "ggseg_atlas")
      expect_error(f(list()), "ggseg_atlas")
    }
  })

  it("reads what it was given", {
    expect_identical(atlas_name(dk()), "dk")
    expect_identical(atlas_core(dk()), atlas_slot(dk(), "core"))
    expect_identical(atlas_data(dk()), atlas_slot(dk(), "data"))
  })
})


describe("the geometry predicates answer FALSE too", {
  # A renderer asks 'is there anything to draw' without aborting.
  it("reports no 2D geometry when there is none", {
    expect_false(has_atlas_geom(set_atlas_geom(aseg(), NULL)))
  })

  it("reports no 3D geometry for a 2D-only atlas", {
    flat <- ggseg_atlas(
      atlas = "flat",
      type = "subcortical",
      core = atlas_core(aseg()),
      palette = atlas_palette(aseg()),
      data = ggseg_data_subcortical(geom = atlas_data(aseg())$geom)
    )

    expect_false(has_atlas_3d(flat))
    expect_false(has_atlas_meshes(flat))
  })

  it("finds geometry a pre-2.0 atlas kept in a top-level slot", {
    # The whole reason the predicate is not just a payload lookup.
    legacy <- structure(
      list(
        atlas = "dk",
        type = "cortical",
        palette = atlas_palette(dk()),
        core = atlas_core(dk()),
        sf = atlas_geom(dk()),
        vertices = atlas_data(dk())$vertices
      ),
      class = c("cortical_atlas", "ggseg_atlas", "list")
    )

    expect_true(has_atlas_vertices(legacy))
    expect_true(has_atlas_3d(legacy))
  })
})

describe("the shared not-an-atlas error", {
  it("is catchable by class from every function that raises it", {
    expect_error(atlas_core(list()), class = "ggseg.formats_not_atlas")
    expect_error(set_atlas_name(list(), "x"), class = "ggseg.formats_not_atlas")
    expect_error(atlas_views(list()), class = "ggseg.formats_not_atlas")
    expect_error(atlas_undrawn(list()), class = "ggseg.formats_not_atlas")
  })

  it("names the conversion the caller needs", {
    expect_error(atlas_core(list()), "as_ggseg_atlas")
  })
})

describe("accessor argument names", {
  it("accepts the first argument named atlas", {
    expect_identical(atlas_regions(atlas = dk()), atlas_regions(dk()))
    expect_identical(atlas_labels(atlas = dk()), atlas_labels(dk()))
    expect_identical(atlas_hemi(atlas = dk()), atlas_hemi(dk()))
    expect_identical(atlas_display(atlas = dk()), atlas_display(dk()))
    expect_identical(atlas_type(atlas = dk()), atlas_type(dk()))
  })

  it("accepts it on the data.frame methods too", {
    core <- atlas_core(dk())
    expect_identical(atlas_regions(atlas = core), atlas_regions(core))
    expect_identical(atlas_labels(atlas = core), atlas_labels(core))
    expect_identical(atlas_hemi(atlas = core), atlas_hemi(core))
    expect_identical(atlas_display(atlas = core), atlas_display(core))
  })
})

describe("the pre-1.x compatibility shims", {
  it("still accept their first argument named x", {
    withr::local_options(lifecycle_verbosity = "quiet")
    expect_identical(brain_regions(x = dk()), atlas_regions(dk()))
    expect_identical(brain_labels(x = dk()), atlas_labels(dk()))
  })

  it("warn that they are deprecated", {
    expect_warning(
      brain_regions(dk()),
      class = "lifecycle_warning_deprecated"
    )
    expect_warning(
      brain_labels(dk()),
      class = "lifecycle_warning_deprecated"
    )
  })
})
