# Exposed mortar · 1.4.13

[Before](../screenshots/Descent1412.mp4) · [After](../screenshots/Descent1413.mp4) · [Compare with sound](../screenshots/MortarComparison.mp4) · [Regional data](mortar_regions.csv) · [Texture data](mortar_scales.csv) · [Old times](descent1412.csv) · [New times](descent1413.csv)

![Old wall above new wall at 0.4 seconds](../screenshots/MortarDetail.png)

## Broken finish

The [last pass](aggregate.md) added fine detail across the wall. This version keeps the grain stronger near moisture and reduces it in sheltered areas. A broken edge follows the joint. A narrow rim and recessed pockets change the surface normal and occlusion. The exposed mortar changes local colour and roughness. The surface shader reuses existing texture samples. The wall geometry, lens and lights are unchanged.

At 0.40–0.70 s the damaged strip stays above the rail as the camera turns. The centre reads as a dark stain in places. The reference at 12:33.83 has much stronger relief along an opening and a clearer separation between exposed material and intact finish. The lower stairs and exit look similar in the two game clips at 2.78 and 5.16 s.

At 0.4 s the 160 × 80 crop at (540, 132) has mean RGB (43.27, 59.96, 78.14) before and (23.91, 31.93, 42.23) after. The ratio of mean red to blue only rose from 0.554 to 0.566. The patch mainly got darker. It still lacks a strong warm reflection.

## Surface measurements

The original sample is 224 × 80 pixels at (324, 159) in the game at 0.4 s. The supplied reference uses (758, 235) at 12:33.833 after scaling to 1280 × 720. The wider check adds crops at x = 548 and 772. It uses all three crops in frames 11–15. These fixed screen areas include different pieces of the wall as the camera moves.

Each pair is the mean absolute luma difference between pixels at the given spacing, first horizontally and then vertically. The last two rows average 15 measurements per build. The game and reference differ in viewpoint, scene, compression and lighting. The numbers describe the images. They do not measure realism or prove that viewers cannot distinguish the games.

| Source | Mean Y | Red minus blue | 1 px | 4 px | 16 px |
| --- | ---: | ---: | ---: | ---: | ---: |
| Reference | 69.09 | -43.23 | 7.21 / 7.91 | 13.63 / 14.10 | 18.61 / 18.30 |
| 1.4.12 | 73.27 | -40.38 | 4.19 / 4.73 | 12.39 / 12.65 | 17.71 / 15.23 |
| 1.4.13 | 68.42 | -36.38 | 4.10 / 4.60 | 11.99 / 11.78 | 19.11 / 16.83 |
| 1.4.12 average | 59.08 | -32.49 | 3.43 / 3.51 | 9.20 / 9.28 | 12.77 / 11.49 |
| 1.4.13 average | 49.18 | -25.69 | 2.93 / 3.01 | 7.78 / 7.64 | 12.52 / 11.65 |

## Controls and exposure

All 180 logged samples match for position, angles, speed, eye height and exposure gain. Gain was 1.00000 at frame 0, 1.35145 at frame 34 and 1.36112 at frame 179. The table gives averages over each frame range. Y uses 0.2126 R + 0.7152 G + 0.0722 B on decoded 8-bit RGB. Small changes can come from encoding.

| Area | Frames | Mean Y, old → new | P05–P95, old → new | Red minus blue, old → new |
| --- | ---: | ---: | ---: | ---: |
| Window end | 11–15 | 65.50 → 66.25 | 37.05–95.34 → 37.15–96.86 | -31.75 → -31.94 |
| Mid wall | 11–15 | 60.34 → 50.03 | 38.44–86.27 → 22.12–82.95 | -34.51 → -27.20 |
| Far wall | 11–15 | 42.99 → 43.07 | 32.20–54.11 → 32.24–53.49 | -17.41 → -17.45 |
| Enamel | 11–15 | 45.06 → 45.07 | 33.20–59.83 → 33.27–59.81 | -15.83 → -15.88 |
| Hall | 62–64 | 112.07 → 112.04 | 94.97–129.84 → 94.76–129.89 | 8.19 → 8.17 |
| Left wall | 70–81 | 53.41 → 53.41 | 35.05–72.08 → 35.13–72.08 | -10.67 → -10.67 |
| Exit | 145–155 | 102.79 → 102.79 | 49.52–154.63 → 49.52–154.63 | 2.82 → 2.84 |

## Local variation and motion

The [tile analysis](../tools/testing/mortar.py) uses 48 nonoverlapping 40 × 40 tiles per frame in a 640 × 120 band at (320, 130). For each frame from 11 through 15 it computes the standard deviation across tiles, then averages the five values. The [tile log](mortar_tiles.csv) shows more variation in mean brightness (11.48 → 15.96), local contrast (3.54 → 4.64) and red minus blue (8.40 → 9.07). Bright and dark regions are more distinct. The average fine texture contrast in the wider crop test fell.

The [same motion test](aggregate.md#detail-in-motion) found median local contrast of 6.64 → 4.75 and median correlation of 0.859 → 0.770 across [64 patch pairs](mortar_motion.csv). No match hit the search boundary. The weaker match deserves attention. Lower texture contrast and compression can affect the score, so it cannot establish that the patch flickers.

## Offline timing

Godot 4.8 Forward+ ran on llvmpipe without a hardware GPU. The Low preset used FXAA at scale 1.0. No interaction input was used. The two videos each contain the first 180 frames of a 185-frame recording and six seconds of stereo audio. Playback is 1280 × 720 at 30 fps. The comparison uses the new audio track. Wall time includes the wait for the next process frame. Frame zero has no preceding sample and is excluded below.

| Run | Frames | Median ms | P95 ms | Maximum ms |
| --- | ---: | ---: | ---: | ---: |
| 1.4.12 | 1–179 | 3345.310 | 5042.559 | 94887.019 |
| 1.4.13 | 1–179 | 2998.770 | 4062.530 | 97032.719 |
| 1.4.12 | 34–162 | 3218.971 | 4121.783 | 4952.724 |
| 1.4.13 | 34–162 | 2884.398 | 3744.974 | 4062.203 |

The walking median fell 10.39%. In the wall view (11–15) the median fell from 4031.171 to 3167.798 ms. The entire captures took 14 min 02 s and 13 min 00 s respectively. The baseline is the original 1.4.12 clip. These separate runs cannot isolate shader cost or predict interactive GPU performance.

Use Python 3, NumPy and FFmpeg from the repository root. The [measurement script](../tools/testing/mineral.py) checks the camera logs and reuses the [previous crop coordinates](../tools/testing/plaster.py). The second command requires the original private reference file.

```sh
python3 tools/testing/mineral.py --pair 1412 1413
python3 tools/testing/mineral.py --pair 1412 1413 --reference /path/to/reference.mp4 > /tmp/mortar_scales.csv
python3 tools/testing/mortar.py
```
