# Light and shadow below the skylights · 1.3.20

[Before](../screenshots/LiftAfter.mp4) · [After](../screenshots/PaneAfter.mp4) · [Side by side](../screenshots/PaneComparison.mp4)

![Full resolution crops at frames 55 and 180. The earlier version is on the left.](../screenshots/PaneDetail.png)

Watch the light on either side of the dark stripe in front of the rack. At 3 seconds, compare the damaged paint on the two sides of the wall. The patches now have different heights, widths and distances from the door frames.

The floor shader projects the sun direction to the roof at 8.35 m and to the sprinkler pipes at 6.48 m. The skylights and the projection use the same pattern of dirt and water streaks. A coarser texture sample softens the projected streaks. Clear areas give the floor a warmer tint. This local approximation uses the current sun direction and building layout. It does not calculate light transport through glass. The camera, exposure controller, shadow settings and post-processing are unchanged.

The reference at 12:44–12:48 shows stronger highlights around side windows and shorter, more irregular breaks in the light on the floor. The terminal still has long straight bands and orderly shelves. There was no blind test of visual similarity.

## Exposure and color

[All regional measurements](pane_regions.csv) · [Analysis script](../tools/testing/pane.py)

All 600 camera poses and gain values match. Gain at 0, 3, 4, 5.55, 6.88 and 9.83 seconds was 1.083, 1.380, 1.175, 0.999, 0.868 and 0.740. The table uses decoded 8-bit RGB. Y = 0.2126R + 0.7152G + 0.0722B. Negative R−B indicates more blue than red. Near white means Y ≥ 250. This measure alone cannot identify clipping.

| Sample | Mean Y before → after | Mean R−B before → after | Near white before → after |
| --- | ---: | ---: | ---: |
| Sunlit floor near camera | 170.45 → 195.15 | +51.08 → +57.91 | 0% → 0% |
| Sunlit floor near rack | 145.81 → 158.05 | +55.09 → +62.11 | 0% → 0% |
| Beam shadow | 44.51 → 42.14 | −6.97 → −9.05 | 0% → 0% |
| Shaded floor | 55.47 → 55.44 | −6.35 → −6.42 | 0% → 0% |
| Rack carton | 104.12 → 104.10 | +51.79 → +51.74 | 0% → 0% |
| Sunlit floor, frame 146 | 172.84 → 199.12 | +52.06 → +58.61 | 0% → 0% |
| Shaded floor, frame 146 | 70.61 → 70.66 | −5.79 → −5.91 | 0% → 0% |
| Door sill, frame 271 | 180.06 → 180.14 | +21.05 → +20.86 | 0% → 0% |
| Cloud opening | 219.29 → 219.30 | +11.46 → +11.51 | 9.84% → 9.68% |
| Full outdoor view | 115.224 → 115.225 | — | 0.1772% → 0.1769% |

The first five rows average frames 0–71. The last two average frames 300–539. The difference in Y between the near sun patch and the beam shadow increased from 125.94 to 153.01. The original clips use lossy compression. Small variations can occur outside the changed area.

## Offline timing

[Before](lift_after.csv) · [After](pane_after.csv) · [Floor control](pane_control.csv) · [Earlier investigation](cloud.md)

| Version | Median ms | P95 ms | P99 ms | Maximum ms | Median 0–3 s | Median 5–9 s |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1.3.19 | 3271.53 | 4955.76 | 5720.19 | 18994.12 | 4476.06 | 2868.65 |
| 1.3.20 | 3558.88 | 6135.34 | 7441.57 | 9213.78 | 5109.94 | 3139.73 |

The median rose 8.8% overall, 14.2% indoors and 9.5% outdoors. All frames are included. Godot 4.8 used Forward+ and FXAA at the Low preset on llvmpipe with two virtual CPUs. No hardware GPU was available. The timer includes synchronous readback after five warmup frames. JPEG save time is separate. H.264 encoding ran concurrently. Each 1920 × 1080 source plays for 10 seconds at 60 fps. Playback speed gives no estimate of interactive performance.

Follow the [capture procedure](sill.md#reproduction) at each tag. Run `python3 tools/testing/pane.py` with NumPy and FFmpeg to check the logs and regenerate the regional samples. Only the environment camera ran. Both desktop packages passed a byte comparison of the game data. Neither desktop build was launched.

## Floor timing control

The same environment and camera ran without an encoder. Variant 0 assigned the 1.3.19 shader to the industrial floor only. Variant 1 used the 1.3.20 shader. Both runs kept the revised glazing and walls. Warmup images confirmed that the light patch changed with the floor material.

After one warmup round, the test alternated the order 01, 10, 01, 10. Each variant used poses 55 and 146. At each pose the test skipped two frames and measured three with synchronous readback. Each median uses 12 samples. The raw log also includes process CPU ticks from Linux.

| Pose | Old floor ms | New floor ms | Change |
| --- | ---: | ---: | ---: |
| 55 | 4307.33 | 4374.07 | +1.55% |
| 146 | 4441.39 | 4203.82 | −5.35% |

The two fixed poses do not reproduce the 14.2% increase from the indoor walk. The differences change direction across rounds. These data cannot isolate the cause of the full-route increase or predict hardware GPU performance.

Run the control on Linux from the project root after asset import. Use an empty directory for the log and sample images.

```sh
out=$(mktemp -d)
git show v1.3.19:shaders/materials/field_surface.gdshader > "$out/baseline.txt"
godot --resolution 1920x1080 --disable-vsync --fixed-fps 60 --audio-driver Dummy --script tests/pane_control.gd -- "$out"
```
