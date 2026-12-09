# How wrong are the usual stock estimates?

Summary of a study written in June 2018 (Khordad 1397) as part of this project. It compares three ways of estimating the wheat in a steel silo against the true volume of a known grain shape.

The grain profiles were **drawn, not measured**: cones, funnels, uneven piles and trenches of the kind seen when silos are filled and emptied. The true volume of each profile was computed exactly. Each method was then applied to the same profile.

## The methods

- **Stone-throwing.** Inspectors throw stones at the steel wall and listen for where the sound changes from hollow to dull. They count the wall rings below that point (about 0.9 m each) and compute a flat cylinder at that height.
- **Single-point sensor near the wall.** One height reading close to the wall, treated as a flat cylinder.
- **Single-point sensor near the centre.** One height reading close to the centre, treated as a flat cylinder.

## Results (volume error vs true volume)

| Profile | True volume (m³) | Stone-throwing | Single point, wall | Single point, centre |
|---|---|---|---|---|
| 1 | 951.4 | −0.2 % | −20.7 % | +84.4 % |
| 2 | 2,201.2 | −35.3 % | −8.7 % | +3.6 % |
| 3 | 1,530.4 | −37.9 % | −4.3 % | +14.7 % |
| 4 | 1,587.1 | +4.8 % | −1.2 % | +17.2 % |
| 5 | 1,492.4 | −20.4 % | −1.7 % | +17.2 % |
| 6 (symmetric cone) | 1,520.0 | −53.1 % | −24.1 % | +80.0 % |
| 7 (symmetric funnel) | 2,282.6 | +35.3 % | +16.1 % | −70.6 % |
| 7 with 60° bridging | 2,061.3 | +53.6 % | +29.2 % | −72.7 % |
| 7 with side-gate trench (about 300 m³ removed) | 1,760 | +75.0 % | +50.5 % | −61.9 % |

Cross-sections of the profiles are in [`media/sections/`](../media/sections/).

## Takeaway

Each method can be close on one shape and far off on the next. The sign of the error flips depending on whether the grain forms a cone or a funnel. The error is not a small calibration offset. The method simply cannot see the shape. That is the argument for scanning the whole surface.
