# North stair · 1.4.3

[Before](../screenshots/StairBefore.mp4) · [After](../screenshots/StairAfter.mp4) · [Side by side](../screenshots/StairComparison.mp4) · [Before timing](stair_before.csv) · [After timing](stair_after.csv) · [Regional samples](stair_regions.csv)

From the foot of the stair, watch the bright lines on the steps. At five seconds, look at the sky through the glass. At nine seconds, look at the transition from glass to painted wall.

The north window now uses the width of each pane and the height of the horizontal frame to map the dirt. The previous mapping used the constant depth of the glass. A local approximation scatters sky light through the film. The wall receives a cool return near the opening. A first trial raised the mean of the lower left wall to 114. The final version limits the return near the base. The stair edges retain more oxide at the sides. Hand contact reduces roughness on top of the rail.

## Measurements

The [environment route](../tests/stair_walk.gd) loads the site without a player. The two ten-second recordings contain 240 frames each. All logged camera positions, angles and exposure values match. Gain was 1.174 at the start, 1.362 at one second, 1.101 at 2.5 seconds and 1.046 at five seconds and at the end.

| Area and frame numbers | Mean Y before → after | Mean R−B before → after |
|---|---:|---:|
| Left wall, 6–19 | 48.96 → 54.62 | −7.60 → −10.08 |
| Window from base, 6–19 | 172.21 → 193.64 | −10.95 → −3.05 |
| Steps, 6–19 | 59.84 → 52.38 | −8.62 → −11.69 |
| Window, 117–123 | 168.60 → 196.09 | −4.47 → 0.92 |
| Side and rail, 117–123 | 50.90 → 75.55 | −10.61 → −16.65 |
| Yard through glass, 157–164 | 115.93 → 132.71 | 6.49 → 7.85 |
| Whole route | 70.63 → 76.12 | −5.97 → −6.57 |

The mean window and wall difference at the base increased from 123.25 to 139.02. The step sample's mean 95th percentile decreased from 131.21 to 87.20. The [analysis script](../tools/testing/stair.py) uses fixed rectangles in decoded 8-bit RGB, with Y = 0.2126 R + 0.7152 G + 0.0722 B. Mixed surfaces can enter these rectangles. The fraction at Y ≥ 250 was zero in both recordings. This threshold cannot establish HDR clipping. The lens and exposure controls did not change.

## Timing and limits

| Offline time in ms | Median | P95 | Maximum |
|---|---:|---:|---:|
| 1.4.2 | 1843.25 | 2665.95 | 6719.66 |
| 1.4.3 | 1690.90 | 2293.11 | 20240.39 |

Frame numbers start at zero. The two longest intervals in the new run occurred at frames 1 and 2. Their cause is unresolved. The log includes scheduling, rendering and readback. JPEG save time is separate. The median cannot predict performance on a hardware GPU.

Godot 4.8 used Forward+, Low, FXAA and scale 1 on llvmpipe with two virtual CPUs. Each silent source uses 1280 × 720 at 24 fps. The comparison contains two 960 × 540 views. Both packages passed a byte check against the exported pack. The pack passed headless startup. Desktop launchers were not run.

The review used the final recording, comparison and a private 12 fps proxy of the supplied reference at 12:15–12:48. The reference shows larger areas of missing plaster, more irregular stair profiles, a steeper change in camera roll and stronger patches of light beyond the stair. Echo still has straight edges and a smooth camera path. The test does not establish visual equivalence.

## Repeat the test

Use an empty output directory for each version. Copy the same route script to the 1.4.2 checkout. Use the CSV names and video names linked above for analysis.

```sh
mkdir -p /tmp/north
godot --resolution 1280x720 --disable-vsync --fixed-fps 24 --audio-driver Dummy --script tests/stair_walk.gd -- /tmp/north
ffmpeg -framerate 24 -i /tmp/north/%04d.jpg -vf scale=in_range=full:out_range=limited -pix_fmt yuv420p -c:v libx264 -threads 2 -preset veryfast -crf 16 -movflags +faststart /tmp/north.mp4
python3 tools/testing/stair.py
```
