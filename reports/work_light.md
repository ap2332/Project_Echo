# Stair work light · 1.4.22

[Before](../screenshots/Descent1421.mp4) · [After](../screenshots/Descent1422.mp4) · [Side by side with sound](../screenshots/WorkLightComparison.mp4) · [Frame 72](../screenshots/WorkLightDetail.png)

At 2.2 seconds, the edge of the landing hides the lamp. Its light falls across the wall behind the rail. At 2.4 seconds the guard comes into view on the left. A short, warm spot lights the paint. The light on the opposite wall stays cool. The fixture shares the mesh and material of the electrical fittings. The diffuser emits light in the image. A separate spot below the guard illuminates the wall. The lens and exposure controls did not change.

## Region measurements

[Raw values](work_light_regions.csv) · [Measurement code](../tools/testing/work_light.py) · [Control regions](../tools/testing/enamel.py)

All 180 camera and gain samples match. Exposure gain is 1.37872 at frame 72. The measurements use decoded 720p frames. Luma uses RGB weights of 0.2126, 0.7152 and 0.0722 on a scale of 0–255. Red minus blue is a color difference in the video, not a color temperature. The regions include some background.

| Region and frame | Mean luma | P95 luma | Mean red minus blue |
|---|---:|---:|---:|
| Lit paint, 66 | 68.21 → 202.29 | 73.81 → 221.43 | −15.11 → 61.44 |
| Guard and diffuser, 72 | 51.40 → 83.90 | 70.52 → 223.04 | −8.88 → 10.30 |
| Paint below lamp, 72 | 60.99 → 192.58 | 68.81 → 207.29 | −14.20 → 57.82 |
| Paint below rail, 72 | 51.16 → 127.15 | 61.81 → 155.00 | −12.65 → 50.63 |
| Opposite wall, 70–74 | 90.19 → 90.17 | 116.94 → 116.98 | −16.49 → −16.55 |
| Lobby floor, 70–74 | 108.72 → 108.77 | 125.58 → 125.58 | 7.02 → 7.00 |

At frame 72, neither version has any pixels at or above 250 luma out of 921,600. This threshold does not detect clipping in a single color channel. The increase in P95 near the lamp and the falloff below the rail show where the highlight occurs. The two control regions changed by less than 0.1 in mean luma.

In the paired video the warm patch moves out of view as the camera descends. The opening and the clear floor remain regular compared with the broken edges, loose debris and deep shade in the private reference at 12:30–12:38. This change addresses the light distribution only.

## Fixed view

![Spot off, spot on and local shadows on](../screenshots/WorkLightShadow.png)

The [inspection script](../tests/work_light.gd) uses a separate camera and holds exposure at 1.37872. From left to right, the views show the emissive diffuser alone, the added spot and the spot with local shadows enabled. All other settings use the Low preset at full resolution. Mean luma in the original PNGs was 75.26, 79.19 and 79.19. The mean absolute difference between the last two was below 0.001. This angle has no clear obstruction between the spot and the wall. These images do not verify shadow quality.

The first attempt to switch all shadow presets exhausted memory. The second run saved three complete, decodable images before the system killed the process for memory use. The walk and the geometry test completed separately.

## Elapsed time per frame

[Old times](descent1421.csv) · [New times](descent1422.csv) · [Old rendering counters](descent1421.trace.csv) · [New rendering counters](descent1422.trace.csv)

Godot 4.8 used Forward+ with llvmpipe on the CPU. No hardware GPU was available. The same six-second stair route runs at a fixed simulation step of 1/30 second. Both recordings use the Low preset at full 1280 × 720 resolution with local shadows off. The recorder adds overhead. Playback rate does not measure interactive performance. Frame 0 has no preceding interval.

| Frames | Median in ms | P95 in ms | Maximum in ms |
|---|---:|---:|---:|
| 1–179 | 2631 → 2867 | 3420 → 3580 | 74793 → 78247 |
| 34–162, movement | 2605 → 2828 | 3048 → 3331 | 3726 → 11279 |
| 56–80, lit wall | 2574 → 2842 | 2772 → 3168 | 3015 → 3312 |

The median during movement rose by 8.6%. In frames 56–80, the median draw count rose from 1,523 to 1,524. The median primitive count rose from 587,384 to 591,273. The fixture and the local light can both add work. Separate recording sessions cannot isolate their costs.

The new run exceeded ten seconds at frames 1 and 45. The old run exceeded ten seconds at frames 1, 2, 3, 5 and 9. At frames 43–48, the four Godot pipeline counters stayed at 54, 88, 0 and 91. The counters do not explain the stall at frame 45. They do not measure all driver activity.

## Reproduce

Run from the project root with Godot 4.8, a graphics display, FFmpeg and NumPy. Keep the first 180 frames of the movie. The Python command checks the published recordings and logs.

```sh
godot --headless --script tests/conduit.gd
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/stairs.avi --script tests/descent.gd -- /tmp/stairs.csv --trace
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --audio-driver Dummy --script tests/work_light.gd -- /tmp/lamp
python3 tools/testing/work_light.py
```
