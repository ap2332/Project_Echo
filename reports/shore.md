# Wet asphalt and tire tracks · 1.3.16

[Before](../screenshots/CrownAfter.mp4) · [After](../screenshots/ShoreAfter.mp4) · [Side by side](../screenshots/ShoreComparison.mp4)

At 6.23 seconds, follow the cloud reflection in the left puddle to the edge of the water. At 8 seconds, look for broken wheel tracks near the number 02. The first trial made two long dark stripes. The selected material varies the strength of the tracks with the local height and wear of the stone.

The change applies to asphalt. It uses the existing drainage, tire, weather, color and height maps. Dry aggregate has a warmer tint. Damp edges show cooler reflections. The surface normal and roughness vary with exposed stones and polished areas. The new terms fade to zero in deep water. No lens filter, exposure setting, sky texture or light changed.

## Test conditions

The environment camera ran without the player. The shader used for the SHORE STUDY panel matched the release file byte for byte. Both 1920 × 1080 source videos have 600 frames. They play for 10 seconds at 60 fps. The comparison has two smaller views. All measurements use the original videos.

Run `python3 tools/testing/shore.py` at the project root with NumPy and FFmpeg. It checks all 600 camera positions, rotations and gain values and writes the [regional samples](shore_regions.csv). Exposure gain at 0, 3, 4, 5.55, 6.88 and 9.83 seconds was 1.083, 1.380, 1.175, 0.999, 0.868 and 0.740 in both videos.

## Frame time

[Before CSV](crown_after.csv) · [After CSV](shore_after.csv) · [Fixed positions](shore_control.csv)

Godot 4.8 used Forward+, Low, FXAA and llvmpipe on two virtual CPUs without a hardware GPU. The clock includes synchronous frame readback. Five warm-up frames were excluded. JPEG storage has a separate timer. The encoder shared the CPUs. No desktop GPU performance can be inferred from playback speed.

| Version | Median ms | P95 ms | P99 ms | Max ms | 0–3 s median ms | 5–9 s median ms |
|---|---:|---:|---:|---:|---:|---:|
| 1.3.15 | 3579.76 | 4857.48 | 5575.25 | 15411.18 | 4231.22 | 3278.33 |
| 1.3.16 | 4074.59 | 5141.48 | 5968.09 | 20236.26 | 4450.72 | 3602.85 |

The full median rose 13.8%. P95 rose 5.8%. The largest delay came at frame 23 in the warehouse. The first three seconds were 5.2% slower and the outdoor interval was 9.9% slower.

The separate control changed only the asphalt material in one process. The order was old, new, new, old (masks 1, 2, 2, 1). Each pass discarded one frame per position and measured two. At pose 374 the median rose from 3278 to 3639 ms. At 480 it rose from 2817 to 3154 ms. The new shader may add cost in both views. One frame at 374 took 31984 ms after the first change. The sample size, shader compilation and host variation limit attribution. This test cannot explain the entire change in the walk.

## Regional measurements

Y uses 0.2126 R + 0.7152 G + 0.0722 B on decoded 8-bit RGB. Positive R − B indicates a warm bias. The near-white threshold Y ≥ 250 alone cannot identify clipping. The sky, pavement and full view use frames 300–539. The four smaller ground windows use frames 360–599. They follow screen positions and can include markings, reflections and different parts of the pavement as the camera moves.

| Area | Mean Y, before → after | Mean R − B, before → after | Near white, before → after |
|---|---:|---:|---:|
| Cloud opening | 219.28 → 219.29 | 11.50 → 11.57 | 10.022% → 9.938% |
| Pavement | 119.35 → 118.50 | 8.99 → 10.56 | 0% → 0% |
| Full view | 116.05 → 115.75 | — | 0.1777% → 0.1826% |
| Center lane | 111.99 → 110.53 | 7.95 → 9.97 | 0% → 0% |
| Left wet area | 106.54 → 104.25 | 9.44 → 8.70 | 0% → 0% |
| Shoulder | 93.32 → 93.23 | 14.95 → 17.97 | 0% → 0% |
| Distant pool | 110.56 → 110.95 | −5.13 → −3.02 | 0% → 0% |

Mean pavement P05 fell from 96.23 to 94.30. Mean P95 changed from 171.59 to 171.73. At 5.55 seconds, the water sample increased from 166.31 to 172.45 Y. During 6–10 seconds, the largest consecutive change in the mean of the left wet area rose from 2.80 to 2.87 Y. This test can miss small moving highlights. The distant pool remained cooler than the lane, but lost some of its blue tint.

## Visual limits

At 6.23 seconds the left pool retains the bright cloud reflection while the edge breaks into patches. At 8 seconds, the tracks near 02 are less continuous than in the first trial. The number and lane paint still have regular edges. The reference at 12:15–12:48 shows interior window light and a heavily worn floor. It provides no direct comparison for outdoor wet asphalt. Echo still has fewer large patches of missing material and fewer objects interrupting the light. No blind observer test has established visual parity.
