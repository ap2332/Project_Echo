# Exposed primer and low branches · 1.3.11

[Before](../screenshots/AlderAfter.mp4) · [After](../screenshots/ReliefAfter.mp4) · [Side by side](../screenshots/ReliefComparison.mp4) · [Regional data](relief_regions.csv)

## Selection test

![Original on the left, low branches in the center and the selected shape on the right](../screenshots/ReliefTrial.jpg)

The [five-pose test](relief_trial.csv) compares original JPEG frames with two still previews. Each preview uses the recorded position, view angles and gain. Wind and the time sequence can differ. The image shows four poses. The CSV includes the fifth pose at 5.55 seconds.

Both trials expose patches of ochre primer near the loading doors. The material uses separate masks for primer, bare concrete and the edges of the remaining paint. At 3 s the median luma in the small wall sample changed from 56.44 to 56.24. The standard deviation of red minus blue rose from 7.22 to 10.24. The effect is local. The shader does not lift the entire image.

In A, the lower branches hide much of the space between trunks. In B, some branches rise and others bend down. Their color also varies with the estimated light from the sky. At 8.83 s the standard deviation of red minus blue in the crown sample was 5.31 in the original, 4.45 in A and 6.31 in B. We used B for the full recording. These tests compare combinations of changes. They cannot isolate the effect of branch shape on color.

## Matched video measurements

All 600 poses and gain values match. At 0, 3, 4, 5.55, 6.88 and 9.83 s the gain was 1.083, 1.380, 1.175, 0.999, 0.868 and 0.740. No global brightness or blur setting changed. From 5 to 9 s mean luma fell from 115.38 to 115.24. The fraction of the frame at or above 250 fell from 0.178% to 0.176%. The same fraction in the cloud opening went from 10.13% to 9.86%. These values measure near-white output pixels. They do not identify clipping in the scene.

| Area | Mean Y before → after | Mean R−B before → after | R−B standard deviation before → after |
| --- | ---: | ---: | ---: |
| Wall at 3 s | 59.09 → 58.82 | −18.36 → −15.25 | 6.17 → 9.34 |
| Cloud opening | 219.28 → 219.28 | +11.60 → +11.57 | 8.99 → 8.96 |
| Sky on right | 176.25 → 176.26 | −5.73 → −5.70 | 3.43 → 3.45 |
| Crowns | 73.80 → 73.10 | +0.32 → +0.70 | 5.71 → 7.13 |
| Perimeter wall | 59.50 → 59.51 | −12.09 → −12.14 | 3.92 → 4.03 |
| Pavement | 119.35 → 119.35 | +8.99 → +9.00 | 12.29 → 12.30 |
| Water at 5.55 s | 166.26 → 166.32 | +16.80 → +16.92 | 18.75 → 18.84 |

Values are means of frame statistics over frames 300–539 unless a time is shown. Y uses Rec. 709 weights on decoded 8-bit RGB. The [video crops](../tools/testing/cloud.py) use a wider wall area than the selection test. R−B measures color bias. Its spread cannot establish realism.

In the 340 × 90 crown crop at (1216,346), mean absolute horizontal pixel contrast went from 3.78 to 3.79 for 6–10 s. From 9.4 s to the end the mean absolute change between successive grayscale frames went from 0.518 to 0.521. P99 stayed at 3. This short stationary test includes wind and compression. It cannot exclude shimmer in motion.

## Elapsed time

| Offline capture | Median ms | P95 ms | P99 ms | Maximum ms |
| --- | ---: | ---: | ---: | ---: |
| [1.3.10](alder_after.csv) | 2498.09 | 3261.56 | 3685.11 | 18464.43 |
| [1.3.11](relief_after.csv) | 2445.09 | 3496.96 | 3993.49 | 18959.45 |

The median fell 2.1%. P95 rose 7.2%. The host has two CPU cores and uses llvmpipe without a hardware GPU. These runs took place at different times. They cannot establish a speed improvement on a desktop GPU. The [earlier shader controls](cloud.md) did not explain the previous 26.8% increase.

Each source has 600 frames at 1920 × 1080. Both play for 10 seconds at 60 fps. The comparison uses two 960 × 540 views. Godot 4.8 used the Low preset, native resolution and FXAA. The timer includes synchronous image readback. JPEG save times are separate. The logs exclude five warm-up frames. Preliminary previews timed out, and an initial recording stopped before the first saved frame. The new recording completed in one uninterrupted run. The test loaded only the environment and camera. Both platform packages passed a byte comparison of the game data. Neither build was launched.

Follow the [capture procedure](sill.md#reproduction) at each tag. Run `python3 tools/testing/relief.py` with NumPy and FFmpeg from the project root to check all poses and calculate the video measurements.

## Reference review

The supplied reference at 12:15–12:48 has large cracks and pieces of paint that appear to curl away from the wall. Light through the window frames casts strong bands across the floor. The depot still has a flatter paint surface and a more regular pattern of shadows. Scene geometry differs. No blind viewer test has established visual equivalence.
