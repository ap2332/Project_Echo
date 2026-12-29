# North window seepage · 1.4.11

[Before](../screenshots/Descent1410.mp4) · [After](../screenshots/Descent1411.mp4) · [Compare with sound](../screenshots/SeepageComparison.mp4) · [Regional data](seepage_regions.csv) · [Texture data](seepage_scales.csv) · [Old times](descent1410.csv) · [New times](descent1411.csv)

![Old wall above new wall at 0.4 seconds](../screenshots/SeepageDetail.png)

## Water paths and light

In the [previous run](mineral.md), dark patches covered most of the upper wall. The new material concentrates moisture near the window jamb, the top corner and one ceiling joint. The two sides of the stair have different paths. The joint is a shading feature. This test does not simulate water flow.

The surface normal now follows a small height variation across grains, pits and salt deposits. This changes the response to light from the north window. It does not change the wall outline or collision. The camera and full-screen effects are unchanged.

## Dark marks

The [local contrast check](../tools/testing/stair_spots.py) measures pixels at least 25% or 35% darker than the mean of their 33 × 33 neighbourhood. The table gives the mean percentage over frames 11–15 in the same [areas](../tools/testing/plaster.py) as the colour check. These values include paint loss, shadows and streaks. They cannot measure moisture directly. See [all 30 samples](seepage_spots.csv).

| Area | 25% darker, old → new | 35% darker, old → new |
| --- | ---: | ---: |
| Window end | 9.85% → 8.48% | 4.77% → 4.16% |
| Mid wall | 7.30% → 2.17% | 3.61% → 0.65% |
| Far wall | 9.28% → 1.36% | 4.77% → 0.26% |

The window end retains the largest cluster. The patches stay aligned with the stripe in five samples from 0.37 to 0.65 s. The dry span exposes some long parallel streaks again. The supplied reference at 12:33.83 has deeper openings and more irregular material boundaries.

## Surface measurements

The original sample is 224 × 80 pixels at (324, 159) in the game at 0.4 s. The supplied reference uses (758, 235) at 12:33.833 after scaling to 1280 × 720. The wider check adds crops at x = 548 and 772. It uses all three crops in frames 11–15. These fixed screen areas include different pieces of the wall as the camera moves.

Each pair is the mean absolute luma difference between pixels at the given spacing, first horizontally and then vertically. The last two rows average 15 measurements per build. The game and reference differ in viewpoint, scene, compression and lighting. The numbers describe the images. They do not measure realism or prove that viewers cannot distinguish the games.

| Source | Mean Y | Red minus blue | 1 px | 4 px | 16 px |
| --- | ---: | ---: | ---: | ---: | ---: |
| Reference | 69.09 | -43.23 | 7.21 / 7.91 | 13.63 / 14.10 | 18.61 / 18.30 |
| 1.4.10 | 63.82 | -37.58 | 2.66 / 2.95 | 7.85 / 7.99 | 14.82 / 13.74 |
| 1.4.11 | 74.29 | -42.07 | 2.52 / 2.61 | 7.46 / 6.63 | 12.62 / 9.65 |
| 1.4.10 average | 54.99 | -30.83 | 2.52 / 2.51 | 6.84 / 6.69 | 12.20 / 11.77 |
| 1.4.11 average | 59.90 | -33.34 | 2.18 / 2.07 | 5.89 / 5.29 | 9.42 / 7.70 |

The original crop now has a red minus blue value of −42.07, close to −43.23 in the reference. The mean 4-pixel differences across the 15 crops fell in both directions. The dry areas lost fine contrast as the dark patches receded. The next material pass should separate small aggregate from the moisture pattern.

## Controls and exposure

All 180 logged samples match for position, angles, speed, eye height and exposure gain. Gain was 1.00000 at frame 0, 1.35145 at frame 34 and 1.36112 at frame 179. The table gives averages over each frame range. Y uses 0.2126 R + 0.7152 G + 0.0722 B on decoded 8-bit RGB. Small changes can come from encoding.

| Area | Frames | Mean Y, old → new | P05–P95, old → new | Red minus blue, old → new |
| --- | ---: | ---: | ---: | ---: |
| Window end | 11–15 | 65.84 → 66.56 | 37.25–94.70 → 38.61–90.37 | -31.79 → -32.67 |
| Mid wall | 11–15 | 57.08 → 61.08 | 32.18–79.55 → 40.75–81.33 | -32.96 → -35.28 |
| Far wall | 11–15 | 38.68 → 43.28 | 23.33–52.61 → 33.18–52.54 | -15.50 → -17.59 |
| Enamel | 11–15 | 43.40 → 45.05 | 31.29–59.71 → 33.21–59.70 | -15.30 → -15.92 |
| Hall | 62–64 | 112.08 → 112.05 | 94.97–130.01 → 95.02–130.06 | 8.15 → 8.13 |
| Left wall | 70–81 | 53.42 → 53.43 | 35.21–72.10 → 35.05–72.13 | -10.69 → -10.64 |
| Exit | 145–155 | 102.80 → 102.79 | 49.54–154.69 → 49.55–154.67 | 2.84 → 2.87 |

## Offline timing

Godot 4.8 Forward+ ran on llvmpipe without a hardware GPU. The Low preset used FXAA at scale 1.0. No interaction input was used. The two videos each contain the first 180 frames of a 185-frame recording and six seconds of stereo audio. Playback is 1280 × 720 at 30 fps. The comparison uses the new audio track. Wall time includes the wait for the next process frame. Frame zero has no preceding sample and is excluded below.

| Run | Frames | Median ms | P95 ms | Maximum ms |
| --- | ---: | ---: | ---: | ---: |
| 1.4.10 | 1–179 | 3160.869 | 4339.785 | 83722.653 |
| 1.4.11 | 1–179 | 3030.862 | 4298.810 | 101176.447 |
| 1.4.10 | 34–162 | 3077.996 | 3850.707 | 5528.633 |
| 1.4.11 | 34–162 | 3010.642 | 3637.587 | 5477.553 |

The longest interval rose from 83.72 s to 101.18 s at frame 1. The walk median fell 2.19% in this pair. Total recording time changed from 13 min 17 s to 13 min 6 s. Host load and cache state can vary. This pair does not establish a performance gain.

Use Python 3, NumPy and FFmpeg from the repository root. The [measurement script](../tools/testing/mineral.py) checks the camera logs and reuses the [previous crop coordinates](../tools/testing/plaster.py). The second command requires the original private reference file.

```sh
python3 tools/testing/mineral.py --pair 1410 1411
python3 tools/testing/mineral.py --pair 1410 1411 --reference /path/to/reference.mp4 > /tmp/seepage_scales.csv
python3 tools/testing/stair_spots.py
```
