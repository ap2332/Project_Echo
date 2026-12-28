# Trees along the yard wall · 1.3.15

[Before](../screenshots/CoatAfter.mp4) · [After](../screenshots/CrownAfter.mp4) · [Side by side](../screenshots/CrownComparison.mp4)

At 6–9 s, follow the tops of the trees to the right of the lamp. The upper branches now vary in width, height and slope. The material opens small gaps inside the canopy and varies the color of sunlit and shaded leaves. The geometry of the trunk, the weather, the lens, the wall and the exposure settings stay the same.

## Selection

Each tree has 17 main branches with six leaf cards per branch. A first test increased the gaps between overlapping cards. A second test removed larger groups on one side. The second gave the appearance of detached leaves above the right tree at frame 530. The selected version changes the shape of the crown and concentrates thinning inside it. The upper leaves retain more coverage.

The environment camera alone ran in a copy of the project. The CROWN STUDY shader matched the release file byte for byte. Both original videos contain 600 frames at 1920 × 1080. Playback takes 10 seconds at 60 fps. The side-by-side file contains two smaller panels. The measurements use the two source videos.

## Measurements

Run `python3 tools/testing/crown.py` with NumPy, SciPy and FFmpeg. The script checks all 600 poses and gain values. It writes [regions](crown_regions.csv) and [tree outlines](crown_outline.csv). Y uses 0.2126 R + 0.7152 G + 0.0722 B on decoded 8-bit RGB. Near white means Y ≥ 250. This measure alone cannot identify clipped light.

The outline test samples every sixth frame from 360 through 594. The crop starts at (1216, 125) and measures 480 × 285 pixels. At each threshold, it connects dark pixels in eight directions and keeps groups that reach the bottom. For each occupied column it finds the highest connected pixel. The standard deviation of these heights describes the variation along the skyline. Small disconnected dark groups of at least eight pixels are counted by area. Bright leaves and dark clouds can also change these numbers.

| Y threshold | Mean height SD in pixels, before → after | Mean disconnected area in pixels, before → after |
|---:|---:|---:|
| 115 | 25.94 → 33.42 | 346 → 866 |
| 127 | 27.55 → 37.65 | 103 → 157 |
| 139 | 25.03 → 28.75 | 119 → 149 |

The outline varies more at all three thresholds. The disconnected area also increased. Some isolated tips remain visible. The count depends strongly on the threshold, especially where sunlight crosses the leaves.

Inside the canopy at (1216, 346), a 340 × 90 crop gave mean horizontal differences of 3.79 → 4.06 gray levels from 6–10 s. At 9.4–10 s, mean absolute change between consecutive frames fell from 0.521 to 0.487. P99 fell from 3 to 2. Wind and compression affect both recordings. This check cannot exclude shimmer during movement.

## Offline frame times

[Before](coat_after.csv) · [After](crown_after.csv) · [Fixed views](crown_control.csv) · [Earlier timing controls](cloud.md)

Godot 4.8 used Forward+, Low, FXAA and llvmpipe on two virtual CPUs without a hardware GPU. Frame time includes synchronous readback after five warm-up frames. JPEG storage has a separate timer. The encoder ran on the same CPUs. The 60 fps playback rate gives no measure of interactive performance.

| Version | Median ms | P95 ms | P99 ms | Maximum ms | Yard median ms, 5–9 s |
|---|---:|---:|---:|---:|---:|
| 1.3.14 | 3291.31 | 4433.08 | 5147.61 | 6302.76 | 2887.58 |
| 1.3.15 | 3579.76 | 4857.48 | 5575.25 | 15411.18 | 3278.33 |

Median time rose 8.8% for the walk and 13.5% for the yard. The slowest frame was 22, inside the warehouse. In one process the shader order was 1, 2, 2, 1. Mask 1 is the previous shader. Mask 2 is the new shader. After one discarded frame per view, each pass measured two frames. Median time at pose 374 rose from 2786 to 3534 ms. At pose 530 it fell from 2755 to 2572 ms. These small samples include a 9051 ms frame after the first change. They cannot separate material cost from compilation or host load.

## Exposure and color

All 600 camera poses and gains matched. At 0, 3, 4, 5.55, 6.88 and 9.83 s the gains were 1.083, 1.380, 1.175, 0.999, 0.868 and 0.740. The table uses frames 300–539 except for the door wall at frame 180.

| Area | Mean Y, before → after | Mean R − B, before → after | Near white, before → after |
|---|---:|---:|---:|
| Door wall | 70.65 → 70.63 | −28.98 → −29.00 | 0% → 0% |
| Cloud opening | 219.28 → 219.28 | 11.62 → 11.50 | 9.976% → 10.022% |
| Crown | 73.09 → 76.62 | 0.67 → 4.48 | 0% → 0% |
| Sky on right | 176.26 → 176.15 | −5.66 → −5.62 | 0% → 0% |
| Fence | 59.51 → 59.51 | −12.12 → −12.17 | 0% → 0% |
| Pavement | 119.35 → 119.35 | 9.01 → 8.99 | 0% → 0% |
| Full view | 115.25 → 116.05 | — | 0.1784% → 0.1777% |

The small rise in mean Y includes more visible sky. No global brightness adjustment was applied. The upper leaves look warmer. The lower branches still form a continuous band behind the fence.

The supplied footage at 12:15–12:48 shows indoor light, worn paint and large patches of exposed plaster. It gives no direct measure of tree shape. The Echo wall at 3 s still has more regular seams and a more uniform field of small chips. No blind observer test has established visual parity.
