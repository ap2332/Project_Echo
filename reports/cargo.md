# Rack 02 after a partial unload · 1.3.21

[Before](../screenshots/PaneAfter.mp4) · [After](../screenshots/CargoAfter.mp4) · [Side by side](../screenshots/CargoComparison.mp4) · [Regional data](cargo_regions.csv)

![Frame 55 at rest and frame 146 during the turn](../screenshots/CargoDetail.png)

Three pallets now carry 14 cartons in place of 32 repeated boxes. The camera can see the rear aisle through the lower shelf. The middle shelf has an open carton with four uneven flaps. Tape, labels, surface wear and roughness vary by box. No global exposure, blur or exterior setting changed.

At 0.93 and 2.43 seconds the gaps remain visible as the camera turns. The front flap is hard to read in shadow. The gray bins and boxes on the rear rack still form regular rows. The supplied reference at 12:25.53 and 12:45.53 shows raised paint flakes and debris that breaks up window light. The locations differ. The comparison is qualitative and does not establish visual parity.

## Exposure and color

The two logs match on all 600 frame indices, positions, angles and gain values. Gain at 0, 3, 4, 5.55, 6.88 and 9.83 seconds was 1.083, 1.380, 1.175, 0.999, 0.868 and 0.740.

Each pair gives 1.3.20 → 1.3.21. The table uses averages of per-frame measurements. Y = 0.2126 R + 0.7152 G + 0.0722 B for decoded 8-bit RGB. Negative R − B indicates a blue bias. The last column measures spatial variation in that difference. Each rectangle can include newly visible background, so these values describe the view and cannot isolate material properties.

| Region | Frames | Mean Y | Mean R − B | SD of R − B |
|---|---|---:|---:|---:|
| Lower cartons | 0–71 | 83.47 → 76.11 | 37.90 → 30.40 | 17.32 → 26.74 |
| Middle cartons | 0–71 | 69.54 → 53.09 | 24.82 → 21.27 | 19.13 → 26.74 |
| Left cartons | 0–71 | 105.57 → 76.57 | 49.83 → 32.90 | 11.90 → 36.79 |
| Gray bins | 0–71 | 52.20 → 52.22 | −11.10 → −11.20 | 6.15 → 6.35 |
| Sunlit floor | 0–71 | 195.15 → 195.22 | 57.91 → 57.89 | 4.07 → 3.99 |
| Shaded floor | 0–71 | 55.44 → 55.48 | −6.42 → −6.35 | 1.00 → 0.95 |
| Cartons during turn | 146 | 78.58 → 78.50 | 22.29 → 19.10 | 25.17 → 30.25 |
| Blue wall | 180 | 67.31 → 67.35 | −28.11 → −28.16 | 12.48 → 12.50 |

During the turn, the 5th to 95th percentile range on the cartons widened from 45.6–134.3 to 37.8–154.8. Mean Y changed by less than 0.1. The opening in the sky retained 9.680% near-white pixels (Y ≥ 250) over frames 300–539 in both versions. The full view averaged 0.177% near white and mean Y was 115.23 in each run. Sky opening, tree crown and pavement mean Y stayed at 219.30, 78.84 and 118.26. This threshold alone cannot identify sensor clipping.

## Offline frame times in milliseconds

| Run | Median | P95 | P99 | Maximum | Median 0–3 s | Median 5–9 s |
|---|---:|---:|---:|---:|---:|---:|
| [1.3.20](pane_after.csv) | 3558.9 | 6135.3 | 7441.6 | 9213.8 | 5109.9 | 3139.7 |
| [1.3.21](cargo_after.csv) | 3522.1 | 5466.5 | 6292.5 | 7008.8 | 4884.7 | 3043.7 |

Godot 4.8 used Forward+ Low, FXAA, scale 1 and llvmpipe on two virtual CPUs. No hardware GPU was available. After five warmup frames, frame_ms includes synchronous readback. The log lists JPEG save time separately. H.264 encoding ran concurrently. The median fell 1.0% across two runs. Host variation limits any inference about rendering cost. The [earlier shader tests](cloud.md) did not establish a single cause for the 26.8% increase in 1.3.8.

Each silent recording has 600 native 1920 × 1080 frames with a fixed time step. Playback takes 10 seconds at 60 fps. The comparison shows two 960 × 540 views. An interrupted capture was excluded. The new clip and log come from one complete run. Only the environment camera ran. No weapon code changed or ran. Both desktop packages passed a byte comparison of the game data. Neither package was launched.

## Reproduction

Follow the [capture procedure](sill.md#reproduction) at each tag. Run `python3 tools/testing/cargo.py` in the project root with FFmpeg and NumPy. Run `godot --headless --script tests/cargo_support.gd` to check the carton bodies. The minimum support margin was 7.17 mm. The test excludes flaps and nearby props.
