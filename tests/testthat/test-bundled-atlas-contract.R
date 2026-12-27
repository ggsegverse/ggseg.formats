# The bundled atlases are data: no code change can break them.

bundled_atlases <- function() {
  list(
    dk = dk(),
    aseg = aseg(),
    suit = suit(),
    tracula = tracula(),
    hippunfold = hippunfold()
  )
}

label_side <- function(labels) {
  sides <- rep(NA_character_, length(labels))
  sides[grepl("^(lh|left|l)[-_.]", labels, ignore.case = TRUE)] <- "left"
  sides[grepl("^(rh|right|r)[-_.]", labels, ignore.case = TRUE)] <- "right"
  sides
}

describe("bundled atlas laterality", {
  it("assigns every side-marked label to the hemisphere its label names", {
    for (nm in names(bundled_atlases())) {
      atlas <- bundled_atlases()[[nm]]
      labels <- atlas_labels(atlas)
      sides <- label_side(labels)
      marked <- !is.na(sides)
      expect_identical(
        atlas_hemi(atlas)[marked],
        sides[marked],
        info = nm
      )
    }
  })

  it("never assigns an unmarked label to a lateral hemisphere", {
    for (nm in names(bundled_atlases())) {
      atlas <- bundled_atlases()[[nm]]
      unmarked <- is.na(label_side(atlas_labels(atlas)))
      expect_false(
        any(atlas_hemi(atlas)[unmarked] %in% c("left", "right")),
        info = nm
      )
    }
  })

  it("uses only the closed hemisphere vocabulary", {
    for (nm in names(bundled_atlases())) {
      expect_true(
        all(
          atlas_hemi(bundled_atlases()[[nm]]) %in%
            c("left", "right", "midline", NA_character_)
        ),
        info = nm
      )
    }
  })
})

describe("bundled atlas keys", {
  it("keys every region on a unique, non-missing label", {
    for (nm in names(bundled_atlases())) {
      labels <- atlas_labels(bundled_atlases()[[nm]])
      expect_false(anyNA(labels), info = nm)
      expect_false(any(labels == ""), info = nm)
      expect_identical(anyDuplicated(labels), 0L, info = nm)
    }
  })

  it("names every palette entry after a label the atlas carries", {
    for (nm in names(bundled_atlases())) {
      atlas <- bundled_atlases()[[nm]]
      palette <- atlas_palette(atlas)
      if (is.null(palette) || !length(palette)) {
        next
      }
      expect_true(all(names(palette) %in% atlas_labels(atlas)), info = nm)
    }
  })

  it("draws only labels the atlas owns or declares as context", {
    for (nm in names(bundled_atlases())) {
      atlas <- bundled_atlases()[[nm]]
      geom <- atlas_geom(atlas)
      if (is.null(geom)) {
        next
      }
      expect_identical(
        setdiff(unique(geom$label), atlas_labels(atlas)),
        as.character(atlas_context(atlas)),
        info = nm
      )
    }
  })
})


# An L/R mirror is the one geometry defect that must never ship: it relabels
# anatomy rather than nudging it, and it survives every other assertion here.
# A reflection preserves region counts, labels, palettes, view names and point
# counts, so the `print.brain_polygons()` snapshot cannot see one either.

geometry_mean_x <- function(atlas) {
  data <- atlas_slot(atlas, "data")
  if (!is.null(data$meshes)) {
    return(stats::setNames(
      vapply(data$meshes$mesh, function(m) mean(m$vertices$x), numeric(1)),
      data$meshes$label
    ))
  }
  if (!is.null(data$centerlines)) {
    return(stats::setNames(
      vapply(data$centerlines$points, function(p) mean(p[, 1]), numeric(1)),
      data$centerlines$label
    ))
  }
  # Cortical atlases hold vertex indices into a shared mesh, so they have no
  # geometry of their own to mirror.
  NULL
}

describe("bundled atlas orientation", {
  it("puts lateral 3D geometry on the side of x = 0 its hemisphere names", {
    for (nm in names(bundled_atlases())) {
      atlas <- bundled_atlases()[[nm]]
      mean_x <- geometry_mean_x(atlas)
      if (is.null(mean_x)) {
        next
      }
      core <- atlas_core(atlas)
      hemi <- core$hemi[match(names(mean_x), core$label)]
      lateral <- hemi %in% c("left", "right")
      expect_gt(sum(lateral), 0L)
      expect_identical(
        unname(ifelse(mean_x[lateral] < 0, "left", "right")),
        hemi[lateral],
        info = nm
      )
    }
  })

  it("draws each view with the left hemisphere left of the right", {
    # suit is excluded: it is imported from ggsegSUIT rather than built here,
    # and its `nuclei` view draws right lateral of left -- the reverse of its
    # own flatmap view and of its own correctly oriented 3D meshes. That is a
    # defect to fix in ggsegSUIT, not a convention to encode here.
    built_here <- c("dk", "aseg", "tracula", "hippunfold")
    for (nm in built_here) {
      atlas <- bundled_atlases()[[nm]]
      core <- atlas_core(atlas)
      drawn <- polygons_unnest(atlas_polygons(atlas))
      drawn$hemi <- core$hemi[match(drawn$label, core$label)]
      drawn <- drawn[drawn$hemi %in% c("left", "right"), ]

      both <- vapply(
        split(drawn$hemi, drawn$view),
        function(h) all(c("left", "right") %in% h),
        logical(1)
      )
      expect_gt(sum(both), 0L)
      for (view in names(both)[both]) {
        panel <- drawn[drawn$view == view, ]
        expect_lt(
          mean(panel$x[panel$hemi == "left"]),
          mean(panel$x[panel$hemi == "right"]),
          label = paste(nm, view)
        )
      }
    }
  })
})
