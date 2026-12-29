# Weathered metal · 1.4.17

[Before](../screenshots/Descent1416.mp4) · [After](../screenshots/Descent1417.mp4) · [Comparison](../screenshots/OxideComparison.mp4) · [Frame 99](../screenshots/OxideDetail.png)

Pause at 3.3 seconds. The left cover has patches of corrosion. The smaller cover on the right has vents and a cooler finish. The pipes now reflect light in short sections. Their silhouette is closer to the dark structures in the private reference around 12:31–12:38. The wall still has less surface variation. Some clips and vertical pipes lose detail in the shadows.

The change affects one mesh with 2,840 triangles and its material. The shader varies roughness with wear and concentrates stains under the fittings. No filters, camera changes or combat input were used in this comparison.

## Local measurements

[Raw region data](oxide_regions.csv) · [Previous times](descent1416.csv) · [Current times](descent1417.csv)

Both 720p stereo walks have 180 identical motion and exposure samples. Gain ranges from 1.00 to 1.38. It rises from 1.37939 to 1.37962 in frames 81–87. Measurements use decoded RGB from the original walks. Luma uses weights 0.2126, 0.7152 and 0.0722 on a 0–255 scale. Rows for frames 81–87 average the per-frame statistics. The other rows use small fixed rectangles at frame 99. These include some background.

| Region | Mean luma | P05 | P95 | Mean red minus blue |
|---|---:|---:|---:|---:|
| Lintel, 81–87 | 69.44 → 47.06 | 34.85 → 20.39 | 138.79 → 60.57 | −11.24 → −9.80 |
| Pier, 81–87 | 61.43 → 44.45 | 41.01 → 14.65 | 118.17 → 53.30 | −7.79 → −6.70 |
| Lobby floor, 81–87 | 114.37 → 114.37 | 95.36 → 95.35 | 132.82 → 132.77 | 8.27 → 8.23 |
| Left cover | 103.25 → 32.94 | 90.36 → 16.43 | 129.00 → 45.58 | −0.34 → −2.56 |
| Right cover | 112.60 → 30.26 | 97.36 → 10.81 | 137.64 → 45.81 | 2.32 → −13.04 |
| Left pipe | 86.03 → 24.51 | 45.44 → 3.43 | 125.81 → 50.15 | −12.96 → −4.32 |
| Clip | 76.72 → 18.29 | 31.87 → 4.44 | 132.74 → 42.44 | −11.76 → −7.34 |

The covers now differ by 10.49 levels in the red minus blue measure. Both still lean cool. The low fifth percentiles on the pipe and clip warrant a check of indirect light on the metal.

## Wall time per frame in milliseconds

Godot 4.8 used Forward+ and CPU rendering with llvmpipe. There was no hardware GPU. The 30 fps playback rate is fixed for offline recording. Elapsed times include recording overhead. Frame 0 has no preceding recorded frame. The first interval includes startup.

| Frames | Median before → after | P95 before → after | Maximum before → after |
|---|---:|---:|---:|
| 1–179 | 3240 → 3036 | 4164 → 3648 | 90045 → 77337 |
| 34–162 | 3222 → 3012 | 3847 → 3552 | 12598 → 12035 |
| 60–119 | 3324 → 3117 | 3961 → 3523 | 4254 → 3602 |

Frame 46 took 12,598 and 12,035 ms in the two captures. At the same pose in [1.4.12](descent1412.csv), [1.4.13](descent1413.csv), [1.4.14](descent1414.csv) and [1.4.15](descent1415.csv), it took 3,737, 2,779, 3,845 and 3,418 ms. The spike first appears with the service mesh. Those logs lack pipeline counters. A cold and warm replay with the same camera and a mesh visibility control would help isolate it. These runs do not establish a speedup.

## Reproduce

Run the checks from the project directory with Godot, NumPy and FFmpeg. Use a graphics display for the last command. Keep the first 180 frames of the movie.

```sh
godot --headless --script tests/conduit.gd
python3 tools/testing/oxide.py
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/stairs.avi --script tests/descent.gd -- /tmp/stairs.csv
```
