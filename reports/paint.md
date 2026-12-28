# Reflected light on the door wall · 1.3.13

[Before](../screenshots/RoofAfter.mp4) · [After](../screenshots/PaintAfter.mp4) · [Side by side](../screenshots/PaintComparison.mp4) · [Five stills](paint_study.md)

Watch the blue paint at 2.5–4 s. The shader adds a cool return from the open bay. It uses a height field to tilt the surface normal along chipped edges. A mineral deposit follows the damp line. The effect applies to the inside wall near the open shutters. The color of the returned light is an approximation for this site. There is no new light bake, global exposure change or lens filter.

The right panel marked PAINT STUDY uses the shader shipped in 1.3.13. The capture ran in an isolated copy before the version change. A byte comparison confirmed that the two shader files match. The [isolated stills](paint_study.csv) and the compressed walk have different sampling and camera motion. Use the figures below to compare the videos.

## Method

The environment camera replayed the same 600 positions, orientations and gain values. Both clips contain 10 seconds at 1920 × 1080 and 60 fps. The first second holds the camera still while exposure settles. Gain at 0, 3, 4, 5.55, 6.88 and 9.83 s was 1.083, 1.380, 1.175, 0.999, 0.868 and 0.740.

Run `python3 tools/testing/paint.py` with FFmpeg and NumPy. See [all decoded regions](paint_regions.csv). Y uses 0.2126 R + 0.7152 G + 0.0722 B on 8-bit RGB. Negative R − B indicates a blue bias. Near white means Y ≥ 250. This threshold alone cannot identify clipping. The moving rectangle follows the turn approximately. It includes different parts of the wall across time.

## Matched video results

| Area | Mean Y, before → after | Mean R − B, before → after |
|---|---:|---:|
| First hold, frames 0–71 | 55.61 → 62.13 | −10.60 → −16.99 |
| Turn, 150–230 | 73.08 → 78.59 | −12.50 → −19.10 |
| Door wall, 180 | 58.81 → 63.62 | −15.25 → −20.65 |
| Door wall, 240 | 54.32 → 59.89 | −17.38 → −23.80 |
| Sky opening, 300–539 | 219.29 → 219.27 | 11.60 → 11.59 |
| Pavement, 300–539 | 119.35 → 119.35 | 8.99 → 8.99 |

At 5–9 s the full image averaged 115.249 → 115.246. Near white covered 0.18046% → 0.17451% of the full view, 10.15% → 9.69% of the sky opening and 0% of the pavement in both clips. The encoder can change pixel values between captures.

At frame 101, the 192 × 96 patch at (180, 412) had a median Y of 48.31 → 52.67. For 8, 32 and 96 pixel tiles, the median within-tile standard deviations went from 2.58, 3.97 and 4.81 to 2.85, 4.75 and 8.03. A wall patch in the private reference near 12:20.65 measured 1.94, 3.97 and 8.90. The reference wall had a stronger blue bias and a median Y of 89.93. Differences in framing, compression and lighting limit this comparison. The new material still has more fine contrast than that sample.

Over the first 60 frames the average absolute pixel change in the patch went from 0.64 to 0.60 Y. P99 stayed at 3.0. During the turn the largest step in the moving rectangle's mean Y fell from 2.66 to 2.25. These checks cannot rule out all shimmer.

## Offline timing

[Before CSV](roof_after.csv) · [After CSV](paint_after.csv) · [Earlier shader controls](roof.md#follow-up-timing-test)

Godot 4.8 used Forward+, Low, FXAA and llvmpipe with two virtual CPUs and no hardware GPU. The capture omitted five warm-up frames. Frame time includes synchronous readback. JPEG storage has a separate timer. A concurrent encoder used the same CPUs. A short analysis of the earlier clip also ran near frame 150 of the new walk. These times cannot predict real-time game speed.

| Version | Median ms | P95 ms | P99 ms | Maximum ms |
|---|---:|---:|---:|---:|
| 1.3.12 | 2850.87 | 3675.27 | 4414.88 | 5168.25 |
| 1.3.13 | 3093.61 | 4767.32 | 5119.86 | 5886.47 |

Median time rose 8.5% and P95 rose 29.7%. At 2–3 s the median increased from 3231 to 4240 ms. At 8–9 s it fell from 2911 to 2647 ms. This pattern warrants a separate test of the wall material. The alternating shader test for 1.3.12 did not include this new shader.
