# Window exposure test · 1.3.1

[Watch the turn](../screenshots/Meter.mp4) · [Frame data](meter_frames.csv) · [Camera data](meter_gain.csv)

The player stands at the foot of the stairs. The camera turns 89 degrees to the right, stops and returns. Both recordings use Godot 4.8, Forward+, High, 1280 × 720 and a fixed rate of 24 frames per second. The software renderer does not measure real-time performance.

| Camera view | Time (s) | Median, 1.3.0 → 1.3.1 | P95, 1.3.0 → 1.3.1 | Pixels at or above 250, 1.3.0 → 1.3.1 |
| --- | ---: | ---: | ---: | ---: |
| Window | 0.67 | 50 → 47 | 202 → 186 | 3.203% → 2.829% |
| Side wall | 2.00 | 52 → 51 | 118 → 114 | 0.468% → 0.463% |
| Window again | 4.00 | 51 → 47 | 208 → 189 | 3.271% → 2.858% |

The window frame, rails and steps remain visible. The exterior is still very bright. At 4 seconds, the fraction of pixels at or below 5 increased from 0.223% to 0.292%. Check shadow detail before you increase the correction.

The camera checks nine directions near the center of the view. Only the first surface on each ray can contribute to the window correction. The scene marks 56 exterior panes. The maximum correction is 0.4 EV. This method estimates window coverage. It cannot measure the light outside the glass. The correction does not affect collision response. Switch off Auto exposure to reset the multiplier to 1.

## Repeat the test

Run these commands from the project folder. Use a different output name to keep earlier captures.

```sh
godot --resolution 1280x720 --audio-driver Dummy --disable-vsync --fixed-fps 24 --write-movie /tmp/echo-window.avi --script tests/window_meter.gd
ffmpeg -i /tmp/echo-window.avi -ss 0.333333 -t 4.333333 -c:v libx264 -crf 16 -pix_fmt yuv420p -an -movflags +faststart /tmp/echo-window.mp4
```

The CSV patch column is 0 for 1.3.0 and 1 for 1.3.1. Frame values use full-range decoded luma from 0 to 255. The video excludes the first eight frames. The 112 camera samples use the script clock. Do not match rows by index.

The headless test suite passed twice. Jolt reported two job capacity warnings in each run during the player checks and route tests. The tests continued and passed. The Linux build started in headless mode. Windows was not tested on a Windows host.
