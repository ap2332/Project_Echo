# Worn markings at bay 02 · 1.3.17

[Before](../screenshots/ShoreAfter.mp4) · [After](../screenshots/MarkAfter.mp4) · [Side by side](../screenshots/MarkComparison.mp4) · [Regional samples](mark_regions.csv) · [Stencil samples](mark_stencil.csv)

At 6 seconds, inspect the broken edges of the yellow lines. At 8 seconds, look at the diagonal of the 2. The stencil loses paint along the curved wheel tracks. Local grain changes the roughness and color. The lane edges expose a dark substrate approximation. The asphalt, lighting, exposure and lens settings stay the same.

The reference at 12:15–12:48 shows an interior. It helps assess the scale of surface damage and the light from the windows. It gives no direct comparison for road paint. The reference has stronger broken shafts of light across the floor and more relief around damaged plaster. The distant trees in Echo still form a dense band.

## Light and color

The two source videos have 600 identical camera poses and gain samples. Gain at 0, 3, 4, 5.55, 6.88 and 9.83 seconds was 1.083, 1.380, 1.175, 0.999, 0.868 and 0.740.

| Region | Mean Y before → after | Mean R−B before → after | Y ≥ 250 before → after |
| --- | ---: | ---: | ---: |
| Wall, 3 s | 70.63 → 70.64 | −28.96 → −28.87 | 0% → 0% |
| Cloud opening | 219.29 → 219.29 | +11.57 → +11.58 | 9.94% → 10.14% |
| Tree crowns | 76.62 → 76.62 | +4.48 → +4.46 | 0% → 0% |
| Pavement | 118.50 → 118.26 | +10.56 → +10.40 | 0% → 0% |
| Far pool, 6–10 s | 110.95 → 110.90 | −3.02 → −3.15 | 0% → 0% |
| Full view | 115.75 → 115.64 | — | 0.1826% → 0.1814% |

Unless indicated, averages cover frames 300–539. The four additional ground rectangles cover frames 360–599. For each decoded RGB frame, Y = 0.2126R + 0.7152G + 0.0722B on an 8-bit scale. Negative R−B indicates more blue than red. Near-white counts cannot establish sensor clipping. Small shifts can result from video compression.

The 400 × 340 crop at (760, 660) covers the number from frame 360 through 480. For grayscale thresholds 170, 185 and 200, the median relative change in bright pixel count was −3.69%, −5.35% and −17.70%. At frame 480 it was −5.90%, −21.03% and −98.04%. The 95th percentile of absolute consecutive changes was 1.41, 1.47 and 4.36 percentage points. Tint strongly affects the high threshold. These counts cannot isolate missing paint or establish temporal stability.

## Offline frame times

[Before log](shore_after.csv) · [After log](mark_after.csv) · [Asphalt control](mark_control.csv)

| Run | Median ms | P95 ms | P99 ms | Maximum ms | Median 0–3 s | Median 5–9 s |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1.3.16 | 4074.59 | 5141.48 | 5968.09 | 20236.26 | 4450.72 | 3602.85 |
| 1.3.17 | 3332.91 | 4146.91 | 4542.22 | 19035.22 | 3873.68 | 2878.51 |

The median fell 18.2% across separate runs. Even the indoor section ran faster. The timing difference cannot establish a speedup from the paint change. The [1.3.8 investigation](cloud.md) did not isolate the earlier 26.8% increase.

A separate control checked the 13.8% increase in 1.3.16. We switched asphalt shaders at two fixed camera poses without an encoder. We fixed shader time at 8 seconds. Variant 0 used 1.3.15, variant 1 used 1.3.16 and variant 2 used constant material flags. After a warmup round, the orders were 012, 120 and 201. Each group skipped two frames and measured three. Each median uses nine frames with synchronous readback.

| Frame | 0 ms | 1 ms | 2 ms | Change 0 to 1 |
| --- | ---: | ---: | ---: | ---: |
| 374 | 2810.16 | 2798.40 | 2801.36 | −0.42% |
| 480 | 3012.00 | 3034.48 | 2801.96 | +0.75% |

The slowdown did not recur at these poses. Variant 2 helped at only one pose. Its mean absolute RGB differences from variant 1 were 3.07 and 3.14 levels in the lower crop. We kept variant 1. The cause of the full-route variation remains open.

## Reproduction

Follow the [environment capture procedure](sill.md#reproduction) at each tag. Godot 4.8 ran Forward+ on llvmpipe with two virtual CPUs, Low settings and FXAA. No hardware GPU was available. After five warmup frames, the camera held, turned and crossed the doorway. Frame times include synchronous readback. JPEG save time has its own column. H.264 encoding ran concurrently. Both 1920 × 1080 sources play for 10 seconds at 60 fps. Playback speed gives no measure of interactive performance.

Run `python3 tools/testing/mark.py` and `python3 tools/testing/stencil_check.py` with FFmpeg and NumPy from the repository root. Both Linux and Windows packages passed byte comparisons of the game data. Only the environment camera ran. Neither desktop build was launched.
