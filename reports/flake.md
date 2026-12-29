# Loose plaster · 1.4.15

[Before](../screenshots/Descent1414.mp4) · [After](../screenshots/Descent1415.mp4) · [Compare with sound](../screenshots/FlakeComparison.mp4) · [Regional data](flake_regions.csv) · [Texture data](flake_scales.csv) · [Old times](descent1414.csv) · [New times](descent1415.csv)

![Old wall above new wall at 0.4 seconds](../screenshots/FlakeDetail.png)

## Surface geometry

The [previous material](lime.md) gave the exposed mortar a warmer edge. Eight strips of chipped plaster now project from the wall. Each strip has a sloped face, a broken edge and a darker underside. One mesh contains 2824 triangles. Its furthest point is 20 mm from the wall. It uses the existing concrete and weather textures. The shader approximates local shade. The fragments do not cast dynamic shadows or affect movement. The lights, exposure and camera effects are unchanged.

In the matched walk, pause at 0.4 seconds. The broken edges are subtle above the rail. The stairs and exit look similar at 2.78 and 5.16 seconds. The supplied reference at 12:33.83–12:34.32 has a much larger opening and more depth between surfaces. This change only affects the top layer of the wall.

## Lateral inspection

[Watch the separate camera slide](../screenshots/FlakeSlide.mp4) · [Endpoint changes](flake_slide.csv) · [Displacements](flake_depth.csv)

After the timed walk the camera moves 1.12 m horizontally along the wall at a perpendicular distance of 1.075 m. The player and lens overlay are hidden. The silent clip shows source frames 183–220. In a first trial the edges projected up to 52 mm and produced large black triangles at an angle. The final mesh sits closer to the wall with a gentler slope. Small angular seams remain.

The two stationary endpoints toggle only the added mesh. In the original recording, frames 182 and 183 differ by at least 10 grey levels at 16540 pixels. Frames 221 and 220 differ at 20233 pixels. This includes compression effects. The [shift test](../tools/testing/flake_depth.py) uses 32 × 32 patches with at least 96 changed pixels and searches horizontal offsets of 464–520 pixels. It matches the original wall and the signed on-minus-off images separately. Both correlations must reach 0.55 with no match on the search boundary. Of 47 patches, 44 qualify. Median wall and edge motion are 484 and 485 pixels. The median extra displacement is one pixel (P10–P90 of 0–1). This small effect is close to the resolution of the test.

In the walking clip [tracked patch](flake_motion.csv) correlation changed from 0.796 to 0.794. Local contrast changed from 6.37 to 6.38. The [tile log](flake_tiles.csv) shows that spatial variation in mean brightness stayed close to 14.72.

## Surface measurements

The original sample is 224 × 80 pixels at (324, 159) in the game at 0.4 s. The supplied reference uses (758, 235) at 12:33.833 after scaling to 1280 × 720. The wider check adds crops at x = 548 and 772. It uses all three crops in frames 11–15. These fixed screen areas include different pieces of the wall as the camera moves.

Each pair is the mean absolute luma difference between pixels at the given spacing, first horizontally and then vertically. The last two rows average 15 measurements per build. The game and reference differ in viewpoint, scene, compression and lighting. The numbers describe the images. They do not measure realism or prove that viewers cannot distinguish the games.

| Source | Mean Y | Red minus blue | 1 px | 4 px | 16 px |
| --- | ---: | ---: | ---: | ---: | ---: |
| Reference | 69.09 | -43.23 | 7.21 / 7.91 | 13.63 / 14.10 | 18.61 / 18.30 |
| 1.4.14 | 79.33 | -29.61 | 5.03 / 5.72 | 14.55 / 14.62 | 20.06 / 17.95 |
| 1.4.15 | 78.05 | -29.76 | 4.94 / 5.63 | 14.44 / 14.55 | 20.69 / 18.51 |
| 1.4.14 average | 59.95 | -22.22 | 3.64 / 3.77 | 9.56 / 9.52 | 13.23 / 12.30 |
| 1.4.15 average | 59.37 | -22.22 | 3.60 / 3.74 | 9.50 / 9.49 | 13.38 / 12.49 |

## Controls and exposure

All 180 logged samples match for position, angles, speed, eye height and exposure gain. Gain was 1.00000 at frame 0, 1.35145 at frame 34 and 1.36112 at frame 179. The table gives averages over each frame range. Y uses 0.2126 R + 0.7152 G + 0.0722 B on decoded 8-bit RGB. Small changes can come from encoding.

| Area | Frames | Mean Y, old → new | P05–P95, old → new | Red minus blue, old → new |
| --- | ---: | ---: | ---: | ---: |
| Window end | 11–15 | 66.65 → 66.65 | 37.13–98.40 → 37.10–98.41 | -31.55 → -31.56 |
| Mid wall | 11–15 | 61.72 → 60.72 | 37.88–92.92 → 37.28–92.87 | -23.11 → -23.09 |
| Far wall | 11–15 | 43.03 → 43.03 | 32.21–53.74 → 32.24–53.76 | -17.44 → -17.41 |
| Enamel | 11–15 | 45.07 → 45.06 | 33.26–59.85 → 33.23–59.83 | -15.89 → -15.85 |
| Hall | 62–64 | 112.09 → 112.09 | 95.02–129.82 → 94.97–130.01 | 8.10 → 8.17 |
| Left wall | 70–81 | 53.41 → 53.41 | 35.08–72.08 → 35.12–72.09 | -10.67 → -10.67 |
| Exit | 145–155 | 102.80 → 102.79 | 49.57–154.63 → 49.53–154.64 | 2.84 → 2.85 |

## Offline timing

Godot 4.8 Forward+ ran on llvmpipe without a hardware GPU. The Low preset used FXAA at scale 1.0. No interaction input was used. The clips use the first 180 frames of each run with six seconds of stereo audio. The original run had 185 frames. The new run had 231 frames including the separate inspection. Playback is 1280 × 720 at 30 fps. The comparison uses the new audio track. Wall time includes the wait for the next process frame. Frame zero has no preceding sample and is excluded below.

| Run | Frames | Median ms | P95 ms | Maximum ms |
| --- | ---: | ---: | ---: | ---: |
| 1.4.14 | 1–179 | 4564.918 | 5883.300 | 112557.309 |
| 1.4.15 | 1–179 | 3271.303 | 3940.172 | 88893.686 |
| 1.4.14 | 34–162 | 4449.154 | 5486.555 | 6063.415 |
| 1.4.15 | 34–162 | 3246.447 | 3910.350 | 3999.356 |

The moving median fell 27.03% across separate offline recordings. This cannot establish a speedup. The two runs had different host conditions. The new 231-frame run took 14 min 12 s.

## Fixed camera

The [toggle test](../tests/aggregate_cost.gd) uses a single 720p process with the same wall shader. A hides the mesh and B shows it. The [50 raw intervals](flake_cost.csv) include warm-up block 0 and the first frame of each group. Excluding those samples gives 16 synchronized frame intervals per condition. Groups alternate in the order AB, BA, BA, AB.

| Block | A median ms | B median ms | Change |
| --- | ---: | ---: | ---: |
| 1 | 2954.55 | 2832.97 | -4.11% |
| 2 | 2871.70 | 2809.10 | -2.18% |
| 3 | 2823.97 | 2867.91 | +1.56% |
| 4 | 3170.27 | 2785.88 | -12.12% |
| All | 2897.70 | 2809.92 | -3.03% |

The mesh adds 2824 primitives and one draw call (1715 to 1716). No additional memory failure occurred. The pooled median was 3.03% lower with the mesh enabled, but individual blocks varied from −12.12% to +1.56%. This sample does not establish a speedup or predict performance on a hardware GPU.

## Reproduction

Use Python 3, NumPy and FFmpeg from the repository root. The [measurement script](../tools/testing/mineral.py) checks the camera logs and reuses the [previous crop coordinates](../tools/testing/plaster.py). The second command requires the original private reference file.

```sh
python3 tools/testing/mineral.py --pair 1414 1415
python3 tools/testing/mineral.py --pair 1414 1415 --reference /path/to/reference.mp4 > /tmp/flake_scales.csv
python3 tools/testing/mortar.py --pair 1414 1415
godot --headless --script tests/plaster_flakes.gd
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/stair.avi --script tests/descent.gd -- /tmp/stair.csv --inspect-plaster
python3 tools/testing/flake_slide.py /tmp/stair.avi 182,183 221,220
python3 tools/testing/flake_depth.py /tmp/stair.avi
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --audio-driver Dummy --script tests/aggregate_cost.gd -- --flakes /tmp/cost.csv
```
