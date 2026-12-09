# Data notes

All `.mat` files are MATLAB v5 and load with `scipy.io.loadmat`. Coordinates are metres. The origin is the silo axis at floor level, and `z` is the height of the grain surface.

Silo constants used everywhere: radius `r_max = 9.165`, sensor height `z_max = 16.81`.

## Dates

File and folder names use the Iranian (Jalali) calendar:

| Name | Gregorian |
|---|---|
| 96-04-12 | 2017-07-03 |
| 96-04-31 | 2017-07-22 |
| 96-05-01 | 2017-07-23 |

## Variables

| Variable | Meaning |
|---|---|
| `X`, `Y`, `Z` | Measured points. Ray by ray: `dia_count` points per pan angle, 72 pan angles. |
| `dia_count` | Points per ray (tilt rings plus the wall point). Point `dia_count` of the first ray is the wall edge. |
| `Xs/Ys/Zs`, `Xr/Yr/Zr` | Removal test: before ("settle") and after ("removal") scans. |
| `x2/y2/z2` | `X/Y/Z` plus Delaunay triangle centroids, used for plotting only, **not measured**. |
| `xc/yc/zc`, `Xc/Yc/Zc` | Cylinder mesh used for plotting the silo wall. |
| `tri`, `DT` | Triangulations saved from the MATLAB session. |

## File names

`raw-scans/` names look like `2 t-2737-70deg.mat`: sequence number, a letter, a tonnage figure from the time, and the maximum tilt angle, sometimes followed by `(Under)`, `(Over)` or `_OK`.

The tonnage method and the meaning of the `t`/`v` letter and of the `Under`/`Over`/`OK` tags are not documented. [`python/reproduce.py`](../python/reproduce.py) recomputes every scan with one consistent method instead.

The `Edited…` files in `removal-test/` are hand-corrected copies of the same scans, and what was corrected is not recorded. `manual-edits/` holds a scan from 2017-07-03 and a copy with a hole inserted by hand (`*(holeinsert).xls`), presumably to test the volume code on a known change.

`tilt-sweep/` holds earlier processing runs named 40–65. Their points reach well past the 9.165 m wall, and their purpose is not recorded.
