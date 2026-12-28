# Sorting floor light · 1.3.12

[Matched crops](../screenshots/RoofDetails.jpg) · [Before](../screenshots/ReliefAfter.mp4) · [After](../screenshots/RoofAfter.mp4) · [Comparison](../screenshots/RoofComparison.mp4)

Watch the floor under the rack at 0–2 s. Two sets of steel members cross the skylight. The floor shader projects their shadows along the afternoon sun direction. Each pane transmits a different amount of light. At 4 s, the edge of the light follows the shutter opening. The clearance is 4.11 m at bay 01 and 2.98 m at bay 02.

This approximation changes the floor color for one sun angle. It does not simulate glass transmission or update the light bake. The exposure controller, lens blur and outdoor materials did not change. In the supplied reference at 12:15–12:48, the damaged plaster has more depth and the window light breaks into smaller patches, especially at 12:45. The rooms and paths differ. No blind test has established visual parity.

## Measurements

Run `python3 tools/testing/roof.py` with NumPy and FFmpeg from the repository root. See [all regions](roof_regions.csv) and [pixel bounds](../tools/testing/roof.py). Y is 0.2126 R + 0.7152 G + 0.0722 B from decoded 8-bit RGB. Positive R − B indicates a red bias. Near white means Y ≥ 250. This threshold cannot identify sensor clipping.

| Region and frames | Y before → after | R − B before → after |
|---|---:|---:|
| Sun 0–59 | 132.19 → 144.05 | 40.41 → 52.08 |
| Beam shadow 0–59 | 56.36 → 45.29 | −1.09 → −7.60 |
| Sun during turn 120 | 134.31 → 145.25 | 40.52 → 51.69 |
| Beam shadow 120 | 58.79 → 47.59 | 1.90 → −6.37 |
| Shade 180 | 49.59 → 49.24 | 1.24 → −2.55 |
| Door light 240 | 61.21 → 69.25 | −2.30 → 8.07 |
| Door shadow 240 | 47.45 → 38.22 | −0.26 → −9.97 |
| Sky opening 300–539 | 219.28 → 219.29 | 11.57 → 11.60 |
| Pavement 300–539 | 119.35 → 119.35 | 9.00 → 8.99 |

At frames 210–299, the approach rectangle averaged 85.53 → 85.51. The largest change between adjacent frames was 3.84 → 3.83 Y at frame 283. The camera moves across different surfaces. For 5–9 s, the full image averaged 115.24 → 115.25. Near white covered 0.176% → 0.181% of the image, 9.86% → 10.15% of the sky opening and 0% of the pavement in both clips.

All 600 poses and exposure gains match. Gain at 0, 3, 4, 5.55, 6.88 and 9.83 s was 1.083, 1.380, 1.175, 0.999, 0.868 and 0.740.

## Offline cost

[1.3.11 raw times](relief_after.csv) · [1.3.12 raw times](roof_after.csv) · [Earlier 1.3.8 controls](cloud.md)

Godot 4.8 used llvmpipe on two virtual CPUs without a hardware GPU. The environment camera used Low with FXAA at 1920 × 1080. Each 10 s clip has 600 fixed steps. Playback at 60 fps gives no estimate of game speed. After five warm-up frames, the timer includes the draw and synchronous image readback. JPEG storage has a separate column. Video encoding ran later. Only the environment camera ran.

| Wall time in ms | Median | P95 | P99 | Max |
|---|---:|---:|---:|---:|
| 1.3.11 | 2445.09 | 3496.96 | 3993.49 | 18959.45 |
| 1.3.12 | 2850.87 | 3675.27 | 4414.88 | 5168.25 |

The median rose 16.6%. At 5–6 s it went from 2187 to 2182 ms. At 6–7 s it went from 2061 to 2731 ms and at 8–9 s from 2107 to 2912 ms. The largest slowdown occurred after the camera left the sorting floor. Separate runs cannot isolate host load or shader cost. Repeat alternating builds on the same idle hardware before attributing the increase to this change.

## Follow-up timing test

[All 36 observations](roof_control.csv)

We changed only the field surface shader in a single Godot 4.8 process. Mask 0 selects the 1.3.11 shader. Mask 1 selects 1.3.12. Both used the 1.3.12 environment with the same Low settings at 1920 × 1080 on llvmpipe. The camera held each recorded pose and gain without a turn. After a full warm-up pass, the test ran masks 0, 1, 1, 0. Each block visited the rack, door and yard. At each stop it discarded two frames and recorded three. Each median below has six observations per shader.

| Pose | Elapsed ms, old → new | Change | Process CPU ms, old → new |
|---|---:|---:|---:|
| Rack, frame 0 | 4416.82 → 4404.99 | −0.27% | 8585 → 8485 |
| Door, frame 240 | 3789.31 → 3772.64 | −0.44% | 7420 → 7375 |
| Yard, frame 530 | 3027.29 → 3009.25 | −0.60% | 5960 → 5855 |

Elapsed time includes image readback. Process time sums user and system ticks across threads at 100 ticks per second. Two CPUs can supply up to two CPU seconds per second of elapsed time. The test did not encode a movie. The display connection failed after the final block. All 36 records and the six warm-up images were on disk before the error.

The original walk shows a change in two independent timing columns. From 0 to 6 s the frame median went from 2974 to 3050 ms. JPEG storage went from 113.38 to 112.33 ms. From 6 to 10 s the frame median rose from 2119 to 2781 ms. JPEG storage rose from 76.56 to 111.46 ms. Storage occurs outside the frame timer. Slower storage cannot directly account for the difference. Both tasks share CPU resources with the video encoder.

The shader swap did not reproduce the 16.6% increase. The small differences in the table fall within the observed variation. The first runs lack CPU scheduling and encoder logs. The exact cause remains open. These samples cannot predict GPU performance.
