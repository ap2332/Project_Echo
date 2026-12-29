# North stair wall · 1.4.9

[Before](../screenshots/Descent148.mp4) · [After](../screenshots/Descent149.mp4) · [Compare with sound](../screenshots/PlasterComparison.mp4) · [Areas](plaster_regions.csv) · [Surface samples](wall_scales.csv) · [Old times](descent148.csv) · [New times](descent149.csv)

![Upper wall at 0.4 seconds. The old version is above the new one.](../screenshots/PlasterDetail.png)

## Visual check

Watch the first turn at 0.37, 0.49 and 0.61 seconds. The cool patch falls across the upper paint near the window. The top corner stays dark. Small deposits follow the plaster as the camera turns. Dark streaks still run in parallel. At 3.0 and 5.35 seconds, the passage and hall look similar to the previous version.

Only the upper side walls of the north stair use the new shading. Two local texture samples control damp patches and rough deposits. The sky return uses wall position and height. It approximates reflected light. No global blur, camera change or interaction input was used.

## Exposure and colour

Position, orientation, speed, eye height and gain match at the logged precision in all 180 samples. Gain starts at 1.00000, reaches 1.35145 at frame 34 and ends at 1.36112. The table averages measurements from fixed image rectangles over each frame range. Compression and camera motion affect the results. Y uses 0.2126 R + 0.7152 G + 0.0722 B on decoded 8-bit RGB. A negative red minus blue value indicates a blue bias.

| Area | Frames | Mean Y, old → new | P05–P95, old → new | Red minus blue, old → new |
| --- | ---: | ---: | ---: | ---: |
| Window end | 11–15 | 86.17 → 108.51 | 48.56–106.86 → 49.96–136.93 | -15.43 → -26.55 |
| Mid wall | 11–15 | 74.54 → 96.98 | 60.57–90.21 → 67.52–122.33 | -15.36 → -31.26 |
| Far wall | 11–15 | 56.55 → 61.69 | 45.72–61.17 → 47.93–75.40 | -10.00 → -15.16 |
| Enamel | 11–15 | 44.89 → 46.95 | 36.30–59.56 → 36.33–60.47 | -13.61 → -16.20 |
| Hall | 62–64 | 112.09 → 112.06 | 95.00–129.84 → 94.90–129.82 | 8.19 → 8.10 |
| Left wall | 70–81 | 53.41 → 53.42 | 35.03–72.14 → 35.12–72.08 | -10.63 → -10.66 |
| Exit | 145–155 | 102.79 → 102.79 | 49.57–154.62 → 49.54–154.60 | 2.86 → 2.83 |

## Reference check

The review used the supplied video at 12:31–12:35. The opening in the reference has broken plaster, irregular dark cavities and strong blue reflections. Its upper wall has variation in both directions. The new wall still has long vertical marks and looks too bright in the sample. The next adjustment should break up those marks and reduce the return on intact plaster.

The [surface check](../tools/testing/wall_scales.py) decodes the original reference at 753.833333 s and the two game clips at 0.4 s. Each crop is 224 × 80 pixels after scaling to 1280 × 720. The CSV gives the upper left corner. The columns below show mean absolute Y differences between pixels four or sixteen pixels apart. The horizontal difference comes first. The camera angles, materials, scale and encoding differ. These figures cannot establish visual equivalence.

| Sample | Mean Y | Red minus blue | 4 px, X / Y | 16 px, X / Y |
| --- | ---: | ---: | ---: | ---: |
| Supplied reference | 69.09 | −43.23 | 13.63 / 14.10 | 18.61 / 18.31 |
| 1.4.8 | 87.25 | −17.77 | 5.03 / 2.40 | 9.69 / 3.88 |
| 1.4.9 | 116.64 | −33.95 | 7.30 / 3.96 | 13.69 / 6.68 |

Use `python3 tools/testing/plaster.py` for the [regional measurements](../tools/testing/plaster.py). Use `python3 tools/testing/wall_scales.py path/to/reference.mp4` for the surface check. Both commands require FFmpeg and NumPy. The reference file is private.

## Offline timing

| Run and frames | Median ms | P95 ms | Maximum ms |
| --- | ---: | ---: | ---: |
| 1.4.8, 1–179 | 3214.344 | 4128.690 | 82133.246 |
| 1.4.9, 1–179 | 3072.211 | 4276.081 | 85038.109 |
| 1.4.8, walk 34–162 | 3149.496 | 4083.660 | 18838.842 |
| 1.4.9, walk 34–162 | 3087.261 | 3972.990 | 5031.606 |

Godot 4.8 Forward+ ran on llvmpipe without a hardware GPU. The Low preset used scale 1.0 and FXAA. The raw CSV includes the initial sample. Each subsequent interval includes the wait for the next process frame. The median during movement fell 1.98% in this pair. Total Movie Maker time for 185 frames rose from 12:32 to 13:07. Separate sessions can differ in cache state and load. This test does not establish a speed gain. Each clip uses 180 frames for six seconds of playback at 1280 × 720 and 30 fps. The comparison uses the new stereo track. True peak was −17.7 dBTP.
