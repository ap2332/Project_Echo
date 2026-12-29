# Light on the stair wall · 1.4.14

[Before](../screenshots/Descent1413.mp4) · [After](../screenshots/Descent1414.mp4) · [Compare with sound](../screenshots/LimeComparison.mp4) · [Regional data](lime_regions.csv) · [Texture data](lime_scales.csv) · [Old times](descent1413.csv) · [New times](descent1414.csv)

![Old wall above new wall at 0.4 seconds](../screenshots/LimeDetail.png)

## Occlusion and reflected light

The [previous material](mortar.md) applied shadows from both the missing finish and the exposed base. It also replaced the grain colour in the damaged area. This version fades the top coat occlusion where the finish is missing. The underlying lime retains grain and has a warmer tint near the window. A local shader term approximates light reflected from the landing. It fades in deep recesses. The lights, geometry, exposure controller and lens are unchanged.

In the 0.40–0.70 s turn the warmer edge separates from the blue-grey recess. At 2.78 and 5.16 s the lower stairs and exit remain visually similar. The supplied reference at 12:33.83–12:34.32 shows a much deeper opening and more distinct material boundaries. The sampled window end in this version is brighter and less blue than the reference.

In a 160 × 80 patch at (540, 132) the mean RGB values at 0.4 s changed from (23.91, 31.93, 42.23) to (42.92, 50.74, 62.10). The mean of the five red-to-blue ratios in frames 11–15 rose from 0.564 to 0.692. Blue still dominates. These ratios describe the encoded colours. They do not give physical colour temperature.

## Surface measurements

The original sample is 224 × 80 pixels at (324, 159) in the game at 0.4 s. The supplied reference uses (758, 235) at 12:33.833 after scaling to 1280 × 720. The wider check adds crops at x = 548 and 772. It uses all three crops in frames 11–15. These fixed screen areas include different pieces of the wall as the camera moves.

Each pair is the mean absolute luma difference between pixels at the given spacing, first horizontally and then vertically. The last two rows average 15 measurements per build. The game and reference differ in viewpoint, scene, compression and lighting. The numbers describe the images. They do not measure realism or prove that viewers cannot distinguish the games.

| Source | Mean Y | Red minus blue | 1 px | 4 px | 16 px |
| --- | ---: | ---: | ---: | ---: | ---: |
| Reference | 69.09 | -43.23 | 7.21 / 7.91 | 13.63 / 14.10 | 18.61 / 18.30 |
| 1.4.13 | 68.42 | -36.38 | 4.10 / 4.60 | 11.99 / 11.78 | 19.11 / 16.83 |
| 1.4.14 | 79.33 | -29.61 | 5.03 / 5.72 | 14.55 / 14.62 | 20.06 / 17.95 |
| 1.4.13 average | 49.18 | -25.69 | 2.93 / 3.01 | 7.78 / 7.64 | 12.52 / 11.65 |
| 1.4.14 average | 59.95 | -22.22 | 3.64 / 3.77 | 9.56 / 9.52 | 13.23 / 12.30 |

## Controls and exposure

All 180 logged samples match for position, angles, speed, eye height and exposure gain. Gain was 1.00000 at frame 0, 1.35145 at frame 34 and 1.36112 at frame 179. The table gives averages over each frame range. Y uses 0.2126 R + 0.7152 G + 0.0722 B on decoded 8-bit RGB. Small changes can come from encoding.

| Area | Frames | Mean Y, old → new | P05–P95, old → new | Red minus blue, old → new |
| --- | ---: | ---: | ---: | ---: |
| Window end | 11–15 | 66.25 → 66.65 | 37.15–96.86 → 37.13–98.40 | -31.94 → -31.55 |
| Mid wall | 11–15 | 50.03 → 61.72 | 22.12–82.95 → 37.88–92.92 | -27.20 → -23.11 |
| Far wall | 11–15 | 43.07 → 43.03 | 32.24–53.49 → 32.21–53.74 | -17.45 → -17.44 |
| Enamel | 11–15 | 45.07 → 45.07 | 33.27–59.81 → 33.26–59.85 | -15.88 → -15.89 |
| Hall | 62–64 | 112.04 → 112.09 | 94.76–129.89 → 95.02–129.82 | 8.17 → 8.10 |
| Left wall | 70–81 | 53.41 → 53.41 | 35.13–72.08 → 35.08–72.08 | -10.67 → -10.67 |
| Exit | 145–155 | 102.79 → 102.80 | 49.52–154.63 → 49.57–154.63 | 2.84 → 2.84 |

## Distribution and motion

The [tile analysis](../tools/testing/mortar.py) measures 48 tiles in each of frames 11–15 using the [same band](mortar.md#local-variation-and-motion). Across the [tiles](lime_tiles.csv) the spatial standard deviation of mean brightness fell from 15.96 to 14.73, contrast variation fell from 4.64 to 4.56 and red minus blue variation fell from 9.07 to 8.79. Restoring light to the darkest parts slightly reduced the differences between tiles.

In the [64 tracked pairs](lime_motion.csv), median local contrast rose from 4.75 to 6.37 and correlation from 0.773 to 0.796. No match reached the search limit. The tracker estimates a common offset from each pair of builds. This can slightly change the baseline compared with a different pairing. The short sample cannot exclude flicker at other distances.

## Offline timing

Godot 4.8 Forward+ ran on llvmpipe without a hardware GPU. The Low preset used FXAA at scale 1.0. No interaction input was used. The two videos each contain the first 180 frames of a 185-frame recording and six seconds of stereo audio. Playback is 1280 × 720 at 30 fps. The comparison uses the new audio track. Wall time includes the wait for the next process frame. Frame zero has no preceding sample and is excluded below.

| Run | Frames | Median ms | P95 ms | Maximum ms |
| --- | ---: | ---: | ---: | ---: |
| 1.4.13 | 1–179 | 2998.770 | 4062.530 | 97032.719 |
| 1.4.14 | 1–179 | 4564.918 | 5883.300 | 112557.309 |
| 1.4.13 | 34–162 | 2884.398 | 3744.974 | 4062.203 |
| 1.4.14 | 34–162 | 4449.154 | 5486.555 | 6063.415 |

The baseline movie took 13 min and the new one took 18 min 41 s. The median during movement rose 54.25%. The wall view (11–15) rose 33.75% from 3167.798 to 4236.880 ms. The exit (145–155), where the patch is out of view, rose 53.53% from 2864.675 to 4398.033 ms.

## Fixed camera check

The [test](../tests/aggregate_cost.gd) switches the surface shader on 44 shared materials within one 720p process. A uses 1.4.13 and B uses 1.4.14. Each [interval](lime_cost.csv) includes a draw and rendering server sync without movie encoding. Exclude warm-up block 0 and sample 0 in each group of five. The remaining blocks run in order AB, BA, BA, AB. Each version has 16 retained samples.

| Block | A median ms | B median ms | Change |
| --- | ---: | ---: | ---: |
| 1 | 3948.79 | 4600.18 | +16.50% |
| 2 | 13053.28 | 4022.85 | -69.18% |
| 3 | 3675.05 | 3217.10 | -12.46% |
| 4 | 4000.09 | 3980.43 | -0.49% |
| All | 3909.36 | 3967.62 | +1.49% |

The process logged all 50 intervals before it was killed under memory pressure (exit 137). The retained frames had 672495 primitives and 1715–1717 draw calls. A had two very long intervals in block 2 (22388.564 and 204014.143 ms). Without that entire block, the medians are 3909.36 and 3744.77 ms (−4.21%). The sign changes with the selection. This diagnostic cannot establish a performance improvement or isolate the shader cost. The slowdown at the exit suggests that the moving capture was also affected by conditions beyond the visible patch. A repeat on hardware with sufficient memory is needed before drawing performance conclusions.

## Reproduction

Use Python 3, NumPy and FFmpeg from the repository root. The [measurement script](../tools/testing/mineral.py) checks the camera logs and reuses the [previous crop coordinates](../tools/testing/plaster.py). The second command requires the original private reference file.

```sh
python3 tools/testing/mineral.py --pair 1413 1414
python3 tools/testing/mineral.py --pair 1413 1414 --reference /path/to/reference.mp4 > /tmp/lime_scales.csv
python3 tools/testing/mortar.py --pair 1413 1414
git show v1.4.13:shaders/materials/field_surface.gdshader > /tmp/old1413.shader
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --audio-driver Dummy --script tests/aggregate_cost.gd -- /tmp/old1413.shader /tmp/cost.csv
```
