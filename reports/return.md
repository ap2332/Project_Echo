# Light in the shadows · 1.4.18

[Before](../screenshots/Descent1417.mp4) · [After](../screenshots/Descent1418.mp4) · [Side by side](../screenshots/ReturnComparison.mp4) · [Frame 99](../screenshots/ReturnDetail.png)

## Why frame 46 matters

On the first recorded walk with the new shader, frame 46 took 12.17 seconds. On a second walk with the same shader and visibility schedule, it took 3.19 seconds. Both samples show 1,608 draw calls and 633,164 primitives. Both have the same cumulative pipeline counts for mesh, surface, draw and specialization (54, 88, 0, 91). These counters did not increase at the spike.

| Run in order | Frame 46, ms | Requested visibility at 46 | Raw data |
|---|---:|---|---|
| Previous material, delayed | 2900 | Off | [Times](delay1417.csv) · [Counters](delay1417.trace.csv) |
| New material, full walk | 12172 | On | [Times](descent1418.csv) · [Counters](descent1418.trace.csv) |
| New material, delayed | 2570 | Off | [Times](delay1418.csv) · [Counters](delay1418.trace.csv) |
| New material, repeat | 3193 | On | [Times](repeat1418.csv) · [Counters](repeat1418.trace.csv) |

The delayed runs keep the services hidden until frame 52. They hide them again at 58 and show them at 64. With the new material, specialization count increased from 90 to 91 at 52 (2,710 ms). It stayed at 91 at 64 (2,958 ms). The hidden sample at 46 has 8,520 fewer primitives. That difference equals three times the mesh triangle count.

The spike did not follow the first visibility request. The normal repeat also rules out a fixed cost of that geometry as a sufficient explanation. This pattern is consistent with a one-time cost after a material change. The runs shared caches. There is no driver trace or controlled cache reset to establish which component caused the delay. Godot counters are cumulative snapshots and can lag the work. The spike remains in the full walk.

## Image check

The mesh is outside the lightmap. The shader approximates reflected light from the piers and floor on the metal. The cable keeps its original shading. At 3.3 seconds the left cover has a warm cast and the right one stays cool. The change is subtle during movement. The pipe has more shadow detail. The darkest part of the clip still approaches black. The stair walls have less variation and the rail highlights are more uniform than in the private reference at 12:31–12:38.

[Region data](return_regions.csv) · [Previous walk times](descent1417.csv)

The 180 poses and gain values match exactly. Gain ranges from 1.00 to 1.38. The following values use decoded RGB on a 0–255 scale with luma weights 0.2126, 0.7152 and 0.0722. The first three rows average per-frame statistics for frames 81–87. The other samples use frame 99. Small rectangles include some wall pixels.

| Area | Mean luma | P05 | P95 | Mean red minus blue |
|---|---:|---:|---:|---:|
| Lintel | 47.06 → 47.08 | 20.39 → 20.23 | 60.57 → 60.49 | −9.80 → −9.94 |
| Pier | 44.45 → 45.77 | 14.65 → 18.98 | 53.30 → 53.44 | −6.70 → −6.16 |
| Lobby floor | 114.37 → 114.38 | 95.35 → 95.35 | 132.77 → 132.91 | 8.23 → 8.21 |
| Left cover | 32.94 → 41.89 | 16.43 → 22.85 | 45.58 → 58.13 | −2.56 → 2.98 |
| Right cover | 30.26 → 38.63 | 10.81 → 12.66 | 45.81 → 54.17 | −13.04 → −15.46 |
| Left pipe | 24.51 → 27.66 | 3.43 → 10.00 | 50.15 → 50.43 | −4.32 → −2.10 |
| Clip | 18.29 → 23.65 | 4.44 → 4.43 | 42.44 → 52.87 | −7.34 → −7.05 |

## Wall time per frame in milliseconds

Godot 4.8 Forward+ used llvmpipe on the CPU without a hardware GPU. The stereo videos play at 30 fps offline. The times include capture overhead. Frame 0 lacks a preceding frame. The first interval includes startup. The two full walks do not establish a speedup.

| Frames | Median before → after | P95 before → after | Maximum before → after |
|---|---:|---:|---:|
| 1–179 | 3036 → 2878 | 3648 → 3708 | 77337 → 79660 |
| 34–162 | 3012 → 2871 | 3552 → 3396 | 12035 → 12172 |
| 60–119 | 3117 → 2904 | 3523 → 3331 | 3602 → 3741 |

## Repeat the test

Use Godot, FFmpeg and NumPy. The Python script checks the published recordings and all four traces. The last command records a fresh walk. Keep the first 180 frames. For the 72-frame controls, replace `--trace` with `--delay-services` or `--short-trace` and use different output names. The first delayed control used the 1.4.17 material with the instrumented script.

```sh
godot --headless --script tests/conduit.gd
python3 tools/testing/return_light.py
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/stairs.avi --script tests/descent.gd -- /tmp/stairs.csv --trace
```
