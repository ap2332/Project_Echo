# Beyond the south wall · 1.3.22

[Before](../screenshots/CargoAfter.mp4) · [After](../screenshots/MillAfter.mp4) · [Comparison](../screenshots/MillComparison.mp4) · [Regional data](mill_regions.csv)

![The south works at 5.55 and 9.25 seconds](../screenshots/MillDetail.png)

Three branching trees now stand at different depths outside the south fence. Watch them cross the factory windows as the camera approaches the yard. Roof vents and downpipes add depth. Panel joints, dirt and a band of windows vary the color and roughness of the wall. The glass uses a simulated sky tint. The finest twig tips still break up against bright clouds. The existing alders retain similar leaf clusters. The supplied indoor reference at 12:15–12:48 shows local reflections and surface wear. It does not supply a matched view of this yard.

## Exposure and tone

All 600 positions, angles and gain values match. Gain at 0, 3, 4, 5.55, 6.88 and 9.83 seconds was 1.083, 1.380, 1.175, 0.999, 0.868 and 0.740. Each pair shows 1.3.21 → 1.3.22. Y uses 0.2126 R + 0.7152 G + 0.0722 B on decoded 8-bit RGB. Values average the frame statistics in fixed rectangles that include changes in visibility.

| Region | Frames | Mean Y | P05–P95 Y | Mean R − B |
|---|---|---|---|---|
| Window band | 300–599 | 70.29 → 81.21 | 63–88 → 60–128 | −7.43 → −6.23 |
| Wall and branches | 300–599 | 133.65 → 121.60 | 65–209 → 61–206 | −10.81 → −9.49 |
| Sky opening | 300–539 | 219.30 → 219.29 | 172–251 → 172–251 | 11.51 → 11.63 |
| Crown | 300–539 | 78.84 → 79.05 | 60–101 → 60–102 | 4.50 → 4.53 |
| Pavement | 300–539 | 118.26 → 118.26 | 94–170 → 94–170 | 10.41 → 10.39 |

Over frames 300–539 the full view averaged 115.23 → 115.14. Near-white coverage (Y ≥ 250) was 0.177% → 0.180% overall and 9.68% → 9.90% in the sky opening. This measure cannot establish clipping.

## Offline recording

| Frame time (ms) | Median | P95 | P99 | Maximum | Median 0–3 s | Median 5–9 s |
|---|---:|---:|---:|---:|---:|---:|
| [1.3.21](cargo_after.csv) | 3522 | 5467 | 6292 | 7009 | 4885 | 3044 |
| [1.3.22](mill_after.csv) | 3849 | 5740 | 6861 | 10196 | 4795 | 3337 |

The median rose 9.3%. The two runs cannot isolate the cost of the new geometry from host load. See the [earlier 26.8% investigation](cloud.md). No hardware GPU was available. Godot 4.8 ran Forward+ Low with FXAA at scale 1 on llvmpipe with two virtual CPUs. Frame time includes synchronous readback after five warmup frames. JPEG save time is separate. H.264 encoding ran concurrently. The silent 1080p captures play for 10 seconds at 60 fps. The comparison has two 960 × 540 views. The preliminary preview was stopped after it saved both stills. The full capture exited normally. Only the environment camera ran. Both packages passed a byte comparison of game data.

Follow the [capture procedure](sill.md#reproduction) and run `python3 tools/testing/mill.py` with NumPy and FFmpeg.
