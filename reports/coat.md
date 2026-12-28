# Cool light on blue paint · 1.3.14

[Before](../screenshots/PaintAfter.mp4) · [After](../screenshots/CoatAfter.mp4) · [Side by side](../screenshots/CoatComparison.mp4) · [Three material tests](binder.md)

At 1.68 s, look to the left of the rack. The vertical water stain previously carried a narrow band of bright light. The new material uses a separate weather channel for the cool light. It reduces the variation in the fine erosion mask and the tilt of the surface normal on intact paint. The reflected color is a local approximation. The lens, exposure curve and yard materials stay the same.

The right panel marked COAT STUDY uses material C. The captured shader and the release shader matched byte for byte. Only the environment camera ran. The two 1920 × 1080 recordings have 600 identical poses and gain settings over 10 seconds. The 1920 × 610 comparison uses smaller panels. All measurements use the separate 1080p videos.

## Exposure and color

Run `python3 tools/testing/coat.py` from the project root with NumPy and FFmpeg. See [4,400 samples](coat_regions.csv). Gain at 0, 3, 4, 5.55, 6.88 and 9.83 s was 1.083, 1.380, 1.175, 0.999, 0.868 and 0.740 in both runs. Y uses 0.2126 R + 0.7152 G + 0.0722 B on decoded 8-bit RGB. Negative R − B indicates a blue bias. Near white means Y ≥ 250. This threshold does not identify sensor clipping.

| Area | Mean Y, before → after | Mean R − B, before → after | Near white, before → after |
|---|---:|---:|---:|
| Paint, frames 0–71 | 62.13 → 68.36 | −16.99 → −25.61 | 0% → 0% |
| Paint during turn, 150–230 | 78.59 → 86.97 | −19.10 → −28.15 | 0% → 0% |
| Door wall at 3 s | 63.62 → 70.65 | −20.65 → −28.98 | 0% → 0% |
| Bright opening, 5–9 s | 219.27 → 219.28 | 11.59 → 11.62 | 9.688% → 9.976% |
| Pavement, 5–9 s | 119.35 → 119.35 | 8.99 → 9.01 | 0% → 0% |
| Tree crown, 5–9 s | 73.09 → 73.09 | 0.70 → 0.67 | 0% → 0% |
| Full view, 5–9 s | 115.246 → 115.248 | — | 0.175% → 0.178% |

The moving rectangle only approximates wall motion. The outdoor interval includes frames 300–539. Small changes in decoded highlights can also result from video compression.

## Surface detail

At frame 101, split the 60 × 82 rectangle at (330, 388) into three equal vertical strips. Subtract the mean of the two outer strips from the center. The excess fell from 14.20 to 5.39 Y (62%). The separate still test found 63%. In the 192 × 96 wall sample at (180, 412), median local standard deviation for 8, 32 and 96 pixel squares changed from 2.85 / 4.75 / 8.03 to 3.06 / 5.30 / 7.05 Y. Fine variation increased while broad variation fell. During the first second the mean absolute pixel change fell from 0.60 to 0.58 Y and P99 from 3.00 to 2.57. This check includes exposure adaptation.

In the supplied reference at 12:20.65 the blue wall has a stronger cool cast. The sample had mean R − B of −61.72 and local deviations of 1.94 / 3.97 / 8.90. Different lighting, image scale and compression limit this comparison. At 12:35–12:48, large patches of bare plaster and bright shafts of daylight interrupt the walls and floor. Echo still has more regular wear and a more uniform floor. No blind test has established visual parity.

## Offline frame times

[Before CSV](paint_after.csv) · [After CSV](coat_after.csv) · [Earlier outdoor timing controls](cloud.md)

Godot 4.8 used Forward+, Low, FXAA and llvmpipe on two virtual CPUs without a hardware GPU. The timer excludes five warm-up frames and includes synchronous readback. JPEG storage has a separate timer. A concurrent encoder shared the CPUs. Playback at 60 fps gives no measure of interactive performance.

| Version | Median ms | P95 ms | P99 ms | Maximum ms |
|---|---:|---:|---:|---:|
| 1.3.13 | 3093.61 | 4767.32 | 5119.86 | 5886.47 |
| 1.3.14 | 3291.31 | 4433.08 | 5147.61 | 6302.76 |

Median time rose 6.4%. P95 fell 7.0%. At 2–3 s the median fell from 4240 to 4148 ms. At 7–8 s in the yard it rose from 2515 to 2975 ms. Alternating fixed views gave +1.7% at the rack and −5.1% at the door for material C. These timings vary by view and run. They do not isolate a single cause for the increase.
