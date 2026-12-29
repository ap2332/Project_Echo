# Dry plaster aggregate · 1.4.12

[Before](../screenshots/Descent1411.mp4) · [After](../screenshots/Descent1412.mp4) · [Compare with sound](../screenshots/AggregateComparison.mp4) · [Regional data](aggregate_regions.csv) · [Texture data](aggregate_scales.csv) · [Old times](descent1411.csv) · [New times](descent1412.csv)

![Old wall above new wall at 0.4 seconds](../screenshots/AggregateDetail.png)

## Dry plaster

The [last pass](seepage.md) concentrated dark marks near the window but lost some texture on dry plaster. The new material samples the same surface at two levels of detail. Their difference controls the colour, height and roughness of small grains. The grain pattern has its own orientation. The leak mask and the large patches are unchanged. The effect fades as the wall recedes. It does not change the camera, screen effects or geometry.

In the video at 0.4 s the bright grains on the left are easier to see between vertical stains. The stairs and exit still look similar at 2.78 and 5.16 s. The supplied reference at 12:33.83–12:34.30 has larger broken edges, a dark opening and irregular islands of remaining finish. The new grain is still too evenly distributed to give the same impression.

## Surface measurements

The original sample is 224 × 80 pixels at (324, 159) in the game at 0.4 s. The supplied reference uses (758, 235) at 12:33.833 after scaling to 1280 × 720. The wider check adds crops at x = 548 and 772. It uses all three crops in frames 11–15. These fixed screen areas include different pieces of the wall as the camera moves.

Each pair is the mean absolute luma difference between pixels at the given spacing, first horizontally and then vertically. The last two rows average 15 measurements per build. The game and reference differ in viewpoint, scene, compression and lighting. The numbers describe the images. They do not measure realism or prove that viewers cannot distinguish the games.

| Source | Mean Y | Red minus blue | 1 px | 4 px | 16 px |
| --- | ---: | ---: | ---: | ---: | ---: |
| Reference | 69.09 | -43.23 | 7.21 / 7.91 | 13.63 / 14.10 | 18.61 / 18.30 |
| 1.4.11 | 74.29 | -42.07 | 2.52 / 2.61 | 7.46 / 6.63 | 12.62 / 9.65 |
| 1.4.12 | 73.27 | -40.38 | 4.19 / 4.73 | 12.39 / 12.65 | 17.71 / 15.23 |
| 1.4.11 average | 59.90 | -33.34 | 2.18 / 2.07 | 5.89 / 5.29 | 9.42 / 7.70 |
| 1.4.12 average | 59.08 | -32.49 | 3.43 / 3.51 | 9.20 / 9.28 | 12.77 / 11.49 |

## Controls and exposure

All 180 logged samples match for position, angles, speed, eye height and exposure gain. Gain was 1.00000 at frame 0, 1.35145 at frame 34 and 1.36112 at frame 179. The table gives averages over each frame range. Y uses 0.2126 R + 0.7152 G + 0.0722 B on decoded 8-bit RGB. Small changes can come from encoding.

| Area | Frames | Mean Y, old → new | P05–P95, old → new | Red minus blue, old → new |
| --- | ---: | ---: | ---: | ---: |
| Window end | 11–15 | 66.56 → 65.50 | 38.61–90.37 → 37.05–95.34 | -32.67 → -31.75 |
| Mid wall | 11–15 | 61.08 → 60.34 | 40.75–81.33 → 38.44–86.27 | -35.28 → -34.51 |
| Far wall | 11–15 | 43.28 → 42.99 | 33.18–52.54 → 32.20–54.11 | -17.59 → -17.41 |
| Enamel | 11–15 | 45.05 → 45.06 | 33.21–59.70 → 33.20–59.83 | -15.92 → -15.83 |
| Hall | 62–64 | 112.05 → 112.07 | 95.02–130.06 → 94.97–129.84 | 8.13 → 8.19 |
| Left wall | 70–81 | 53.43 → 53.41 | 35.05–72.13 → 35.05–72.08 | -10.64 → -10.67 |
| Exit | 145–155 | 102.79 → 102.79 | 49.55–154.67 → 49.52–154.63 | 2.87 → 2.82 |

## Detail in motion

The [tracking script](../tools/testing/grain_motion.py) subtracts a local 9 × 9 mean and follows 16 patches of 40 × 40 pixels across each adjacent pair of frames from 11 through 15. It finds the best translation within ±16 pixels on the average of the two clips. It applies the same offset to each clip. None of the [64 matches](aggregate_motion.csv) reached the search boundary.

Median local standard deviation rose from 3.72 to 6.64. Median normalized correlation between adjacent patches rose from 0.787 to 0.859. This supports the impression that the extra contrast moves with the surface during this brief turn. The test cannot exclude shimmer at other distances or speeds.

## Offline timing

Godot 4.8 Forward+ ran on llvmpipe without a hardware GPU. The Low preset used FXAA at scale 1.0. No interaction input was used. The two videos each contain the first 180 frames of a 185-frame recording and six seconds of stereo audio. Playback is 1280 × 720 at 30 fps. The comparison uses the new audio track. Wall time includes the wait for the next process frame. Frame zero has no preceding sample and is excluded below.

| Run | Frames | Median ms | P95 ms | Maximum ms |
| --- | ---: | ---: | ---: | ---: |
| 1.4.11 | 1–179 | 3030.862 | 4298.810 | 101176.447 |
| 1.4.12 | 1–179 | 3345.310 | 5042.559 | 94887.019 |
| 1.4.11 | 34–162 | 3010.642 | 3637.587 | 5477.553 |
| 1.4.12 | 34–162 | 3218.971 | 4121.783 | 4952.724 |

The walking interval (34–162) took 6.92% longer per frame at the median. The short wall view (11–15) rose from 2876.099 to 4031.171 ms (+40.16%). The exit (145–155) fell from 3237.985 to 3043.756 ms (−6.00%). The two complete captures took 13 min 06 s and 14 min 02 s.

## Fixed view

The [fixed camera test](../tests/aggregate_cost.gd) switches 44 shared materials between 1.4.11 (A) and 1.4.12 (B). It uses one Godot process without movie encoding. Each interval ends after a draw and a rendering server sync. The first attempt ran out of memory during packaging and produced no samples. An [interrupted 720p run](aggregate_cost720.csv) then recorded 43 intervals before a second memory failure. In block 2 one A frame took 273220.708 ms under memory pressure. Across blocks 1–3 the median difference was −2.57%. Removing block 2 changed it to +22.48%. Block 3 followed the stall. Using only block 1 gives −11.13%. These unstable numbers cannot establish a shader cost.

The image below shows the interrupted run during warm-up. The two sides have different lighting and draw counts. Use the matched movies for visual comparison.

![Warm-up only, A left and B right](../screenshots/AggregateFixed.jpg)

### 640 × 360

After moving export templates out of shared memory, a separate run completed. All retained draws used 575489 primitives and 1713 draw calls. The [raw log](aggregate_cost.csv) includes all 50 intervals. Exclude warm-up block 0 and the first draw of each five-draw group. The remaining order is AB, BA, BA, AB. Each variant has 16 samples.

| Block | A median ms | B median ms | Change |
| --- | ---: | ---: | ---: |
| 1 | 1266.98 | 1196.99 | -5.52% |
| 2 | 1299.59 | 1127.17 | -13.27% |
| 3 | 1600.66 | 1461.11 | -8.72% |
| 4 | 1276.85 | 1197.15 | -6.24% |
| All | 1310.70 | 1222.11 | -6.76% |

### 1280 × 720 repeat

The [repeat at movie resolution](aggregate_retry720.csv) completed all 50 intervals. The same selection kept 16 per variant. Each frame used 672495 primitives and 1715–1717 draw calls.

| Block | A median ms | B median ms | Change |
| --- | ---: | ---: | ---: |
| 1 | 2614.88 | 2894.29 | +10.69% |
| 2 | 2604.90 | 2654.65 | +1.91% |
| 3 | 2772.12 | 2827.44 | +2.00% |
| 4 | 3180.03 | 2833.19 | -10.91% |
| All | 2699.61 | 2818.39 | +4.40% |

The larger test showed a 4.40% increase overall. The direction varied across blocks and resolutions. The shader adds two texture reads and arithmetic on the affected wall. This comparison did not reproduce the 40% spike from the brief wall view. It cannot separate the extra shader work from host load, draw batching or differences in the moving view. The offline times do not predict interactive GPU performance.


## Reproduction

For the smaller test use `--resolution 640x360` in the last command. Use Python 3, NumPy and FFmpeg from the repository root. The [measurement script](../tools/testing/mineral.py) checks the camera logs and reuses the [previous crop coordinates](../tools/testing/plaster.py). The second command requires the original private reference file.

```sh
python3 tools/testing/mineral.py --pair 1411 1412
python3 tools/testing/mineral.py --pair 1411 1412 --reference /path/to/reference.mp4 > /tmp/aggregate_scales.csv
python3 tools/testing/grain_motion.py
git show v1.4.11:shaders/materials/field_surface.gdshader > /tmp/old1411.shader
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --audio-driver Dummy --script tests/aggregate_cost.gd -- /tmp/old1411.shader /tmp/cost.csv
```
