# Light on the rails · 1.4.21

[Before](../screenshots/Descent1420.mp4) · [After](../screenshots/Descent1421.mp4) · [Comparison with sound](../screenshots/RailReturnComparison.mp4) · [Frame 72](../screenshots/RailReturnDetail.png)

At 2.4 seconds, follow the posts down to their dark bases. The direction of the simulated window light now depends on the position of each post. The reflection covers a wider arc and fades on rust. The shader adds light to the surface. It does not trace a reflection or check for new obstructions. Below the landing, stains and scuffs replace the extra layer of plaster damage. The camera, lens and exposure settings did not change.

## What changed in the recording

[Region samples](rail_return_regions.csv) · [Sample locations](../tools/testing/rail_return.py) · [Shared regions](../tools/testing/enamel.py)

Both stereo recordings have 180 matching poses and exposure samples. Gain ranges from 1.00 to 1.38. It rises from 1.37849 to 1.37891 at frames 70–74. Values below use decoded 720p RGB with luma weights of 0.2126, 0.7152 and 0.0722 on a 0–255 scale. Each row averages per-frame statistics. The rectangles include some background.

| Area and frames | Mean luma | P95 luma | Mean red minus blue |
|---|---:|---:|---:|
| Post, 72 | 35.96 → 39.96 | 45.29 → 54.95 | −10.37 → −12.29 |
| Handrail, 72 | 50.12 → 51.98 | 67.02 → 67.58 | −12.53 → −13.19 |
| West wall, 70–74 | 90.24 → 90.19 | 116.84 → 116.94 | −16.38 → −16.49 |
| Lobby floor, 70–74 | 108.76 → 108.72 | 125.33 → 125.58 | 7.02 → 7.02 |
| East lower wall, 98–100 | 42.42 → 42.39 | 50.64 → 50.57 | −3.67 → −3.39 |
| West lower wall, 98–100 | 38.62 → 38.61 | 49.37 → 48.63 | −8.42 → −8.21 |

The post gains a cool highlight. The floor and wall averages change by less than 0.1. Small differences can come from video compression. At playback size, the change is subtle. Compared with the private reference at 12:31–12:38, the landing still looks symmetrical. The reference has irregular openings, deeper shadows and a much brighter patch of sky.

## Elapsed time per frame

[Previous times](descent1420.csv) · [New times](descent1421.csv) · [Previous counters](descent1420.trace.csv) · [New counters](descent1421.trace.csv)

Godot 4.8 used Forward+ and llvmpipe on the CPU. No hardware GPU was available. These are offline recordings. Playback at 30 fps gives no estimate of interactive performance. Times include the recorder. Frame 0 has no preceding frame. The first interval includes startup.

| Frames | Median in ms | P95 in ms | Maximum in ms |
|---|---:|---:|---:|
| 1–179 | 2704 → 2631 | 3466 → 3420 | 69700 → 74793 |
| 2–33 | 2751 → 2794 | 14299 → 14220 | 15329 → 16315 |
| 34–162 | 2704 → 2605 | 3369 → 3048 | 3933 → 3726 |

Frames 1, 2, 3, 5 and 9 exceeded ten seconds in both runs. The first interval increased by 5.09 seconds. The median for frames 34–162 fell by 3.65%. These separate runs do not isolate the shader cost.

## Fixed camera

[All 50 intervals](cost1421.csv) · [Test script](../tests/aggregate_cost.gd)

A uses the 1.4.20 surface shader. B uses the 1.4.21 shader. The camera approximates frame 72. The scene stays frozen in one process without a movie writer. Each interval ends after a draw and a forced sync. Each block runs each shader for five frames. Discard the first two intervals after each switch. Compare the median of the last three. The order is BA, AB, BA, BA, AB.

| Block | A in ms | B in ms | Change |
|---|---:|---:|---:|
| 0 | 4093 | 4239 | +3.58% |
| 1 | 3324 | 2856 | −14.07% |
| 2 | 2907 | 2783 | −4.27% |
| 3 | 3124 | 2931 | −6.20% |
| 4 | 3141 | 2969 | −5.48% |

The median change across five pairs is −5.48%. During block 0, the workload changed from 1,880 to 1,643 draw calls. Exclude that pair for a comparison at the same workload. The four remaining pairs have 558,482 primitives and 1,643 draw calls each. Their median change is −5.84%. The small sample and the spread limit the conclusion. The combined shader changes reduced time in these four pairs. The test cannot identify the cost of each change or explain all of the previous slowdown.

## Repeat the checks

Run from the project root with Godot 4.8, a graphics display, FFmpeg and NumPy. Keep the first 180 frames of the movie. The Python command checks the published recordings and logs.

```sh
git show v1.4.20:shaders/materials/field_surface.gdshader > /tmp/previous1420.gdshader
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --audio-driver Dummy --script tests/aggregate_cost.gd -- /tmp/previous1420.gdshader /tmp/cost1421.csv --landing
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/stairs.avi --script tests/descent.gd -- /tmp/stairs.csv --trace
python3 tools/testing/rail_return.py
```
