# Wall paint and tree crowns · 1.3.10

[Before](../screenshots/CloudAfter.mp4) · [After](../screenshots/AlderAfter.mp4) · [Side by side](../screenshots/AlderComparison.mp4) · [Regional data](alder_regions.csv)

![Matched crops from the two source videos](../screenshots/AlderDetails.jpg)

## What changed

The lower wall shows patches of older paint. The shader changes the roughness and the surface normals at worn edges. It adds cool light near the opening and warm light near the floor. This is a local approximation of reflected light. The trees use smaller groups of leaves and tapered branches. The sky, water, exposure controller and lens settings remain as in [1.3.9](cloud.md).

At 3 s the paint has a wider range of tones. At 6.88 s smaller gaps break up the outline of the trees. The reference footage at 12:15–12:48 shows larger sheets of peeling paint and stronger window shadows. The line of trees in the yard still has a regular lower edge. These scenes have different geometry and lighting. No blind observer test has established visual equivalence.

## Exposure and color

All 600 camera poses and gain values match. Gain at 0, 3, 4, 5.55, 6.88 and 9.83 s was 1.083, 1.380, 1.175, 0.999, 0.868 and 0.740. From 5 to 9 s, mean full-frame luma changed from 114.52 to 115.38. The area at or above 250 changed from 0.174% to 0.178%. In the cloud opening it changed from 9.85% to 10.13%. The pavement sample stayed below 250. These counts measure near-white pixels in the video. They cannot establish sensor clipping.

| Area | Y P05–P95 before | Y P05–P95 after | Mean R−B before → after |
| --- | ---: | ---: | ---: |
| Bay wall at 3 s | 37–52 | 41–86 | −14.4 → −18.4 |
| Cloud opening | 172–251 | 172–251 | +11.6 → +11.6 |
| Sky on right | 165–186 | 165–186 | −5.7 → −5.7 |
| Tree crowns | 55–83 | 58–93 | −1.9 → +0.3 |
| Perimeter wall | 52–68 | 52–68 | −12.1 → −12.1 |
| Pavement | 96–172 | 96–172 | +9.0 → +9.0 |
| Water at 5.55 s | 134–215 | 134–216 | +16.9 → +16.8 |

Values are means of frame statistics for frames 300–539 unless a time is shown. Y uses Rec. 709 weights on decoded 8-bit RGB. R−B indicates color bias. The standard deviation of R−B rose from 2.52 to 6.17 on the bay wall and fell from 6.29 to 5.71 in the crowns. The new branches show more fine detail but less local color variation in this sample.

In a [separate wall test](alder_wall.csv), the median Y at 3 s was 47.0 for the original, 46.1 for paint alone, 71.2 for reflected light alone and 69.7 for both. The extra light accounts for most of the increase. The test used 192 × 96 crops at (180,412), (580,328) and (1250,432) for frames 101, 180 and 240. These stills use smaller areas than the table.

In a 340 × 90 crop at (1216,346), the mean absolute difference between adjacent horizontal pixels rose from 3.00 to 3.78 during 6–10 s. With the camera still at 9.4–10 s, the mean absolute change between frames fell from 0.55 to 0.52. P99 stayed at 3. Wind and compression affect this test. It cannot rule out flicker during the turn.

## Elapsed time per frame

| Offline capture | Median ms | P95 ms | P99 ms | Maximum ms |
| --- | ---: | ---: | ---: | ---: |
| [1.3.9](cloud_after.csv) | 2378.14 | 4067.13 | 7207.23 | 19395.70 |
| [1.3.10](alder_after.csv) | 2498.09 | 3261.56 | 3685.11 | 18464.43 |

The median rose 5.0%. P95 fell 19.8%. At 8–9 s the median rose from 1962 to 2277 ms. The two recordings ran at different times on a shared CPU. This comparison cannot isolate the cost of the trees. The [earlier controlled shader test](cloud.md) found changes of −1.7%, +5.6% and +4.9% at three poses. It did not reproduce the original 26.8% increase. Host load and changes to lighting remain possible factors.

Godot 4.8 used llvmpipe on two CPU cores with the Low preset and FXAA. No hardware GPU was available. The timer includes synchronous image readback. The log gives JPEG save time separately. Five warm-up frames are excluded. Both source videos contain 600 frames at 1920 × 1080. The 10-second duration at 60 fps is for playback only. The comparison has two 960 × 540 views.

Follow the [capture procedure](sill.md#reproduction) at each tag. Run `python3 tools/testing/alder.py` from the project root with NumPy and FFmpeg to check the poses and calculate the video statistics. Only the environment and camera ran. A still preview required termination after saving its images. The full recording exited normally. Both desktop packages passed byte comparison of their data files. Neither package was launched.
