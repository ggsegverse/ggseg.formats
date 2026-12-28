# ggseg.formats: Brain Atlas Data Structures for the 'ggsegverse' Ecosystem

Provides the 'ggseg_atlas' class, built on 'S7', used across the
'ggsegverse' ecosystem for 2D and 3D brain visualisation. Ships five
bundled atlases ('Desikan-Killiany', 'FreeSurfer' 'aseg', 'TRACULA',
'SUIT', 'HippUnfold') and functions for querying, subsetting, renaming,
and enriching atlas objects. Also includes readers for 'FreeSurfer'
statistics files.

## Where the coordinates sit

No atlas stores world coordinates, and nothing in an atlas is meant to
be measured. Each kind of geometry sits in its own frame.

- 2D geometry
  ([`atlas_geom()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_geom.md))
  is in display units, not millimetres. Every view is centred on its own
  bounding box and the views are then packed side by side, so `x` and
  `y` describe a layout rather than anatomy. Cortical views come from an
  orthographic projection of an inflated surface; the rest from a
  rasterised voxel projection, where one unit is one voxel of the source
  volume.

- Subcortical meshes, and the deep-nuclei meshes a volume-built
  cerebellar atlas carries
  ([`atlas_meshes()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_meshes.md)),
  keep the source volume's own world millimetres. They are deliberately
  left where the volume put them.

- Tract centerlines
  ([`atlas_centerlines()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_centerlines.md))
  are translated onto their own collective centroid, and that
  translation is not kept anywhere in the atlas, so it cannot be undone
  from the object.

- Cortical, cerebellar and hippocampal surface geometry
  ([`atlas_vertices()`](https://ggsegverse.github.io/ggseg.formats/reference/atlas_vertices.md))
  is vertex indices into a shared surface, not coordinates at all.

The consequence worth knowing is that a frame belongs to one atlas. Two
atlases of different types need not line up in a single scene, and a
tract atlas will not line up against a reference surface. Nothing in the
ecosystem draws either combination today, so this is a limit on what the
coordinates mean, not a fault you can currently see in a plot.

Orientation is a different matter and is not slack: handedness is
checked when an atlas is built, and a mirrored atlas is a bug. See
`?ggseg.extra` for what the atlases are for, and why a 3D plot draws a
reference surface rather than the brain the parcellation came from.

## See also

Useful links:

- <https://github.com/ggsegverse/ggseg.formats>

- <https://ggsegverse.github.io/ggseg.formats/>

- Report bugs at <https://github.com/ggsegverse/ggseg.formats/issues>

## Author

**Maintainer**: Athanasia Mo Mowinckel <a.m.mowinckel@psykologi.uio.no>
([ORCID](https://orcid.org/0000-0002-5756-0223))

Authors:

- Athanasia Mo Mowinckel <a.m.mowinckel@psykologi.uio.no>
  ([ORCID](https://orcid.org/0000-0002-5756-0223))

Other contributors:

- Center for Lifespan Changes in Brain and Cognition (LCBC), University
  of Oslo \[copyright holder\]

- Khan Computational Imaging Lab (HippUnfold template meshes and
  subfield labels (MIT)) \[copyright holder\]
