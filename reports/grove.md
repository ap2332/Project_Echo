# Trees behind the south wall · 1.3.18

[Before](../screenshots/MarkAfter.mp4) · [After](../screenshots/GroveAfter.mp4) · [Side by side](../screenshots/GroveComparison.mp4)

Follow the lamp and chimney between 6 and 9 seconds. Lower trees expose more of the chimney. The tall crown above the lamp has a visible trunk and a gap on the right. The far right remains dense. The opening also makes the flat roof behind the fence easier to see.

Ten alders changed position and scale in three existing MultiMesh groups. The scene matches the growth factors and positions in the yard generator to within 0.000001. The number of trees, materials, lights, optics and exposure settings did not change. No new screen effect was applied.

The reference at 12:15–12:48 shows indoor light and surface wear. It provides no direct test for tree spacing. The close wall at 12:25 has thicker lifted paint. The bright openings at 12:46 cast stronger broken patterns on the floor. These differences remain. No blind viewer test has established visual parity.

## Offline timing

[Before log](mark_after.csv) · [After log](grove_after.csv) · [Earlier performance investigation](cloud.md)

| Version | Median ms | P95 ms | P99 ms | Max ms | Median 0–3 s | Median 5–9 s |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1.3.17 | 3332.91 | 4146.91 | 4542.22 | 19035.22 | 3873.68 | 2878.51 |
| 1.3.18 | 3480.54 | 5264.18 | 5851.96 | 6083.05 | 4632.03 | 2965.58 |

The median increased 4.4% overall, 19.6% indoors and 3.0% outside. The largest increase occurred before the tree line filled the view. The previous maximum was an outlier at frame 28. We kept all frames. The two runs cannot isolate the cost of the trees or explain the earlier 26.8% increase.

Godot 4.8 ran Forward+ with FXAA and the Low preset on llvmpipe with two virtual CPUs. No hardware GPU was available. Each 1920 × 1080 recording has 600 frames and plays for 10 seconds at 60 fps. Playback speed gives no estimate of interactive performance. The timer includes synchronous readback after five warmup frames. JPEG save time has a separate column. H.264 encoding ran concurrently. The comparison contains two 960 × 540 views.

The preliminary two-pose preview required termination after both images were saved. The separate full walk exited normally. Only the environment camera ran. Both desktop packages passed a byte comparison of their game data. Neither desktop build was launched.

## Exposure and color

[Regional samples](grove_regions.csv) · [Skyline samples](grove_outline.csv)

All 600 camera poses and gain values match. Gain at 0, 3, 4, 5.55, 6.88 and 9.83 seconds was 1.083, 1.380, 1.175, 0.999, 0.868 and 0.740. Y uses 0.2126R + 0.7152G + 0.0722B on decoded 8-bit RGB. Negative R−B indicates more blue than red. The fraction at Y ≥ 250 measures near-white output. It cannot establish clipping.

| Region | Mean Y before → after | Mean R−B before → after | Near white before → after |
| --- | ---: | ---: | ---: |
| Wall at 3 s | 70.64 → 70.68 | −28.87 → −28.86 | 0% → 0% |
| Cloud opening | 219.29 → 219.31 | +11.58 → +11.58 | 10.14% → 9.93% |
| Right crown | 76.62 → 78.84 | +4.46 → +4.51 | 0% → 0% |
| Grove at 6–10 s | 127.85 → 123.20 | +1.74 → +3.22 | 0% → 0% |
| Pavement | 118.26 → 118.26 | +10.40 → +10.41 | 0% → 0% |
| Full view | 115.64 → 115.23 | — | 0.1814% → 0.1783% |

Unless specified, averages use frames 300–539. Spatial standard deviation of R−B in the right crown rose from 7.55 to 8.82. Changes in the mix of surfaces inside a fixed rectangle and video compression affect these readings.

## Skyline and motion

The 570 × 388 crop starts at (880, 70). At each threshold, the test follows dark pixels connected to the bottom edge in eight directions. It measures the standard deviation of the top pixel heights across occupied columns. The table averages frames 360–599. Detached area counts disconnected groups of at least eight pixels. The lamp, chimney and clouds affect the results.

| Y threshold | Height SD in px before → after | Bright area before → after | Detached area in px before → after |
| --- | ---: | ---: | ---: |
| 115 | 48.92 → 73.39 | 53.03% → 48.26% | 1537 → 1069 |
| 127 | 55.46 → 74.23 | 49.83% → 44.21% | 182 → 109 |
| 139 | 56.64 → 74.02 | 47.65% → 41.11% | 271 → 337 |

The skyline has more height variation at all three thresholds. Taller crowns cover more sky overall despite the new local openings. The detached area result depends on the threshold. For the 35 consecutive pairs from frame 564 to 599, mean absolute Y change rose from 0.332 to 0.338. The mean of the per-pair 99th percentiles rose from 2.25 to 2.28. Wind and compression contribute to this small change.

Follow the [capture procedure](sill.md#reproduction) at each tag. Run `python3 tools/testing/grove.py` from the project root with NumPy, SciPy and FFmpeg to check the logs and regenerate the regional and skyline measurements.
