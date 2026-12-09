# LabVIEW

`current/3DScanner.lvproj` is the main project. Key VIs (roles described from their names and the project structure):

| VI | Role |
|---|---|
| `3DScanner.vi` | Main front panel and scan sequencer |
| `SensorCommunicator.vi`, `SendLoop.vi`, `Wait2Complete.vi` | RS-485 link to the head ([protocol](../docs/protocol.md)) |
| `Parse.vi`, `Checksum.vi` | Frame parsing and checksum |
| `Measure.vi`, `Measurement.vi` | Single reading and full scan loop |
| `VolumeCalculator.vi`, `Calculator.vi` | Hands the point cloud to the MATLAB code and shows the volume |
| `SymmetryPercent.vi` | Symmetry indicator of the grain surface |
| `Keypad.vi`, `indMarquee.vi`, `UserControls/` | Touch-panel UI pieces |
| `includes/WindowUtilities` | Small VB.NET helper for window handling |

`v2014/` is an earlier version of the same VIs, plus `Triangulation.vi`.

The NI Vision DLLs that the project references are not redistributed. Install NI Vision to open those parts.
