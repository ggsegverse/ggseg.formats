describe("dk atlas", {
  it("is a valid brain_atlas", {
    expect_true(is_ggseg_atlas(dk()))
    expect_s3_class(dk(), "ggseg_atlas")
  })

  it("has correct atlas name and type", {
    expect_identical(atlas_name(dk()), "dk")
    expect_identical(atlas_type(dk()), "cortical")
  })

  it("has required core columns", {
    expect_true(all(c("hemi", "region", "label") %in% names(atlas_core(dk()))))
  })

  it("has valid data structure", {
    expect_s3_class(atlas_data(dk()), "ggseg_atlas_data")
    expect_s3_class(atlas_data(dk()), "ggseg_data_cortical")
  })

  it("has both hemispheres", {
    hemis <- unique(atlas_core(dk())$hemi)
    expect_true("left" %in% hemis)
    expect_true("right" %in% hemis)
  })

  it("has expected number of regions", {
    regions <- atlas_regions(dk())
    expect_gt(length(regions), 30)
  })

  it("has polygon geometry for 2D rendering", {
    expect_false(is.null(atlas_geom(dk())))
    expect_s3_class(atlas_geom(dk()), "brain_polygons")
  })
})


describe("aseg atlas", {
  it("is a valid brain_atlas", {
    expect_true(is_ggseg_atlas(aseg()))
    expect_s3_class(aseg(), "ggseg_atlas")
  })

  it("has correct atlas name and type", {
    expect_identical(atlas_name(aseg()), "aseg")
    expect_identical(atlas_type(aseg()), "subcortical")
  })

  it("has required core columns", {
    expect_true(all(
      c("hemi", "region", "label") %in% names(atlas_core(aseg()))
    ))
  })

  it("has valid data structure", {
    expect_s3_class(atlas_data(aseg()), "ggseg_atlas_data")
    expect_s3_class(atlas_data(aseg()), "ggseg_data_subcortical")
  })

  it("has expected subcortical regions", {
    regions <- atlas_regions(aseg())
    expect_gt(length(regions), 5)
  })

  it("has polygon geometry for 2D rendering", {
    expect_false(is.null(atlas_geom(aseg())))
    expect_s3_class(atlas_geom(aseg()), "brain_polygons")
  })

  it("keeps the view that draws each region largest", {
    geom <- atlas_sf(aseg())
    area <- stats::aggregate(
      list(area = as.numeric(sf::st_area(geom))),
      list(label = geom$label, view = geom$view),
      sum
    )
    best <- do.call(
      rbind,
      lapply(split(area, area$label), function(x) x[which.max(x$area), ])
    )

    expect_setequal(unique(best$view), atlas_views(aseg()))
    # axial_1 is the best look at this one structure and at nothing else, so a
    # rule that keeps views by how crowded they are prunes it away again.
    expect_identical(
      best$view[best$label == "Right-Cerebellum-Cortex"],
      "axial_1"
    )
  })
})


describe("suit atlas", {
  it("is a valid cerebellar ggseg_atlas", {
    expect_true(is_ggseg_atlas(suit()))
    expect_identical(atlas_name(suit()), "suit")
    expect_identical(atlas_type(suit()), "cerebellar")
    expect_s3_class(atlas_data(suit()), "ggseg_data_cerebellar")
  })

  it("has required core columns and several regions", {
    expect_true(all(
      c("hemi", "region", "label") %in% names(atlas_core(suit()))
    ))
    expect_gt(length(atlas_regions(suit())), 5)
  })

  it("stores 2D geometry as sf-optional polygons in the geom slot", {
    expect_true(is_atlas_polygon(suit()))
    expect_identical(atlas_geometry_type(suit()), "polygon")
    expect_null(atlas_data(suit())$sf)
    expect_s3_class(atlas_geom(suit()), "brain_polygons")
  })

  it("carries 3D vertices (lobules) and meshes (deep nuclei)", {
    expect_false(is.null(atlas_data(suit())$vertices))
    expect_false(is.null(atlas_data(suit())$meshes))
  })

  it("renders to sf on demand via atlas_sf()", {
    expect_s3_class(atlas_sf(suit()), "sf")
  })
})


describe("hippunfold atlas", {
  it("is a valid hippocampal ggseg_atlas", {
    expect_true(is_ggseg_atlas(hippunfold()))
    expect_true(is_hippocampal_atlas(hippunfold()))
    expect_identical(atlas_name(hippunfold()), "hippunfold")
    expect_identical(atlas_type(hippunfold()), "hippocampal")
    expect_s3_class(atlas_data(hippunfold()), "ggseg_data_hippocampal")
    expect_identical(atlas_template(hippunfold()), "hippunfold")
  })

  it("has the five HippUnfold subfields in each hemisphere", {
    core <- atlas_core(hippunfold())
    expect_setequal(core$hemi, c("left", "right"))
    expect_setequal(
      core$region,
      c("subiculum", "ca1", "ca2", "ca3", "ca4")
    )
    expect_identical(nrow(core), 10L)
    expect_length(atlas_palette(hippunfold()), 10L)
  })

  it("stores 2D geometry as sf-optional polygons in the geom slot", {
    expect_true(is_atlas_polygon(hippunfold()))
    expect_s3_class(atlas_geom(hippunfold()), "brain_polygons")
    expect_identical(unique(atlas_sf(hippunfold())$view), "flatmap")
  })

  it("indexes vertices that fit the bundled HippUnfold mesh", {
    idx <- unlist(atlas_vertices(hippunfold())$vertices)
    n <- nrow(get_hippocampal_mesh("lh")$vertices)
    expect_gte(min(idx), 0L)
    expect_lt(max(idx), n)
  })
})
