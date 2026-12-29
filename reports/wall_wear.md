# Water stains and scuffs · 1.4.20

[Before](../screenshots/Descent1419.mp4) · [After](../screenshots/Descent1420.mp4) · [Comparison](../screenshots/WallWearComparison.mp4) · [Frame 99](../screenshots/WallWearDetail.png)

Look at the right wall at 2.4 seconds. Cool light grazes a vertical stain below the landing. At 3.3 seconds the marks on the left are low on the green paint. The two sides used to share a continuous strip of worn paint. The west joint now feeds a widening stain. The east wall has a separate abrasion pattern near the last steps.

The material approximates diffuse light on the west wall and a reflection on the window side of the rails. It uses world positions and face normals. The exposure and camera effects stay unchanged. The post reflection is subtle. Some posts still blend into the upper wall. Compared with the private reference at 12:31–12:38, the opening still has a regular outline and the shadows on the landing are softer.

## Region measurements

[Raw samples](wall_wear_regions.csv) · [Region definitions](../tools/testing/wall_wear.py) · [Shared checks](../tools/testing/enamel.py)

Both stereo recordings contain 180 matching poses and gain samples. Gain ranges from 1.00 to 1.38. At frames 70–74 it rises from 1.37849 to 1.37891. The measurements use the original 720p recordings and decoded RGB on a 0–255 scale. Luma weights are 0.2126, 0.7152 and 0.0722. Each row averages per-frame statistics. Fixed rectangles include background.

| Area and frames | Mean luma | P05 | P95 | Mean red minus blue |
|---|---:|---:|---:|---:|
| West wall, 70–74 | 71.13 → 90.24 | 49.75 → 58.74 | 89.68 → 116.84 | −5.14 → −16.38 |
| East wall, 70–74 | 63.40 → 62.01 | 51.54 → 52.52 | 74.81 → 69.76 | −2.89 → −4.37 |
| Lobby floor, 70–74 | 108.69 → 108.76 | 93.25 → 93.12 | 125.47 → 125.33 | 7.05 → 7.02 |
| Post, 72 | 35.16 → 35.96 | 25.94 → 25.94 | 44.87 → 45.29 | −9.97 → −10.37 |
| Handrail, 72 | 48.02 → 50.12 | 36.37 → 37.30 | 66.37 → 67.02 | −9.76 → −12.53 |
| East lower paint, 98–100 | 38.36 → 42.42 | 32.42 → 33.34 | 48.55 → 50.64 | −7.59 → −3.67 |
| West lower paint, 98–100 | 39.48 → 38.62 | 32.27 → 31.11 | 50.24 → 49.37 | −5.61 → −8.42 |

## Elapsed time per frame in milliseconds

[Previous times](descent1419.csv) · [New times](descent1420.csv) · [Previous counters](descent1419.trace.csv) · [New counters](descent1420.trace.csv)

Godot 4.8 used Forward+ with llvmpipe on the CPU. No hardware GPU was available. The 30 fps rate controls offline playback. Wall times include recording overhead. Frame 0 lacks a preceding frame. The first interval includes startup.

| Frames | Median before → after | P95 before → after | Maximum before → after |
|---|---:|---:|---:|
| 1–179 | 2566 → 2704 | 3058 → 3466 | 79463 → 69700 |
| 2–33 | 2676 → 2751 | 14251 → 14299 | 16583 → 15329 |
| 34–162 | 2542 → 2704 | 2902 → 3369 | 3300 → 3933 |

Both runs exceeded ten seconds at frames 1, 2, 3, 5 and 9. At frame 46 the elapsed time rose from 2,609 to 2,666 ms. Both samples show 1,608 draw calls and 633,164 primitives. The median during movement increased by 6.3%. Separate runs cannot isolate the cost of the material.

Use NumPy and FFmpeg for the checks. The second command needs a graphics display. Keep the first 180 frames of the new movie.

```sh
python3 tools/testing/wall_wear.py
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/stairs.avi --script tests/descent.gd -- /tmp/stairs.csv --trace
```
