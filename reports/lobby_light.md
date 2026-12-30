# Lobby daylight · 1.4.25

[Before](../screenshots/Descent1424.mp4) · [After](../screenshots/Descent1425.mp4) · [Stereo comparison](../screenshots/LobbyLightComparison.mp4) · [Frame 132](../screenshots/LobbyLightDetail.png)

At 4.4 seconds, look between the reception desk and the seat. The floor near the entrance mat reflects warm light from the yard. Farther into the room, a cool reflection follows the view angle. The brightest area at the right edge of the mat has more contrast. The right wall stays dark.

The [floor shader](../shaders/materials/field_surface.gdshader) projects a reflected ray onto the entrance and the two side windows. Worn areas scatter the light. The sun projection uses the fixed direction in Calder and the dimensions of the sills and frames. This approximation omits furniture in the reflection and does not track moving door leaves. It applies only to the ground floor near reception. The camera and the image filters did not change.

## Matched views

Godot 4.8 recorded this six-second stair test offline at 1280 × 720. Both videos have 180 frames at 30 fps with stereo audio. The route, exposure values and all trace counters match. Gain at frames 0, 72, 132 and 179 was 1.00000, 1.37872, 1.37999 and 1.36112. The test covers the lobby approach only. It does not include the outdoor walk or any weapon interaction.

[Region samples](lobby_light_regions.csv) · [Measurement code and coordinates](../tools/testing/lobby_light.py)

Values use decoded RGB at frame 132 unless specified. Y uses weights 0.2126, 0.7152 and 0.0722 on a scale of 0 to 255. Positive red minus blue indicates more red. The rows for multiple frames show the mean of the frame statistics.

| Area | Mean Y before → after | P95 Y before → after | Red minus blue before → after |
|---|---:|---:|---:|
| Beside the entry mat | 134.31 → 135.35 | 148.42 → 150.40 | 3.99 → 10.40 |
| Sky reflection | 128.90 → 117.52 | 142.92 → 136.95 | 8.23 → −14.21 |
| Side window light on floor | 145.61 → 140.19 | 154.92 → 193.76 | 11.05 → 7.86 |
| Door glass | 122.64 → 122.68 | 178.40 → 178.78 | 0.96 → 0.82 |
| Lobby floor, frames 130–134 | 129.31 → 116.12 | 147.62 → 142.44 | 7.64 → −6.51 |
| Right wall, frames 130–134 | 52.12 → 52.12 | 66.25 → 66.25 | −5.96 → −6.02 |

The private reference at 12:15–12:48 has brighter window openings against cooler, darker interiors. The glass in this view is still dim by comparison. The long polished streaks also repeat. The clips show different locations. No blind comparison has established perceptual equivalence.

## Elapsed time

| Frames | 1.4.24 median / P95 (ms) | 1.4.25 median / P95 (ms) |
|---|---:|---:|
| 1–179 | 2983 / 3743 | 2883 / 3811 |
| 34–162, movement | 2894 / 3415 | 2883 / 3527 |
| 118–159, reception | 2712 / 3103 | 2697 / 3467 |

The Vulkan driver used llvmpipe on the CPU. The new capture took 12 min 50 s including five extra frames. These are elapsed times for offline rendering and capture. They cannot predict gameplay speed on a GPU.

Frame 44 took 11.59 s before and 2.73 s after. The sampled CPU time on threads other than the main thread and named llvmpipe workers fell from 10.80 to 1.13 s in that interval. The delay did not recur there. However, frames 1, 2, 3, 5 and 9 each took more than 10 s this time. Frame 1 rose from 85.50 to 99.53 s. Most of the delay falls between the draw signals. Identical draw and pipeline counts do not rule out driver compilation or cache effects. One run per version cannot isolate the cause.

| Version | Elapsed time and gain | Draw counters | Phase times | CPU samples |
|---|---|---|---|---|
| 1.4.24 | [CSV](descent1424.csv) | [CSV](descent1424.trace.csv) | [CSV](descent1424.phases.csv) | [CSV](descent1424.cpu.csv) |
| 1.4.25 | [CSV](descent1425.csv) | [CSV](descent1425.trace.csv) | [CSV](descent1425.phases.csv) | [CSV](descent1425.cpu.csv) |

Run the capture with a graphics display. Keep the first 180 frames. The Python test reads the published files with FFmpeg and NumPy.

```sh
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/stairs.avi --script tests/descent.gd -- /tmp/stairs.csv --trace --phases
python3 tools/testing/lobby_light.py
```
