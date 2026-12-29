# North landing · 1.4.8

[Before](../screenshots/Descent147.mp4) · [After](../screenshots/Descent148.mp4) · [Compare with sound](../screenshots/RevealComparison.mp4) · [Old timing](descent147.csv) · [New timing](descent148.csv) · [Regional data](reveal_regions.csv)

![Landing at 2.10 seconds. The original view is above the new one.](../screenshots/RevealDetail.png)

## What to look for

At 1.6–2.8 s look below the rail posts. The new cement layer turns under the slab on three sides. It has a chipped lower edge and oxide streaks under the posts. A local shading adjustment reduces the light under the landing and adds a cool return on the lower walls. The original collision, camera, lights and global effects are unchanged. The camera turns and walks down the stairs without interaction input.

The first trial had deep ripples along most of the edge. That recording was discarded. The final pass reduces the variation along the top and groups the larger chips. Vertical streaks remain visible on the side faces. The edge stays aligned with the railing in the samples at 1.97, 2.15 and 2.35 s. The hall at 5.1 s looks unchanged.

The supplied reference at 12:31–12:35 shows a more irregular opening, broader dark areas and stronger blue light across the upper wall. The two cameras face different directions. A review of the game clips and the reduced reference video does not establish visual equivalence.

## Regional measurements

Both runs have identical logged position, angles, speed, eye height and gain across all 180 frames at the recorded precision. Gain at frames 0, 34, 60, 120 and 179 was 1.00000, 1.35145, 1.37658, 1.37997 and 1.36112.

| Area and frames | Mean Y before → after | P05–P95 before → after | Mean red minus blue before → after |
|---|---:|---:|---:|
| Front edge 62–64 | 90.66 → 89.99 | 48.94–124.58 → 45.28–124.69 | −8.48 → −11.51 |
| Right edge 61–65 | 85.33 → 81.10 | 52.18–124.20 → 41.49–124.26 | −4.28 → −6.94 |
| Left side 70–81 | 57.63 → 53.41 | 50.14–71.85 → 35.03–72.14 | −5.56 → −10.63 |
| Hall 62–64 | 112.11 → 112.09 | 94.97–130.04 → 95.00–129.84 | 8.12 → 8.19 |
| Exit 145–155 | 102.80 → 102.79 | 49.48–154.71 → 49.57–154.62 | 2.86 → 2.86 |

The table averages per-frame statistics over fixed image rectangles. Each area can include adjacent surfaces as the camera moves. Y uses 0.2126 R + 0.7152 G + 0.0722 B on decoded 8-bit RGB. A more negative red minus blue value indicates a cooler tint. Small changes can come from compression. See [coordinates](../tools/testing/reveal.py) and [decoder](../tools/testing/descent.py).

## Timing limits

| Run | Median ms | P95 ms | Maximum ms |
|---|---:|---:|---:|
| 1.4.7 frames 1–179 | 3723.196 | 4998.795 | 142249.189 |
| 1.4.8 frames 1–179 | 3214.344 | 4128.690 | 82133.246 |
| 1.4.7 walk 34–162 | 3722.274 | 4714.730 | 14545.059 |
| 1.4.8 walk 34–162 | 3149.496 | 4083.660 | 18838.842 |

The CSV files include frame zero. The summary excludes it because it has no preceding movie sample. Walking median time fell 15.39% in this pair. The longest walking interval increased to 18.84 s at frame 42. The first interval took 82.13 s. The old recording came from the previous session. Cache state and host load can vary. The shared shader and local geometry changed together. These data cannot isolate the cause or demonstrate a repeatable speed gain. See the [earlier controlled test](stair_cost/README.md).

Godot 4.8 Forward+ used llvmpipe on two virtual CPUs without a hardware GPU. The low preset used FXAA and scale 1.0. Movie Maker took 16 min 29 s and 12 min 32 s for 185 frames each. Each stereo clip uses the first 180 frames at 1280 × 720 for 6 s of playback at 30 fps. The comparison uses the new AAC track. Its integrated loudness was −33.5 LUFS and true peak was −17.7 dBTP. Playback rate does not measure game performance.

## Checks

The mesh test checks triangle area, orientation, bounds and repeated installation. The Linux and Windows pack parts each reproduced the export byte for byte. The pack started in headless mode. The desktop launchers were not tested.

Use the [same capture command](descent.md#repeat) in each version. Run these checks with Godot 4.8, FFmpeg and NumPy in 1.4.8.

```sh
godot --headless --script tests/slab_edge.gd
python3 tools/testing/reveal.py
```
