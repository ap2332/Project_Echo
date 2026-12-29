# North stair walk · 1.4.6

[Play with sound](../screenshots/Landing146.mp4) · [Frame log](landing146.csv) · [Input script](../tests/landing146.gd)

This additional recording uses the published 1.4.6 game code at fa513dc. The player walks up the north stairs and turns toward the wall. The camera follows the player through the full six seconds. There are no cuts. The script hides the interface and disables the optional rings. It only sends look and movement input. The recording includes the game mix.

The player stops on the landing at a height of 3.401 m. The view turns toward the broken paint at about 4.9 seconds. The large window occupies much of the center of the image. Straight railings, uniform steps and a clear view of the yard help identify the location.

## Capture

Godot 4.8 used Forward+, Low, FXAA, full scale and a clean settings profile. The host had two virtual CPUs and llvmpipe without a hardware GPU. Godot recorded 185 frames in 9 minutes and 59 seconds. The MP4 uses the first 180 frames at 1280 × 720 with stereo AAC. Playback at 30 fps gives no measure of live performance.

| Measurement | Value |
|---|---:|
| Median callback interval | 2303.89 ms |
| P95 callback interval | 3648.59 ms |
| Longest interval, frame 1 | 59251.93 ms |
| Exposure gain range | 1.000 to 1.338 |
| Roll range, peak to peak | 5.52° |
| Integrated loudness | −34.4 LUFS |

The log gives wall time between process callbacks. The interval summary excludes frame zero. The script uses the input path from the running game. The camera position is not an independent animation.

## Repeat

Run this command from the project root with the capture script present. To repeat it on the release tag, copy the input script into the tests folder first.

```sh
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/landing.avi --script tests/landing146.gd -- /tmp/landing.csv
```
