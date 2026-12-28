# Cloud cover and wet pavement · 1.3.9

[Side by side](https://github.com/ap2332/Project_Echo/raw/refs/tags/v1.3.9/screenshots/CloudComparison.mp4) · [Original 1.3.8](https://github.com/ap2332/Project_Echo/raw/refs/tags/v1.3.8/screenshots/SillAfter.mp4) · [New 1.3.9](https://github.com/ap2332/Project_Echo/raw/refs/tags/v1.3.9/screenshots/CloudAfter.mp4) · [Regional data](cloud_regions.csv)

![Source crops with the older version on the left](../screenshots/CloudDetails.jpg)

## Regional light and color

The sky and its reflection use one HDR panorama and a fixed cloud mask. Warm light passes through a small gap. The lens gives the highest values more headroom. The blur, camera exposure controller and scene lights are unchanged. The simulated cloud break does not move the baked shadows. The foliage and fence use local shading to approximate light from the sky and yard.

From 5 to 9 s, mean full-frame luma fell from 138.1 to 114.5. The area at or above 250 rose from 0% to 0.174%. In the cloud opening alone, that area rose from 0% to 9.85%. The pavement sample stayed below 250. At 5.55 s the bright reflection and the blue-grey water are visible together. The darker pavement and subdued distant foliage remain trade-offs.

| Sample | 1.3.8 Y P05–P95 | 1.3.9 Y P05–P95 | Mean R−B, old → new | R−B standard deviation, old → new |
| --- | ---: | ---: | ---: | ---: |
| Cloud opening | 220–227 | 172–251 | +16.9 → +11.6 | 0.4 → 9.0 |
| Sky on right | 201–218 | 165–186 | +12.9 → −5.7 | 1.9 → 3.5 |
| Pavement | 122–182 | 96–172 | +16.0 → +9.0 | 7.8 → 12.3 |
| Water at 5.55 s | 179–197 | 134–215 | +20.4 → +16.9 | 14.1 → 19.0 |
| Tree crowns | 59–88 | 55–83 | +5.0 → −1.9 | 5.9 → 6.3 |
| Perimeter panels | 52–63 | 52–68 | −9.8 → −12.1 | 2.1 → 4.0 |
| Lower wall at 3 s | 33–50 | 37–52 | −14.1 → −14.4 | 2.8 → 2.5 |

The test averages the per-frame statistics for frames 300–539 except for the two single-frame samples. Fixed rectangles can include other objects as the camera moves. The [analysis script](../tools/testing/cloud.py) lists all pixel coordinates. Y is 0.2126 R + 0.7152 G + 0.0722 B on decoded 8-bit RGB. Positive R−B indicates a red bias. The standard deviation measures local variation. These values do not measure physical color temperature. The canopy shows only a small change in color variation. The lower wall has slightly less contrast.

## Exposure and elapsed time

The gain was 1.354 at 1 s, 1.380 at 3 s, 1.175 at 4 s, 0.999 at 5.55 s, 0.868 at 6.88 s and 0.740 at 9.83 s in both versions.

| Raw times | Median ms | P95 ms | P99 ms | Max ms | Total s | Extra JPEG s |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [1.3.8](sill_after.csv) | 1361.40 | 1698.51 | 2511.14 | 8128.80 | 827.36 | 31.61 |
| [1.3.9](cloud_after.csv) | 2378.14 | 4067.13 | 7207.23 | 19395.70 | 1627.76 | 71.29 |

Godot 4.8 Forward+, Low preset at native scale, FXAA. Vulkan llvmpipe rendered the frames offline with two CPU cores of quota. No hardware GPU was available. The 60 Hz simulation determines playback. Frame times include simulation, rendering and synchronous readback. JPEG writes, initial warm-up and final encoding are separate. The new capture was 74.7% slower by median. Even the older shader sets ran slowly in the current session. These different runs do not isolate the effect of 1.3.9 or predict playable frame rates.

## Why did the 1.3.8 median rise?

The [1.3.7 log](sill_before.csv) and [1.3.8 log](sill_after.csv) show that the change was not uniform. During the first 480 frames the median went from 1188.0 to 1318.8 ms (+11.0%). During the last 120 frames it went from 932.9 to 1382.1 ms (+48.1%). In those last two seconds JPEG time also rose from 39.1 to 65.0 ms (+66.1%). JPEG time is outside the frame timer. Both operations use CPU time on this host. The rise in JPEG time is a clue about the recording conditions, not a direct contribution to the frame time.

### Controlled shader test

[120 timed readbacks](cloud_profile.csv) · All numbers below are medians in ms.

In one Godot process, the test kept the 1.3.8 scene, lighting, exposure values and camera poses. It exchanged shader resources between 1.3.7 and 1.3.8. The baseline used all three older shaders. Each bit in the mask selects one newer shader group. The test first rendered both complete sets. It then ran in order 0, 1, 2, 4, 7 and in reverse. It discarded two frames after each change of pose and measured four more in each round. Each cell has eight samples. The timer includes readback and excludes JPEG encoding.

| Mask | New shader groups | Wall at 3 s | Door at 5.55 s | Yard at 9.83 s |
| ---: | --- | ---: | ---: | ---: |
| 0 | None | 2684.8 | 1856.1 | 1703.5 |
| 1 | Surfaces | 2357.5 | 1602.1 | 1612.1 |
| 2 | Foliage | 2384.4 | 1592.8 | 1591.1 |
| 4 | Lens | 2412.7 | 1729.4 | 1704.3 |
| 7 | All three | 2640.0 | 1960.2 | 1786.3 |

The complete shader change shifted these medians by −1.7%, +5.6% and +4.9%. The first and last masks also ran at different points in the sequence from the individual masks. Run-to-run variation limits attribution. No individual group consistently explains a 26.8% increase. These results are compatible with a small outdoor shader cost and slower host processing during the original run. They do not prove a specific cause. They do not test the exposure controller, the old lighting configuration or desktop GPU performance.

## Capture details

The original 1.3.8 recording is the baseline. Both files contain 600 native 1920 × 1080 frames, 10 seconds, no audio. The camera holds by rack 02, turns through 71 degrees and passes through the door. All 600 poses and gain values match. The comparison has two 960 × 540 views. The script loads the environment and camera only.

Use [the original capture procedure](sill.md#reproduction) at each tag. Run `python3 tools/testing/cloud.py` in the project root to check both logs and calculate the regional metrics from the two source videos. The test uses FFmpeg and NumPy. One preliminary still preview needed process termination after all images were saved. They are excluded from the video and measurements. The package data files were compared byte for byte. Neither desktop build was launched.
