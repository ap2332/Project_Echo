# Cracked paint at the loading doors · 1.3.19

[Before](../screenshots/GroveAfter.mp4) · [After](../screenshots/LiftAfter.mp4) · [Side by side](../screenshots/LiftComparison.mp4)

![Full resolution crops at 3 and 4 seconds. The earlier version is on the left.](../screenshots/LiftDetail.png)

At 3 seconds, look between the two open doors. At 4 seconds, follow the blue paint beside the right edge of the opening. The shader varies the surface normal, roughness, occlusion and reflected light along the cracks. It uses wall coordinates. It leaves the mesh, optics, camera and lights unchanged.

The reference at 12:25.53 shows pale flakes with raised edges. The first two previews of Echo had small marks that blended into the existing grain. Larger patches with less distortion remain visible during the turn. The result has limits. The dark lines are prominent, the damaged areas sit at similar heights and the raised edges have no physical silhouette. The broken light across the floor at 12:46 in the reference remains stronger. There was no blind viewer test.

## Local contrast

[Edge data](lift_edges.csv) · [Exposure and regional color](lift_regions.csv)

For each crop, the test averages absolute grayscale differences over horizontal and vertical pixel pairs. The columns give the distance between pixels. The numbers describe local contrast. They cannot establish realism.

| Area | 1 px before → after | 4 px before → after | 12 px before → after |
| --- | ---: | ---: | ---: |
| Stationary wall, frames 0–71 | 3.23 → 4.05 | 5.63 → 7.50 | 6.88 → 8.59 |
| Blue paint at 3 s | 2.64 → 3.20 | 5.16 → 7.00 | 7.48 → 9.51 |
| Shaded wall at 3 s | 2.54 → 2.49 | 3.64 → 3.72 | 5.08 → 5.19 |
| Beside the jamb at 4 s | 3.33 → 4.54 | 7.51 → 11.20 | 10.49 → 14.10 |
| Far blue paint at 4 s | 2.36 → 2.51 | 3.92 → 4.15 | 5.08 → 5.32 |

The mean absolute change between consecutive stationary frames fell from 0.593 to 0.576. Exposure adaptation and compression also contribute to that measure. The 4 px difference beside the jamb increased 49%. The same measure in the shaded wall increased 2%.

## Exposure and tone

All 600 poses and gains match. Gain at 0, 3, 4, 5.55, 6.88 and 9.83 seconds was 1.083, 1.380, 1.175, 0.999, 0.868 and 0.740. Y uses 0.2126R + 0.7152G + 0.0722B on decoded 8-bit RGB. Negative R−B indicates more blue than red. Near white means Y ≥ 250. This threshold cannot establish clipping. Outdoor averages cover frames 300–539.

| Area | Mean Y before → after | Mean R−B before → after | Near white before → after |
| --- | ---: | ---: | ---: |
| Blue paint at 3 s | 79.68 → 74.44 | −34.91 → −33.65 | 0% → 0% |
| Shaded wall at 3 s | 55.28 → 55.11 | −28.25 → −28.21 | 0% → 0% |
| Beside the jamb at 4 s | 85.65 → 78.82 | −27.57 → −25.83 | 0% → 0% |
| Cloud opening | 219.31 → 219.29 | +11.58 → +11.46 | 9.93% → 9.84% |
| Pavement | 118.26 → 118.26 | +10.41 → +10.41 | 0% → 0% |
| Full outdoor view | 115.225 → 115.224 | — | 0.1783% → 0.1772% |

## Offline capture

[Before log](grove_after.csv) · [After log](lift_after.csv) · [Earlier timing investigation](cloud.md)

| Version | Median ms | P95 ms | P99 ms | Maximum ms | Median 0–3 s | Median 5–9 s |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1.3.18 | 3480.54 | 5264.18 | 5851.96 | 6083.05 | 4632.03 | 2965.58 |
| 1.3.19 | 3271.53 | 4955.76 | 5720.19 | 18994.12 | 4476.06 | 2868.65 |

The median fell by 6.0%. Frame 23 took 18.99 seconds. We kept that sample. The cause of this spike remains unknown. Separate runs cannot establish a speedup from the new material.

The two sources contain 600 frames at 1920 × 1080. Each plays for 10 seconds at 60 fps. The comparison contains two 960 × 540 views. Godot 4.8 used Forward+ on llvmpipe with two virtual CPUs, Low settings and FXAA. No hardware GPU was available. Playback speed gives no estimate of interactive performance. The timer includes synchronous readback after five warmup frames. JPEG save time has a separate column. H.264 encoding ran concurrently.

A shader compile error in a preliminary preview was fixed. Two preview processes required termination after saving the images. All previews are excluded from the recorded walk. The final capture exited normally. Only the environment camera ran. Both desktop packages passed a byte comparison of their game data. Neither desktop build was launched.

Follow the [capture procedure](sill.md#reproduction) at each tag. Run `python3 tools/testing/lift.py` from the project root with NumPy and FFmpeg to verify the pose logs and regenerate the two tables of samples.
