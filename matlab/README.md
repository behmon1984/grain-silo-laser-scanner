# MATLAB

- `original/`: scripts from the July 2017 field tests.
  - `viewANDvolume_org.m`: volume by convex hull (used for the published 2017 result) plus a revolved-profile volume.
  - `run_70deg.m`: removal-test figure (before/after, difference vs 29.3 t weighed).
  - `delaunay_surf.m` (BSD, Will Robertson), `stlVolume2.m`, `MeshgridPlot.m`, `solidCylinder.m`, `annotate_plot.m`.
  - `VatCalculator.m`: converts tilt-ring heights into x, y, z points and extends the last ring to the wall.
  - `*.fig`: saved MATLAB figures of the tilt-sweep reprocessing.
- `pangan-era/`: synthetic cone and inverted-cone point clouds (`create_cone.m`, `create_flipcone.m`) used to check the volume maths against known shapes.

Titles in `run_70deg.m` are Persian text in Windows-1256 encoding.
