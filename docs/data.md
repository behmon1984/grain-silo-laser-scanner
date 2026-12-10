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
| `X`, `Y`, `Z` | Measured points. Ray by ray: `dia_count` points per pan angle, 72 pan angles. The last point of each ray is not measured: it is extrapolated to the wall (`r = 9.165`). |
| `dia_count` | Points per ray (tilt rings plus the wall point). Point `dia_count` of the first ray is the wall edge. |
| `Xs/Ys/Zs`, `Xr/Yr/Zr` | Removal test: before ("settle") and after ("removal") scans. |
| `x2/y2/z2` | `X/Y/Z` plus Delaunay triangle centroids, used for plotting only, **not measured**. |
| `xc/yc/zc`, `Xc/Yc/Zc` | Cylinder mesh used for plotting the silo wall. |
| `tri`, `DT` | Triangulations saved from the MATLAB session. |

## Raw readings

The files store computed coordinates, not the laser distances and head angles. The raw
readings can be recovered exactly: every measured point lies on the 5° tilt and 5° pan grid
(to within 1e-14°), and the distance `vat = (z_max − Z) / cos(tilt)` comes out at whole
millimetres, the resolution of the laser meter. [`matlab/original/VatCalculator.m`](../matlab/original/VatCalculator.m)
does the same inversion.

## Removal-test files

The removal-test scans are two of the nine scans of 22 July 2017, with every `Z` lowered by
exactly 1.000 m (x and y unchanged). A uniform shift does not change the volume difference.

| Removal-test variable | Same as raw scan | File saved |
|---|---|---|
| `Xs/Ys/Zs`, `settle-70deg.mat` ("before") | `7 v-2755-70deg.mat` | 2017-07-22 13:33 |
| `Xr/Yr/Zr`, `removal-70deg.mat` ("after") | `2 t-2737-70deg.mat` | 2017-07-22 13:03 |

The "after" scan was saved 30 minutes before the "before" scan. Either the file times do not
match the scan times, or the wheat was loaded in between, not drawn out. The size of the
change is the same either way, but the archive does not settle the direction. The `t` scans
(1–5) were saved at 12:58–13:08 and the `v` scans (6–8) at 13:31–13:37.

## Density

Density was typed into the LabVIEW program at measurement time and was not saved. The
tonnages in the file names fit 0.75 t/m³ (see below); the MATLAB analysis of 23–26 July
used 0.85 t/m³. Both values were applied to the same scans of the same stock on consecutive
days, so the difference is not a change in the wheat. It is two assumed values, and neither
was measured.

## File names

`raw-scans/` names look like `2 t-2737-70deg.mat`: sequence number, a letter, a tonnage figure from the time, and the maximum tilt angle, sometimes followed by `(Under)`, `(Over)` or `_OK`.

The tonnage is the LabVIEW sector integral at 0.75 t/m³ for 6 of the 9 scans ([labview-readout.md](labview-readout.md)). The meaning of the `t`/`v` letter and of the `Under`/`Over`/`OK` tags is not documented. [`python/reproduce.py`](../python/reproduce.py) recomputes every scan with one consistent method instead.

The `Edited…` files in `removal-test/` are hand-corrected copies of the same scans, and what was corrected is not recorded. `manual-edits/` holds a scan from 2017-07-03 and a copy with a hole inserted by hand (`*(holeinsert).xls`), presumably to test the volume code on a known change.

`tilt-sweep/` holds earlier processing runs named 40–65. Their points reach well past the 9.165 m wall, and their purpose is not recorded.
