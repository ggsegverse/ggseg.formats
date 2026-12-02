describe("has_sf()", {
  it("returns a logical scalar", {
    expect_type(has_sf(), "logical")
    expect_length(has_sf(), 1)
  })

  it("reports FALSE when sf is not installed", {
    local_mocked_bindings(
      is_installed = function(...) FALSE,
      .package = "rlang"
    )
    expect_false(has_sf())
  })
})

describe("require_sf()", {
  it("returns invisible TRUE when sf is installed", {
    expect_invisible(require_sf("an operation"))
    expect_true(require_sf("an operation"))
  })

  it("aborts with a pointer to the polygon alternative when sf is missing", {
    local_mocked_bindings(has_sf = function() FALSE)
    expect_error(require_sf("atlas_sf()"), "sf")
    expect_error(require_sf("atlas_sf()"), "as_polygon_atlas")
  })

  it("shows the caller's own alternative in place of the default", {
    # The whole reason this is exported rather than copied: ggseg points at
    # `geom_brain()`, this package points at `as_polygon_atlas()`, and the
    # pointer is the only part that legitimately differs between them.
    local_mocked_bindings(has_sf = function() FALSE)
    expect_error(
      require_sf("brain_join()", "Or use {.fn geom_brain}."),
      "geom_brain"
    )
    expect_error(
      require_sf("brain_join()", "Or use {.fn geom_brain}."),
      "brain_join"
    )
  })

  it("keeps the default pointer when alternative is NULL", {
    local_mocked_bindings(has_sf = function() FALSE)
    expect_error(
      require_sf("atlas_sf()", alternative = NULL),
      "as_polygon_atlas"
    )
  })

  it("asks has_sf(), so mocking it is enough to exercise the no-sf path", {
    local_mocked_bindings(has_sf = function() FALSE)
    expect_error(require_sf("an operation"), "requires the")

    local_mocked_bindings(has_sf = function() TRUE)
    expect_true(require_sf("an operation"))
  })
})
