# North stair descent · 1.4.7

[Before](../screenshots/Descent146.mp4) · [After](../screenshots/Descent147.mp4) · [Compare](../screenshots/DescentComparison.mp4) · [Before timing](descent146.csv) · [After timing](descent147.csv) · [Regional samples](descent_regions.csv)

[Follow-up timing check with four material and geometry combinations](stair_cost/README.md)

![Same steps at 1.4 seconds, before above and after below](../screenshots/DescentDetail.png)

## Visible changes

Start with the window behind the camera. Turn down toward the steps and walk to the hall. The new metal strips catch light on their bevels. They have dark inserts, small dents and five breaks across the flight. Dust collects along the sides. Small fragments sit near the rails. The changes affect the visible surface only. The collision surface, camera, lights and controls stay the same.

The strips remain fairly straight. In a short sequence around 1.4 s the highlights move along the edges. No obvious flashes or floating chips stood out in the samples. This check cannot exclude artifacts elsewhere. The supplied reference at 12:32–12:36 has an irregular opening above the stair, larger areas in deep shade and stronger cool light on the wall. The Echo landing and wall still look more uniform. The views differ. This is a visual review of samples from a reduced reference copy. No blind test has established visual equivalence.

## Matched views

Godot 4.8 recorded both runs with the same movement script. Only look and walk inputs were used. All 180 rows match through the gain column at the logged precision. Gain at frames 0, 34, 60, 120 and 179 was 1.00000, 1.35145, 1.37658, 1.37997 and 1.36112. Both runs ended at (-23.403, 0.001, -2.171).

| Area | Frames inclusive | Mean Y before → after | P05–P95 before → after | Mean red minus blue before → after |
|---|---|---|---|---|
| Upper steps | 40–54 | 114.07 → 109.80 | 62.15–139.24 → 47.91–146.71 | −4.28 → −3.27 |
| Left wall | 70–81 | 57.64 → 57.63 | 50.18–71.92 → 50.14–71.85 | −5.55 → −5.56 |
| Lower hall | 70–81 | 113.74 → 113.73 | 93.87–132.99 → 93.86–132.96 | 8.70 → 8.67 |

Each entry averages per-frame statistics from the decoded 1280 × 720 clips. Y uses 0.2126 R + 0.7152 G + 0.0722 B on 8-bit RGB. The red-blue difference indicates tint only. The upper steps show darker recesses and brighter edges. The two control areas change very little. Compression can affect small differences. See [sample coordinates and calculations](../tools/testing/descent.py).

## Offline recording cost

| Build and frame range | Median ms | P95 ms | Maximum ms |
|---|---:|---:|---:|
| 1.4.6 · 1–179 | 3285.159 | 4712.369 | 59268.903 |
| 1.4.7 · 1–179 | 3723.196 | 4998.795 | 142249.189 |
| 1.4.6 · walk 34–162 | 3253.281 | 4680.907 | 5836.943 |
| 1.4.7 · walk 34–162 | 3722.274 | 4714.730 | 14545.059 |

The raw logs include frame zero. The first interval has no preceding movie sample, so the summaries exclude it. Frames 1 and 2 in 1.4.7 took 142.25 and 57.33 seconds. The median rose 13.3% overall and 14.4% during the walk. Startup alone cannot explain the increase.

Forward+ ran on llvmpipe with two virtual CPUs and no hardware GPU. Godot reported 602.72 → 744.63 s in the software graphics path and 8.27 → 9.51 s for encoding across 185 frames. Total recording time went from 12 min 34 s to 16 min 29 s. The new strip mesh has 6670 triangles. One run per version cannot isolate its cost from shader startup and host load. Some headless checks overlapped the earlier run. Repeat with a warm cache and toggle the mesh and material separately before assigning a cause.

The movies use the first 180 frames (6 s at 30 fps). Playback rate does not measure game performance. Both clips have stereo AAC. The comparison uses the new audio. The new clip measured −33.5 LUFS integrated and −17.7 dBTP. The package data for both platforms matched the exported pack byte for byte. The pack started in headless mode. Desktop launchers were not tested.

## Repeat

Use the [same script](../tests/descent.gd) in both source trees. Copy it to the earlier tree first. Use a different output path for each run.

```sh
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/stair.avi --script tests/descent.gd -- /tmp/stair.csv
godot --headless --script tests/tread_edges.gd
python3 tools/testing/descent.py
```

Run the last two checks in 1.4.7. The Python check reads the published clips and CSV files. It requires FFmpeg and NumPy.
