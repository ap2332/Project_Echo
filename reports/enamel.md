# Stair walls and rails · 1.4.19

[Before](../screenshots/Descent1418.mp4) · [After](../screenshots/Descent1419.mp4) · [Comparison](../screenshots/EnamelComparison.mp4) · [Frame 72](../screenshots/EnamelDetail.png)

At 2.4 seconds, check the posts above the landing and the paint below it. As the camera descends, bare plaster shows through the green paint. The warmer patches near the door contrast with cooler areas on the side walls. The posts no longer form bright white lines. Some now blend into the wall in shadow. Damage on both sides still follows the paint boundary too closely. The private reference at 12:31–12:38 has larger irregular gaps and more directional light.

The material uses wall coordinates for damp areas and chipped paint. A height gradient changes the surface normal at the edges. The rail material varies with height, surface direction and wear. The changes do not alter geometry, exposure or camera effects. The walk uses no combat input.

## Region measurements

[Samples](enamel_regions.csv) · [Analysis script](../tools/testing/enamel.py)

All 180 poses and gain samples match. Gain ranges from 1.00 to 1.38. It rises from 1.37849 to 1.37891 in frames 70–74. Use the original 720p recordings to avoid the extra scaling in the comparison. Luma uses decoded RGB on a 0–255 scale with weights 0.2126, 0.7152 and 0.0722. The first four rows average the statistics for frames 70–74. The last two rows use frame 72. The fixed rectangles include background. The last column measures mean absolute luma change between horizontal neighbors.

| Region | Mean luma | P05 | P95 | Mean red minus blue | Horizontal change |
|---|---:|---:|---:|---:|---:|
| West wall | 61.30 → 71.13 | 45.66 → 49.75 | 68.68 → 89.68 | −13.21 → −5.14 | 1.83 → 4.68 |
| East wall | 54.58 → 63.40 | 47.30 → 51.54 | 61.75 → 74.81 | −10.54 → −2.89 | 0.97 → 2.29 |
| East pier | 43.17 → 51.44 | 22.36 → 24.64 | 54.04 → 69.66 | −7.77 → −2.89 | 1.54 → 2.90 |
| Lobby floor | 108.74 → 108.69 | 93.08 → 93.25 | 125.60 → 125.47 | 7.11 → 7.05 | 1.25 → 1.29 |
| Post | 74.51 → 35.16 | 25.94 → 25.94 | 158.29 → 44.87 | −6.77 → −9.97 | 9.68 → 1.53 |
| Handrail | 55.35 → 48.02 | 36.37 → 36.37 | 84.52 → 66.37 | −12.16 → −9.76 | 1.85 → 1.81 |

## Elapsed time per frame in milliseconds

[Previous times](descent1418.csv) · [New times](descent1419.csv) · [Previous counters](descent1418.trace.csv) · [New counters](descent1419.trace.csv)

Godot 4.8 used Forward+ with llvmpipe on the CPU. No hardware GPU was available. Playback at 30 fps is fixed for these offline stereo recordings. Wall times include recording overhead. Frame 0 lacks a preceding frame. Frame 1 includes startup.

| Frames | Median before → after | P95 before → after | Maximum before → after |
|---|---:|---:|---:|
| 1–179 | 2878 → 2566 | 3708 → 3058 | 79660 → 79463 |
| 34–162 | 2871 → 2542 | 3396 → 2902 | 12172 → 3300 |

Frame 46 took 2,609 ms with the same 1,608 draws and 633,164 primitives as before. Frames 2 and 9 took 16,583 and 14,478 ms. The [previous replay](return.md) shows that times can change between runs. This comparison cannot establish a speedup or a fix for the stalls.

Run the analysis with FFmpeg and NumPy. Use a graphics display to record a new walk. Keep the first 180 frames.

```sh
python3 tools/testing/enamel.py
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/stairs.avi --script tests/descent.gd -- /tmp/stairs.csv --trace
```
