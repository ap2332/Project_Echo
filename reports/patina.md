# Paint and plaster · 1.4.5

[Before](../screenshots/ChipAfter.mp4) · [After](../screenshots/PatinaAfter.mp4) · [Side by side](../screenshots/PatinaComparison.mp4) · [Before timing](chip_after.csv) · [After timing](patina_after.csv) · [Regional samples](patina_regions.csv)

At 9.5 seconds, compare the edge of the exposed concrete with the painted band that crosses it. Version 1.4.4 gave almost the entire rim a similar pale color. A second scale of runoff now changes the paint color and roughness. Dry facets that face the window retain more primer. The material limits reflected sky light on steep faces and uses linear mipmap filtering on the concrete texture. The mesh, exposure controller, window and lens stay the same.

![The wall at 9.5 seconds](../screenshots/PatinaDetail.png)

## What caused the 1.4.4 slowdown?

The [previous recording](chip.md) took 23.8% longer per frame at the median than version 1.4.3. We tested the two new meshes in one session with the 1.4.4 material. The camera stayed at the 9.5-second position. After eight warm-up frames, the test set the visibility of StairPlaster and LandingChips together. Each cycle used three frames off, six on and three off. The test repeated this cycle four times. The exposure controller remained active. Gain rose from 1.028 toward 1.046. The [48 raw samples](plaster_visibility.csv) record visibility as 0 or 1. The fixed X coordinate was −23.73 m.

| Samples per state | Hidden median | Visible median | Change |
|---|---:|---:|---:|
| All 24 | 2658.80 ms | 2706.13 ms | +1.8% |
| 16 after removal of the first frame of each three-frame group | 2534.59 ms | 2684.27 ms | +5.9% |

With all samples, the four cycle differences were +11.6%, −2.8%, −3.0% and −1.5%. The result depends on which frames we include. This test cannot isolate the cause of the earlier increase. It covers a single view and excludes mesh construction. A repeat on a hardware GPU needs the full route, alternating runs and separate CPU and GPU timings.

## Route and image checks

The [environment route](../tests/stair_walk.gd) has no player. The two silent recordings each contain 240 frames at 1280 × 720 and play for 10 seconds at 24 fps. Camera position, orientation and exposure gain match at every logged frame. Gain starts at 1.174, peaks at 1.377 and settles at 1.046. The side-by-side video uses 1920 × 610.

Run `python3 tools/testing/chip.py --patina` with FFmpeg and NumPy. The script decodes both videos to 8-bit RGB. It uses Rec. 709 weights for Y. The contrast column gives the mean absolute difference in Y between adjacent pixels across both axes. We use Y above 120 to identify light paint in this dark wall region. This threshold does not indicate overexposure. Each cell shows 1.4.4 → 1.4.5.

| Region and frame numbers | Mean Y | Mean red minus blue | Contrast | Pixels above 120 |
|---|---:|---:|---:|---:|
| Base wall, 6–19 | 50.61 → 47.03 | −9.47 → −10.11 | 4.34 → 3.43 | 0.30% → 0.18% |
| Landing wall, 225–239 | 64.96 → 60.89 | −12.75 → −13.53 | 4.55 → 3.59 | 3.03% → 0.00% |
| Glass, 225–239 | 129.346 → 129.347 | 3.25 → 3.33 | 4.15 → 4.15 | 54.16% → 54.07% |

The light border no longer outlines the full patch. Some small highlights also disappear. The landing wall has less contrast and the texture can look flat in shadow. The mean absolute change in Y between successive frames there rose from 1.99 to 2.30. Encoding can affect these small differences.

The video review compared the two captures with a private 960 × 540 copy of the supplied reference segment from 12:15 to 12:48. Around 12:32–12:39, the reference has more scattered damage, stronger changes in camera roll and rougher structural edges. Echo still has regular stairs and a concentrated patch of damage. The recordings show different locations. No blind test has established parity.

## Offline frame times

Godot 4.8 used Forward+, Low, FXAA and full scale on two virtual CPUs with Xvfb and llvmpipe. No hardware GPU was available. The logs include scheduling, rendering and readback. JPEG save time has a separate column. Playback speed gives no measure of live performance.

| Version | Median ms | P95 ms | Maximum ms |
|---|---:|---:|---:|
| 1.4.4 | 2093.63 | 2685.09 | 3472.52 |
| 1.4.5 | 2329.70 | 3205.45 | 14810.11 |

Median time increased by 11.3%. The largest delay occurred at frame 30. These sessions ran separately. The visibility test above used the earlier material and cannot isolate the cost of the new shader. The [mesh test](../tests/stair_plaster.gd) still reports 13,252 triangles and a peak offset of 22.14 mm.
