# Stair exit · 1.4.16

[Before](../screenshots/Descent1415.mp4) · [After](../screenshots/Descent1416.mp4) · [Side by side](../screenshots/ConduitComparison.mp4) · [Frame 84](../screenshots/ConduitDetail.png)

Watch from 2 to 4 seconds. The edge of the landing hides the boxes first. As the view moves down, the two pipes, clips and a loose cable appear above the opening. The long cable loop breaks the symmetry. The boxes still look too similar. The pipes are bright along much of their length. In the private reference, darker supports and more varied wall damage give stronger depth cues. The two sites and camera paths differ. This is a visual assessment only.

The new mesh has one surface and 2,804 triangles. It has no collision nodes. The existing exposure, camera and screen effects stay in use. This walk has no combat input.

## Local changes

[Region samples](conduit_regions.csv) · [1.4.15 log](descent1415.csv) · [1.4.16 log](descent1416.csv)

Both 1280 × 720 recordings contain 180 frames and stereo audio. The first ten columns of each log match exactly. Gain ranges from 1.00 to 1.38. In frames 81–87 it rises from 1.37939 to 1.37962. Each cell below gives the old and new values. The measurements use decoded RGB values on a 0–255 scale. Use the original walks to avoid the extra scaling in the comparison.

| Area | Mean luma | P05 | P95 | Mean red minus blue |
|---|---:|---:|---:|---:|
| Lintel | 49.47 → 69.44 | 33.03 → 34.85 | 54.44 → 138.79 | −7.64 → −11.24 |
| Left pier | 49.15 → 61.43 | 36.19 → 41.01 | 53.44 → 118.17 | −7.57 → −7.79 |
| Lobby floor | 114.36 → 114.37 | 95.38 → 95.36 | 132.78 → 132.82 | 8.24 → 8.27 |

The script calculates luma with weights 0.2126, 0.7152 and 0.0722. It averages per-frame statistics across seven frames. The boxes include the new geometry and the old background. The changes describe the visible composition. They cannot isolate the reflectance of the paint.

## Elapsed time per frame in milliseconds

Godot 4.8 Forward+ used llvmpipe on the CPU. There was no hardware GPU. The 30 fps setting controls offline playback. It gives no estimate of real-time performance. The logs include capture overhead. Frame 0 has no preceding recorded frame. The first interval includes startup.

| Frames | Median before → after | P95 before → after | Maximum before → after |
|---|---:|---:|---:|
| 1–179 | 3271 → 3240 | 3940 → 4164 | 88894 → 90045 |
| 34–162 | 3246 → 3222 | 3910 → 3847 | 3999 → 12598 |
| 60–119 | 3271 → 3324 | 3966 → 3961 | 3999 → 4254 |

Frame 46 took 12,598 ms. The logs do not establish the cause. The median rose 1.6% near the exit and fell 0.7% over the longer interval. These separate runs cannot isolate the cost of the new mesh.

## Checks

Run these commands from the project directory. The second command needs FFmpeg and NumPy. It checks the two video lengths and rejects a change in the recorded route or gain.

```sh
godot --headless --script tests/conduit.gd
python3 tools/testing/conduit.py
```

To record the route again, use a graphics display and the command below. Keep the first 180 frames. The recorder adds a short tail on exit.

```sh
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/stairs.avi --script tests/descent.gd -- /tmp/stairs.csv
```
