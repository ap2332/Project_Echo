# North stair wall · 1.4.4

[Before](../screenshots/StairAfter.mp4) · [After](../screenshots/ChipAfter.mp4) · [Side by side](../screenshots/ChipComparison.mp4) · [Before timing](stair_after.csv) · [After timing](chip_after.csv) · [Regional samples](chip_regions.csv)

Watch the left wall at the foot of the stairs. At 8.6 seconds the view turns from the window to the damaged paint. At 9.5 seconds look below the exposed concrete for small pieces on the landing.

![Landing detail at 9.5 seconds](../screenshots/ChipDetail.png)

Three patches of raised geometry simulate broken plaster over the original walls. The material uses a pale primer, local occlusion and a cool reflection from the window. The patches do not cast shadows. The wall outline and collision surfaces stay intact. The fragments have a separate visibility range because the packing material disappeared from view in a trial recording.

The [mesh test](../tests/stair_plaster.gd) checked winding, clearance and surface height. The final mesh has 13,252 triangles and a maximum offset of 22.14 mm. The first full trial had 23,628 triangles.

## Image measurements

The [route](../tests/stair_walk.gd) loads the environment without a player. The baseline is the published 1.4.3 recording. Both silent videos have 240 frames at 1280 × 720. All camera and exposure samples match. Gain starts at 1.174, reaches 1.377 and settles at 1.046. The lights, lens and full-screen effects are unchanged.

| Region and frames | Mean Y | Mean red minus blue | Adjacent pixel difference | Consecutive frame difference |
|---|---:|---:|---:|---:|
| Base wall, 6–19 | 47.09 → 50.61 | −10.79 → −9.47 | 3.24 → 4.34 | 2.61 → 2.12 |
| Landing wall, 225–239 | 62.81 → 64.96 | −15.20 → −12.75 | 3.39 → 4.55 | 2.40 → 1.99 |
| Glass, 225–239 | 129.344 → 129.346 | 3.28 → 3.25 | 4.150 → 4.146 | 1.26 → 1.23 |

Run `python3 tools/testing/chip.py` with FFmpeg and NumPy. The [script](../tools/testing/chip.py) calculates Y from decoded 8-bit RGB with Rec. 709 weights. It averages absolute horizontal and vertical differences and measures the absolute change at each pixel between frames. Compression affects these values. The landing wall gained 34% in local contrast by this measure. The glass stayed nearly constant.

## Offline frame times

Godot 4.8 used Forward+, Low, FXAA and full scale on two virtual CPUs with Xvfb and llvmpipe. No hardware GPU was available. The 24 fps playback rate gives a ten-second video. Each measured interval includes scheduling, rendering and readback. The logs list JPEG save time separately.

| Version | Median ms | P95 ms | Maximum ms |
|---|---:|---:|---:|
| 1.4.3 | 1690.90 | 2293.11 | 20240.39 |
| 1.4.4 | 2093.63 | 2685.09 | 3472.52 |

Median time increased by 23.8%. The denser trial took 2476.74 ms at the median. The mesh reduction and visibility fix occurred between captures. Separate sessions, variable load and the absence of GPU timings prevent attribution to a single change. See the [capture procedure](stair.md).

## Visual limits

The video review used the final recording, the comparison and a private 960 × 540 proxy of the supplied reference from 12:15 to 12:48. Around 12:32–12:43 the reference shows more scattered wall damage, rougher steps and stronger changes in camera roll. Echo still has a conspicuous pale rim and regular stair edges. This comparison uses different scenes. No blind test has established visual parity.
