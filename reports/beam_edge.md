# Broken beam edge · 1.4.24

[Before](../screenshots/Descent1423.mp4) · [After](../screenshots/Descent1424.mp4) · [Comparison with sound](../screenshots/BeamEdgeComparison.mp4) · [Frame 84](../screenshots/BeamEdgeDetail.png)

At 2.8 seconds, look above the opening. A deeper section of the beam wraps around the right corner. The center has a gap and the left side has a shorter section. The [mesh](../scripts/rendering/slab_edge.gd) keeps the same 6,000 triangles. The [geometry test](../tests/slab_edge.gd) checks face direction, height and the location of the lower edge. The collision slab stays in place. The [shader](../shaders/materials/slab_edge.gdshader) approximates local shade and light from the window. It does not change the baked light or cast new shadows on nearby objects.

## Two lighting trials

![First trial above and final trial below](../screenshots/BeamEdgeTrials.png)

The upper crop shows the first trial. The lower crop shows the added reflection on the vertical fracture. In the region x 694–813 and y 177–195 of frame 84, mean luma went from 8.10 to 16.07. P05–P95 went from 5.93–11.93 to 11.08–27.08. These samples use decoded Godot movie frames before MP4 conversion. The final fracture is still dark. Some grooves appear vertical and regular. The reference at 12:31–12:37 has deeper cavities and larger openings.

## Matched recordings

[Region values](beam_edge_regions.csv) · [Analysis](../tools/testing/beam_edge.py)

The recordings have 180 matching poses and gain samples. Gain at frame 84 is 1.37952. Luma uses decoded RGB values from 0 to 255 and weights of 0.2126, 0.7152 and 0.0722. The rectangles at the break include different surfaces because the shape changed. The upper face and the floor serve as controls.

| Frame 84 | Mean luma | P05 | P95 | Red minus blue |
|---|---:|---:|---:|---:|
| West break | 52.51 → 15.77 | 38.99 → 11.00 | 65.95 → 26.00 | −12.17 → −5.58 |
| West corner | 50.18 → 21.18 | 22.00 → 11.00 | 66.50 → 42.81 | −2.22 → −4.91 |
| Upper face | 47.16 → 47.21 | 42.81 → 42.81 | 52.16 → 52.31 | −14.90 → −14.85 |
| Lobby floor | 120.88 → 120.94 | 102.50 → 102.50 | 140.40 → 140.40 | 8.86 → 8.81 |

At frame 84 both runs reported 1,528 draw calls and 569,737 primitives. The side-by-side video shows the lower edge passing in front of part of the conduit from 2.3 to 3.3 seconds.

## Elapsed time per frame

[Previous times](descent1423.csv) · [New times](descent1424.csv) · [Previous counters](descent1423.trace.csv) · [New counters](descent1424.trace.csv)

Godot 4.8 used Forward+ with llvmpipe on the CPU. No hardware GPU was available. The six-second stereo walks use Low settings at full 1280 × 720 resolution. The 30 fps playback rate does not measure interactive performance. Times include recorder overhead. Frame 0 has no preceding draw. The first interval includes startup.

| Frames | Median in ms | P95 in ms | Maximum in ms |
|---|---:|---:|---:|
| 1–179 | 3022 → 2983 | 4764 → 3743 | 96775 → 85503 |
| 34–162, movement | 2961 → 2894 | 3472 → 3415 | 11439 → 11588 |
| 70–98, beam in view | 3025 → 3180 | 3429 → 3506 | 3799 → 3812 |

During movement the median fell by 2.2%. During frames 70–98 it rose by 5.1%. Separate runs on a shared CPU cannot isolate the cost of the shader.

## Stall at frame 44

[Phase log in microseconds](descent1424.phases.csv) · [CPU samples in seconds](descent1424.cpu.csv)

At frame 44, the interval was 11,587.644 ms. The time before the Godot pre-draw signal was 1.727 ms. The interval between the pre-draw and post-draw signals was 11,459.770 ms. The time after the post-draw signal was 126.147 ms. The earlier trial also stalled during draw at frame 45. Pipeline counters in the final run stayed at 54, 90, 0 and 93 across frames 41–46.

A separate Linux sampler read the user and system CPU ticks of each Godot thread about every 250 ms. It assigned each sample to the frame after the last flushed trace row. Times are approximate because samples can cross frame boundaries. The first sample is a baseline. CPU seconds can overlap on two cores.

| Interval | Main thread | Threads named llvmpipe | Other threads |
|---|---:|---:|---:|
| 43 | 0.05 | 4.27 | 1.29 |
| 44 | 0.09 | 4.13 | 10.80 |
| 45 | 0.08 | 4.46 | 1.53 |

The extra CPU time is concentrated outside the main thread and the named llvmpipe workers. These groups include no call stacks. This evidence cannot identify a specific driver operation, shader or asset.

## Reproduce

Use Godot 4.8 with a graphics display, FFmpeg and NumPy. Keep the first 180 frames. The Python check uses the published recordings and logs. The optional Linux CPU sampler ran separately.

```sh
godot --headless --script tests/slab_edge.gd
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/stairs.avi --script tests/descent.gd -- /tmp/stairs.csv --trace --phases
python3 tools/testing/beam_edge.py
```
