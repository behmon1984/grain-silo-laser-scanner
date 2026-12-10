# Grain Silo Laser Scanner (2015–2018)

An unfinished research project: measuring how much wheat is in a steel grain silo by scanning the whole grain surface with a laser from the roof, instead of trusting a single height reading.

![Zoom from the site to one silo, with the scanner on the roof](media/zoom-to-silo.gif)

This repository is the archive of that project: the LabVIEW control software, the MATLAB volume code, the real point clouds from field tests in July 2017, the electronics for the last prototype, and an honest re-analysis of the results done in 2026. It never became a product. It is published to show the engineering path and what the data does and does not prove.

## The problem

A typical steel silo in Golestan province, Iran, holds about 3,500 t of wheat. It is 18.33 m across, with an 11.83 m cylinder and 16.81 m to the top of the roof. The grain surface is never flat. Filling forms a cone under the inlet. Emptying through the centre gate forms a funnel. Opening the side gates later cuts a trench, and wheat that sticks together ("bridging") can stand at 60°.

At the time, stock was estimated in three ways:

1. Empty the silo and weigh everything.
2. Climb in and estimate by eye.
3. **Throw stones at the wall.** An inspector throws stones at the steel wall and listens for where the sound changes. They count the wall rings below that point (about 0.9 m each) and treat the silo as a flat cylinder at that height.

Single-point level sensors on the roof or wall do the same thing in electronic form: one height, one flat cylinder. A 2018 study in this project put the three methods side by side on drawn grain profiles. Stone-throwing was off by −53 % to +75 %. A single sensor near the wall was off by −24 % to +50 %, and one near the centre by −73 % to +84 %. See [docs/traditional-methods.md](docs/traditional-methods.md).

The conclusion was that no single point can give the volume. You have to measure the whole surface, and do it fast, before the next load goes in or out.

## Four generations

| # | Idea | What happened |
|---|------|---------------|
| 1 | **Electromechanical plumb bob.** A motor lowers a weight on a steel cable from the roof. When the weight lands on the grain, its load leaves the cable. A spring arm detects this and stops the motor at once. The cable runs over a pulley with an encoder, so the paid-out length gives the distance to the grain. | My own design ([Mizan](https://github.com/behmon1984/mizan-flour-silo-level-meter): SolidWorks mechanics, Delta PLC). After several attempts it still did not reach the accuracy I wanted. I then found that **Pangan Electronic** had built the same kind of device, borrowed one of their units (without drawings or documents), tested it and returned it. Both were slow and measured one point. Mizan later became [a level meter](https://github.com/behmon1984/mizan-flour-silo-level-meter) for dusty flour silos. |
| 2 | **Plumb bob on a rail.** Carry the whole unit along a lead screw across the radius and measure at several points. | Never built. The unit was too heavy for a roof-mounted lead screw. |
| 3 | **Pan-tilt laser scanner.** Pangan Electronic built the head. A laser distance meter sits in an arm that tilts up and down. The arm is fixed to a cylinder that pans about 355°. A controller board takes angle and move commands from the PC over RS-485 and returns distances ([protocol](docs/protocol.md)). | Installed on a silo and tested several times in July 2017. All field data in this repo comes from this head. |
| 4 | **Speed-dome mechanism plus BeagleBone Black.** The pan-tilt mechanism and boards of a CCTV speed-dome housing, bought from China without the camera, with the laser meter inside. A BeagleBone Black with a custom hat drives the stepper motors. | Hardware designed and built ([hardware/](hardware/)). The BeagleBone software is not in this archive. |

The software for generations 3 and 4 is a LabVIEW application ([labview/](labview/)). It drives the head and collects the points. It also has two volume calculations of its own: a sector integral in LabVIEW MathScript, and a convex hull in a node that calls MATLAB. Both were recovered from the binary VIs in 2026 ([docs/labview-readout.md](docs/labview-readout.md)).

## How a scan works

![Scan geometry](media/figures/scan-geometry.png)

The head sits at the centre of the roof. For each pan angle (0° to 355° in 5° steps, 72 positions), it sweeps the tilt from straight down out to 65–80° in 5° steps and reads the distance at each step. Each reading becomes an (x, y, z) point on the grain. The last ring is extended linearly to the wall.

A full scan is **936 to 1,152 measured points**, depending on the maximum tilt. The MATLAB code then adds Delaunay centroids for smoother plots, which brings the count to about 2,800–3,200. Those extra points are interpolated, not measured.

The surface is triangulated, and the volume is the grain above the wall-edge height plus a full cylinder below it.

## Field results

### Removal test, 22 July 2017

The silo was scanned, **29.3 t of wheat was moved through the weighbridge**, and the silo was scanned again. The 2017 analysis treats it as a removal. The two scans are scans 7 and 2 of the nine taken that day, and their file times suggest the 29.3 t may have been loaded back in rather than drawn out. Nobody remembers which ([docs/data.md](docs/data.md#removal-test-files)). The size of the change, and so every error figure below, is the same either way. The 2017 code converted volume to mass at 0.85 t/m³:

![Original 2017 result](media/figures/removal-test-original.png)

> 3,425.26 m³ → 3,393.01 m³, so 27.42 t removed against 29.3 t weighed: **−6.43 %**.

[python/reproduce.py](python/reproduce.py) re-runs this from the original `.mat` files and gets exactly the same numbers. It also runs two other volume methods on the same two scans. One of them, the sector integral, is the one built into the 2017 LabVIEW field software:

| Data | Method | Removed (t) | Error vs 29.3 t |
|------|--------|-------------|-----------------|
| raw | convex hull (2017 MATLAB analysis) | 27.42 | −6.4 % |
| raw | height-field integral (2026) | 20.08 | −31.5 % |
| raw | sector integral (2017 LabVIEW software) | 20.15 | −31.2 % |
| "edited" | convex hull | 37.80 | +29.0 % |
| "edited" | height-field integral | 32.15 | +9.7 % |
| "edited" | sector integral | 31.45 | +7.3 % |

So the field software itself held two answers to the same test, about 27 t and about 20 t. The chart below shows the convex-hull and height-field results.

![Sensitivity](media/figures/removal-test-sensitivity.png)

The 2017 figure of about 6 % is real, but it should not be read as the scanner's accuracy. 29.3 t is the difference between two scans of about 2,900 t each, so a 1 % error in either scan is as large as the whole signal. A convex hull also bridges over any dip in the surface, while a height-field integral follows it.

The removal test can't tell which method is right. It shows that one weighed test is not enough to claim an accuracy figure. The "edited" files are modified copies of the same two scans. What was changed was not recorded, and nobody remembers it today.

### Repeated scans on 22 July 2017

Nine scans were taken the same day with different maximum tilt angles. Recomputed with the same code, the inventory estimates range from **3,074 t to 3,306 t**, a spread of about ±3.6 %. That assumes no wheat moved between scans, which the notes don't confirm.

The tonnages in the original file names (for example `2 t-2737-70deg`) are lower. They come from the LabVIEW sector integral at 0.75 t/m³: that reproduces 6 of the 9 file names to within 0.5 t. `0Origin 3225`, `3 t-2936` and `4 t-2932` don't match, and the reason is unknown. So the archive itself uses two densities, 0.75 and 0.85 t/m³, on the same scans of the same stock. Density was typed in, not measured, and that 13 % gap is larger than the 6.4 % error above. The 0.75 is inferred from the fit, not read from the VI.

![Before and after surfaces](media/figures/removal-test-surfaces.png)

## What I would do differently today

- **Do many weighed tests, not one.** Accuracy needs to come from repeated fill and removal tests against the weighbridge, with known density. One test only gives an anecdote.
- **Report uncertainty, not a single number.** Show scan-to-scan spread, method spread and density uncertainty next to every result.
- **Use a better sensor.** Cheap multi-zone time-of-flight and small LiDAR units now do in seconds what a pan-tilt head did in minutes. Dust is still the hard part.
- **Fewer moving parts on the roof.** Generation 2 died of weight and generation 4 used an off-the-shelf mechanism. The mechanics were always the bottleneck, not the maths.
- **Use version control from day one.** Half of this archive is `New folder`, `Edited…`, `…_OK` and `Backup (1) of…`.

## Repository layout

```
labview/current/      LabVIEW 3DScanner project (main VI, comms, parsing, volume calculator)
labview/v2014/        earlier version of the same VIs (LabVIEW 2014; current/ is LabVIEW 2016)
matlab/original/      2017 field-test scripts (Delaunay, volume, plots)
matlab/pangan-era/    synthetic cone / funnel point clouds used to test the maths
data/raw-scans/       9 field scans, 22 July 2017 (.mat)
data/removal-test/    before/after scans of the 29.3 t removal test
data/tilt-sweep/      earlier processing runs labelled 40–65 deg (points reach past the wall; purpose not recorded)
data/manual-edits/    a 2017-07-03 scan and a copy with a "hole" inserted by hand
data/csv/             every scan above as plain x,y,z CSV (generated)
hardware/             Altium projects and Gerbers: BeagleBone Black hat, isolators, power supply, PTZ boards
python/               reproduce.py: re-runs the volume calculations and makes the figures
media/                site animations, renders, cross-section drawings, figures
docs/                 traditional-methods study, RS-485 protocol, data notes, LabVIEW readout
```

## Run it

```bash
pip install -r python/requirements.txt
python python/reproduce.py --figures --csv
```

`labview/v2014/` opens in LabVIEW 2014 or later, `labview/current/` in LabVIEW 2016 or later. Without LabVIEW, [docs/labview-readout.md](docs/labview-readout.md) lists what each VI calls, its labels and the full MathScript source, extracted with [pylabview](https://github.com/mefistotelis/pylabview). The top-level `3DScanner.vi` could not be read that way.

## Still to come

- Photos and video of the generation-3 and generation-4 heads. Both units still exist.
- Block-diagram screenshots of the LabVIEW application.

## Credits and licences

- **Pangan Electronic** lent a unit of their electromechanical level gauge for testing during generation 1, and designed and built the generation-3 pan-tilt head and its controller board. Their CAD files are not included.
- `matlab/original/delaunay_surf.m` is © 2015 Will Robertson, under the BSD licence in its header.
- `matlab/original/stlVolume2.m` is adapted from the divergence-theorem volume function on MATLAB File Exchange.
- The BeagleBone Black footprint and schematic library in `hardware/` come from the BeagleBoard.org reference design (CC BY-SA 3.0).
- The site animations and renders use satellite imagery from a public map service, captured in 2017, as the background.

Licensing of this repository:
- Code (`labview/`, `matlab/`, `python/`): [MIT](LICENSE).
- Data, documents and media: [CC BY 4.0](LICENSE-CC-BY-4.0.md).
- `hardware/`: CC BY-SA 3.0, to match the BeagleBone reference design it builds on.

Behrang Montazerzohour, design, software and analysis, 2015–2018. Archive and re-analysis, 2026.
