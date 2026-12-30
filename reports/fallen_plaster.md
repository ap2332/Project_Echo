# Fallen plaster · 1.4.23

[Before](../screenshots/Descent1422.mp4) · [After](../screenshots/Descent1423.mp4) · [Side by side with sound](../screenshots/FallenPlasterComparison.mp4) · [Frame 123](../screenshots/FallenPlasterDetail.png)

At 4.1 seconds, follow the base of the wall on the right. Coarse pieces of render and green paint lie below the damp joint. Smaller pieces extend through the doorway. The drier wall on the left has fewer chips. The center remains clear.

The [generator](../scripts/rendering/fallen_plaster.gd) uses a local random seed. Each fragment has a broken top and a darker edge. A transparent patch under each piece approximates contact shade. These patches stay fixed when the light changes. The [material](../shaders/materials/fallen_plaster.gdshader) adds a cool reflection near the west wall. The mesh has two surfaces and 3,816 triangles including the contact patches. It has no collision or dynamic shadows. The [geometry test](../tests/fallen_plaster.gd) checks the clear passage, triangle areas and repeatability.

## Image comparison

[Raw regions](fallen_plaster_regions.csv) · [Measurement script](../tools/testing/fallen_plaster.py) · [Shared regions](../tools/testing/enamel.py)

All 180 poses and gain samples match. Gain at frame 123 is 1.37998. Measurements use decoded 720p frames with luma weights of 0.2126, 0.7152 and 0.0722 on RGB values from 0 to 255. The horizontal difference is the mean absolute change in luma between adjacent pixels. It measures local contrast and can include compression artifacts.

| Frame 123 | Mean luma | P05 | P95 | Horizontal difference |
|---|---:|---:|---:|---:|
| Right pile | 67.80 → 65.64 | 59.15 → 42.87 | 75.43 → 103.78 | 0.54 → 3.20 |
| Left pile | 59.82 → 59.36 | 52.15 → 49.15 | 67.00 → 68.00 | 0.73 → 1.54 |
| Trail | 97.95 → 97.12 | 79.28 → 78.28 | 117.92 → 118.27 | 0.98 → 1.44 |
| Center | 59.45 → 59.44 | 51.44 → 51.44 | 69.00 → 69.00 | 0.57 → 0.57 |

The right pile has both brighter faces and darker contact areas. The change in the center is small. In sampled frames from 3.77 to 4.61 seconds, the fragments stay at the pier bases as the camera moves. Sampling cannot rule out flicker between frames. The stair opening still has straight edges and more even light below the slab than the private reference at 12:29–12:37. The new chips do not change the shape of the structure.

## Elapsed time per frame

[Old times](descent1422.csv) · [New times](descent1423.csv) · [Old counters](descent1422.trace.csv) · [New counters](descent1423.trace.csv)

Godot 4.8 used Forward+ and llvmpipe on the CPU. No hardware GPU was available. The Low preset used full 1280 × 720 resolution. Both six-second stereo recordings use a fixed simulation step. The 30 fps playback rate gives no estimate of interactive performance. Times include recorder overhead. Frame 0 has no preceding interval. The first interval includes startup.

| Frames | Median in ms | P95 in ms | Maximum in ms |
|---|---:|---:|---:|
| 1–179 | 2867 → 3022 | 3580 → 4764 | 78247 → 96775 |
| 34–162, movement | 2828 → 2961 | 3331 → 3472 | 11279 → 11439 |
| 47–111, descent | 2841 → 3037 | 3213 → 3610 | 3381 → 4782 |
| 112–130, approach to debris | 2669 → 2643 | 3508 → 3074 | 3577 → 3227 |

The median rose 4.7% during movement and fell 1.0% on the approach. These runs do not isolate the cost of the mesh. The previous run stalled at frame 45. This run stalled at frame 46. During frames 43–48, the four pipeline counters stayed at 54, 90, 0 and 93 in the new run. The earlier run had 54, 88, 0 and 91. Neither trace shows a sudden change in those counters at the stall.

At frame 123 the draw count increased from 1,415 to 1,417. The primitive count increased from 493,159 to 496,975. The difference matches the 3,816 triangles in the geometry test. The elapsed time for this frame increased from 2,590 to 2,640 ms.

## Repeat the checks

Run from the project root with Godot 4.8, a graphics display, FFmpeg and NumPy. Keep the first 180 frames. The last command checks the published recordings and logs.

```sh
godot --headless --script tests/fallen_plaster.gd
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/stairs.avi --script tests/descent.gd -- /tmp/stairs.csv --trace
python3 tools/testing/fallen_plaster.py
```
