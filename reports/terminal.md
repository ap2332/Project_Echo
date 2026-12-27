# Terminal 03 · Warehouse test · 1.3.7

[Side by side](https://github.com/ap2332/Project_Echo/raw/refs/tags/v1.3.7/screenshots/TerminalComparison.mp4) · [1.3.6 at 1080p](https://github.com/ap2332/Project_Echo/raw/refs/tags/v1.3.7/screenshots/TerminalBefore.mp4) · [1.3.7 at 1080p](https://github.com/ap2332/Project_Echo/raw/refs/tags/v1.3.7/screenshots/TerminalAfter.mp4)

The camera stays at rack 02 for 1.2 s. It turns 71° by 4.6 s. It moves from 1.6 to 9.3 s, passes through bay 02 and stops outside. Each silent source clip contains 600 frames in 10 s. The comparison puts the older version on the left. Each half is 960 × 540. Use the separate clips to check fine detail.

The test loads the terminal and a camera. It does not load the player or equipment. The camera coordinates, angles and gain in the two logs match for all 600 frames. Gain falls from 1.354 at 1 s to 0.840 at the end. The clips use the same exposure controller, grain, motion blur, distortion and vignette. The lens samples a sharper image near the edges.

## Elapsed time per frame

[All 600 times for 1.3.6](terminal_before.csv) · [All 600 times for 1.3.7](terminal_after.csv)

| Version | Median ms | P95 ms | P99 ms | Maximum ms | Total s | JPEG save time, extra s |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1.3.6 | 1075.32 | 1835.93 | 1945.03 | 5114.48 | 746.95 | 27.78 |
| 1.3.7 | 1106.34 | 1656.33 | 1787.84 | 7759.31 | 739.17 | 27.32 |

Godot 4.8 stable, Forward+, Vulkan llvmpipe (LLVM 19.1.7), two CPU cores of quota. Low preset with scale 1.0 and FXAA. The clips use baked light. The Low preset disables probes, screen-space reflections, SSAO, SSIL and glow.

After five warm-up frames, the script measures elapsed time from the end of the previous save and log step through the next physics update, draw and image readback. It records JPEG time separately. MP4 encoding takes place later. The largest delays occur at frames 22 and 23 respectively. One run per version cannot establish a speed improvement. The 60 Hz fixed simulation step sets playback speed. These measurements include readback and do not predict live GPU frame rates.

## What changed

![Older version on the left, new version on the right](../screenshots/TerminalDetails.jpg)

The first row shows the top right of the recorded frame at 1 s. The other rows use fixed gain 1.0 with the lens off. The close views of the high windows and the door post use two additional camera positions. All crops use source pixels.

* Window. The mean absolute horizontal difference between adjacent luma samples rose from 1.58 to 3.25 in the window crop (x 1570–1799, y 35–237). This measures local contrast. Glass, compression and grain also affect it.
* Shelves. Some upper slots are empty. Pallets have different depths and orientations. Straps and loose labels break up the floor. Repeated label positions on individual cartons are still visible. The racks keep their collision shapes.
* Floor. The surface shader varies roughness with traffic and moisture. It darkens sheltered areas near the racks. This approximation uses the rack footprint. It cannot track the shadow of each loose scrap.
* Exit. At frame 333 (5.55 s), 39.00% and 39.17% of decoded pixels reach a luma of 250 or more. The sky and pavement still lose detail. The calculation uses 0.2126 R + 0.7152 G + 0.0722 B on 8-bit RGB.

The private reference at 12:15–12:48 shows broken plaster, different window shadows and deep recesses. The terminal retains its industrial finishes. The reference has different geometry and lighting. This test does not measure visual equivalence.

## Repeat the capture

Create an empty output folder. Use a separate checkout of tag v1.3.6 with the same capture script for the first run. Add `--baseline` after the folder for that run. It skips the new packing geometry. Use the shaders from the corresponding version.

```sh
godot --resolution 1920x1080 --disable-vsync --fixed-fps 60 --audio-driver Dummy --script tests/terminal_walk.gd -- /absolute/output/folder
```

Use `--scout --clean` for the stills. Use `--clean --reflections` for the separate probe and screen-space reflection test. Both modes disable the lens and lock gain. They do not contribute to the timing table.

## Reflections and color

![Fixed gain with reflection probes and SSR on](../screenshots/TerminalReflections.jpg)

The supplementary run uses 20 warm-up frames. Both versions use the same six views. For this check, the camera gain stays at 1.0. The comparison uses probes and screen-space reflections together. It cannot isolate the contribution of either one.

| Region in source pixels, upper bounds excluded | 1.3.6 mean RGB | 1.3.7 mean RGB |
| --- | --- | --- |
| Wall in sunlight, view 600, x 706–885, y 649–952 | 125.8, 115.8, 99.1 | 124.3, 114.2, 97.7 |
| Wall in shade, view 600, x 1080–1260, y 649–952 | 49.8, 54.0, 55.9 | 49.8, 54.0, 55.9 |
| Floor inside the door, frame 281, x 583–1316, y 897–1065 | 54.1, 51.3, 45.2 | 53.9, 51.3, 45.4 |

Sunlight is warm and shade is cool in both builds. These are displayed colors, not measured color temperatures. The change in floor reflections is subtle. The new roughness mask does not yet produce a clear difference in this view. The high windows still look similar when the lens is off. The reduction in edge blur accounts for much of the visible improvement.

The two 600-frame runs exited normally. The short still runs wrote all requested images and logs, then did not exit within 24 seconds. The capture process was stopped after each set. This affects the repeatability of the short test. Neither desktop package was started in this check.
