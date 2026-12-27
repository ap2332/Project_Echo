# Daylight at bay 02 · 1.3.8

[Side by side](https://github.com/ap2332/Project_Echo/raw/refs/tags/v1.3.8/screenshots/SillComparison.mp4) · [Before](https://github.com/ap2332/Project_Echo/raw/refs/tags/v1.3.8/screenshots/SillBefore.mp4) · [After](https://github.com/ap2332/Project_Echo/raw/refs/tags/v1.3.8/screenshots/SillAfter.mp4)

[Exposure and luma for every frame](sill_exposure.csv) · [Raw 1.3.7 times](sill_before.csv) · [Raw 1.3.8 times](sill_after.csv)

Both source files passed a full decode. Each silent clip has 600 frames at 1920 × 1080 and lasts 10 seconds. The comparison shows 1.3.7 on the left and 1.3.8 on the right at 960 × 540 per view. The new recording of 1.3.7 has the same SHA-256 as TerminalAfter.mp4. All camera positions and angles match between versions. The script holds still, turns from 1.2 to 4.6 s, moves from 1.6 to 9.3 s and stops outside. It loads only the environment and camera.

## Exposure

The columns show the exposure multiplier and the percentage of near-white pixels in each decoded frame. Frame numbers start at zero.

| Seconds | Frame | Old gain | New gain | Old % | New % |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1.00 | 60 | 1.354 | 1.354 | 0.13 | 0 |
| 3.00 | 180 | 1.380 | 1.380 | 2.07 | 0 |
| 4.00 | 240 | 1.207 | 1.175 | 8.45 | 0 |
| 5.00 | 300 | 1.122 | 1.074 | 29.62 | 0 |
| 5.55 | 333 | 1.058 | 0.999 | 39.17 | 0 |
| 6.00 | 360 | 0.992 | 0.920 | 33.02 | 0 |
| 8.00 | 480 | 0.845 | 0.746 | 23.50 | 0 |
| 9.83 | 590 | 0.840 | 0.740 | 21.92 | 0 |

The test uses 8-bit decoded RGB and Y = 0.2126 R + 0.7152 G + 0.0722 B. Near white means Y ≥ 250. White means Y ≥ 254.5. The full-clip mean near-white area fell from 15.84% to 0%. The old peak was 39.40% at 5.50 s. These thresholds describe the output after tone mapping. They cannot establish how much scene radiance the renderer retained.

| Frames 300–539, from 5 s up to 9 s | 1.3.7 | 1.3.8 |
| --- | ---: | ---: |
| Whole frame near white | 28.57% | 0% |
| Whole frame white | 12.72% | 0% |
| Sky sample near white | 100% | 0% |
| Pavement sample near white | 14.73% | 0% |
| Sky mean / mean spatial standard deviation | 254.84 / 0.29 | 219.70 / 3.21 |
| Pavement mean / mean spatial standard deviation | 215.34 / 22.97 | 148.81 / 19.05 |

The sky sample covers x 720–1199 and y 80–149. The pavement sample covers x 600–1319 and y 695–849. These fixed rectangles can include markings. Values are averages of per-frame measurements on the full-size sources. Different lighting, grain and compression affect the results.

![Matched crops at 3, 4, 5.55 and 8.83 seconds](../screenshots/SillDetails.jpg)

## Visual checks

* At 3 s, the lower wall shows broken paint and a warmer exposed layer near the posts. In the same wall patch (x 550–999, y 326–432), the 5th and 95th luma percentiles changed from 26.5–36.8 to 32.8–50.2. Camera gain was equal. Tone mapping also changed.
* The shader varies paint loss, roughness and the width of the damp trails. A local approximation adds cool sky fill and warm light from the apron. It does not calculate a new light bounce. The Low preset disables reflection probes and screen-space reflections.
* At 5.55 s the lane edges and water patches remain visible. The revised sky energy, exposure target and highlight curve reduce glare. The blur and mip settings did not change. Shaded floors are darker and the sky still has little cloud contrast. The tree crowns and perimeter panels still repeat at long range.

## Offline frame times

Godot 4.8 stable, Forward+, Vulkan llvmpipe, two CPU cores of quota, Low preset, native scale, FXAA. Playback uses 60 fixed steps per second. The host has no hardware GPU. The times include simulation, drawing and synchronous image readback. JPEG writes are separate. Five warm-up frames and MP4 encoding are excluded.

| Version | Median ms | P95 ms | P99 ms | Max ms | Total s | JPEG extra s |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1.3.7 | 1073.66 | 1597.06 | 1737.17 | 1778.82 | 698.38 | 29.03 |
| 1.3.8 | 1361.40 | 1698.51 | 2511.14 | 8128.80 | 827.36 | 31.61 |

Median time rose by 26.8%. One run per version cannot isolate the cost of the shaders or predict GPU performance. Both full captures finished normally. A preliminary nine-frame preview required termination after it wrote the images. No preview frames enter this comparison. Neither desktop package was started.

## Reproduction

Use the same [camera script](../tests/terminal_walk.gd) at each release tag. Create a separate empty folder for each capture. Omit the older test's baseline switch so that both versions load the packing material.

```sh
godot --resolution 1920x1080 --disable-vsync --fixed-fps 60 --audio-driver Dummy --script tests/terminal_walk.gd -- /absolute/output/folder
```

Encode the numbered JPEG files at 60 fps with libx264, CRF 16, veryfast, full to limited range and yuv420p. Run `python3 tools/testing/sill.py` from the 1.3.8 repository root with NumPy and FFmpeg to measure the included clips and check the paths.
