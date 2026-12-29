# Damp plaster · 1.4.10

[Before](../screenshots/Descent149.mp4) · [After](../screenshots/Descent1410.mp4) · [Compare with sound](../screenshots/MineralComparison.mp4) · [Regional data](mineral_regions.csv) · [Texture data](mineral_scales.csv) · [Old times](descent149.csv) · [New times](descent1410.csv)

![Old wall above new wall at 0.4 seconds](../screenshots/MineralDetail.png)

## The turn at the window

In the [previous run](plaster.md), the window end of the wall was bright and long water marks ran down the plaster. The green channel of the weather texture contains streaks. At full resolution its mean absolute difference between adjacent columns is 0.0455. Between adjacent rows it is 0.0026. The red channel measures 0.0185 in both directions.

The new material uses the red channel at two scales to distribute pits and mineral deposits. Dark cement shows between the pale edges. Light from the window still has a blue tint. These are local shading changes on the upper side walls. The pits do not change the geometry.

At 0.37–0.63 s the dark patches stay aligned with the paint stripe and the large area of missing plaster. No obvious flicker appeared in the five samples. The marks now cover too much of the upper wall. The reference at 12:33.83 shows more distinct clusters and more fine detail. The lower passage at 2.78 s and the hall at 5.16 s appear stable in the comparison.

## Surface measurements

The original sample is 224 × 80 pixels at (324, 159) in the game at 0.4 s. The supplied reference uses (758, 235) at 12:33.833 after scaling to 1280 × 720. The wider check adds crops at x = 548 and 772. It uses all three crops in frames 11–15. These fixed screen areas include different pieces of the wall as the camera moves.

Each pair is the mean absolute luma difference between pixels at the given spacing, first horizontally and then vertically. The last two rows average 15 measurements per build. The game and reference differ in viewpoint, scene, compression and lighting. The numbers describe the images. They do not measure realism or prove that viewers cannot distinguish the games.

| Source | Mean Y | Red minus blue | 1 px | 4 px | 16 px |
| --- | ---: | ---: | ---: | ---: | ---: |
| Reference | 69.09 | -43.23 | 7.21 / 7.91 | 13.63 / 14.10 | 18.61 / 18.30 |
| 1.4.9 | 116.64 | -33.95 | 2.36 / 1.57 | 7.30 / 3.96 | 13.69 / 6.68 |
| 1.4.10 | 63.82 | -37.58 | 2.66 / 2.95 | 7.85 / 7.99 | 14.82 / 13.74 |
| 1.4.9 average | 94.27 | -28.95 | 2.00 / 1.17 | 5.52 / 2.94 | 9.41 / 5.20 |
| 1.4.10 average | 54.99 | -30.83 | 2.52 / 2.51 | 6.84 / 6.69 | 12.20 / 11.77 |

## Controls and exposure

All 180 logged samples match for position, angles, speed, eye height and exposure gain. Gain was 1.00000 at frame 0, 1.35145 at frame 34 and 1.36112 at frame 179. The table gives averages over each frame range. Y uses 0.2126 R + 0.7152 G + 0.0722 B on decoded 8-bit RGB. Small changes can come from encoding.

| Area | Frames | Mean Y, old → new | P05–P95, old → new | Red minus blue, old → new |
| --- | ---: | ---: | ---: | ---: |
| Window end | 11–15 | 108.51 → 65.84 | 49.96–136.93 → 37.25–94.70 | -26.55 → -31.79 |
| Mid wall | 11–15 | 96.98 → 57.08 | 67.52–122.33 → 32.18–79.55 | -31.26 → -32.96 |
| Far wall | 11–15 | 61.69 → 38.68 | 47.93–75.40 → 23.33–52.61 | -15.16 → -15.50 |
| Enamel | 11–15 | 46.95 → 43.40 | 36.33–60.47 → 31.29–59.71 | -16.20 → -15.30 |
| Hall | 62–64 | 112.06 → 112.08 | 94.90–129.82 → 94.97–130.01 | 8.10 → 8.15 |
| Left wall | 70–81 | 53.42 → 53.42 | 35.12–72.08 → 35.21–72.10 | -10.66 → -10.69 |
| Exit | 145–155 | 102.79 → 102.80 | 49.54–154.60 → 49.54–154.69 | 2.83 → 2.84 |

## Offline timing

Godot 4.8 Forward+ ran on llvmpipe without a hardware GPU. The Low preset used FXAA at scale 1.0. No interaction input was used. The two videos each contain the first 180 frames of a 185-frame recording and six seconds of stereo audio. Playback is 1280 × 720 at 30 fps. The comparison uses the new audio track. Wall time includes the wait for the next process frame. Frame zero has no preceding sample and is excluded below.

| Run | Frames | Median ms | P95 ms | Maximum ms |
| --- | ---: | ---: | ---: | ---: |
| 1.4.9 | 1–179 | 3072.211 | 4276.081 | 85038.109 |
| 1.4.10 | 1–179 | 3160.869 | 4339.785 | 83722.653 |
| 1.4.9 | 34–162 | 3087.261 | 3972.990 | 5031.606 |
| 1.4.10 | 34–162 | 3077.996 | 3850.707 | 5528.633 |

The median for the walk changed by −0.30%. The full recording took 13 min 17 s, up from 13 min 7 s. The host load and cache state can change between runs. These two captures do not establish a performance improvement. True peak in the comparison was −17.7 dBTP.

Use Python 3, NumPy and FFmpeg from the repository root. The [measurement script](../tools/testing/mineral.py) checks the camera logs and reuses the [previous crop coordinates](../tools/testing/plaster.py). The second command requires the original private reference file.

```sh
python3 tools/testing/mineral.py
python3 tools/testing/mineral.py --reference /path/to/reference.mp4 > /tmp/mineral_scales.csv
```
