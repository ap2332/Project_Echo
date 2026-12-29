# Loading bay · 1.4.2

[Before](../screenshots/MillAfter.mp4) · [After](../screenshots/SpallAfter.mp4) · [Comparison](../screenshots/SpallComparison.mp4) · [Baseline timing](mill_after.csv) · [New timing](spall_after.csv) · [Regional data](spall_regions.csv)

![Wall and floor at 4.25 seconds, before above and after below](../screenshots/SpallDetail.png)

The camera turns from the rack toward bay 02. At 4.25 seconds, look below the damaged blue paint on the right. Small pieces of render have different sizes, slopes and colors. The geometry shares the packing material mesh. Wet tracks receive a cool reflection from the opening. Roughness controls the width of its edge. A separate warm patch follows the projected doorway. This approximation does not trace moving objects. No change was made to the global lens or exposure settings.

## Capture

The baseline is the archived 1.3.22 environment recording. The environment route and its surfaces stayed unchanged through 1.4.1. The test loads only the site, camera and lens. Each silent source has 600 frames at 1920 × 1080. The comparison uses two 960 × 540 views. Godot 4.8 used Forward+, Low, FXAA and scale 1 with llvmpipe on two virtual CPUs. Playback at 60 fps is independent of render speed.

All 600 camera positions, angles and exposure multipliers match at the precision of the CSV files. The first sample past the shutter plane at z = 11 m is frame 354. There is no cut.

| Time in seconds | 0 | 3 | 4 | 5.55 | 5.90 | 6.88 | 8 | 9.83 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Gain | 1.083 | 1.380 | 1.175 | 0.999 | 0.963 | 0.868 | 0.746 | 0.740 |

## Elapsed time

| Offline ms per frame | Median | P95 | Maximum |
|---|---:|---:|---:|
| 1.3.22 | 3849.07 | 5740.45 | 10196.23 |
| 1.4.2 | 3100.08 | 4260.10 | 18851.18 |

The timer includes frame scheduling, rendering and image readback. JPEG save time is separate. The older capture encoded video while rendering. The new one encoded after rendering. The two runs used different host sessions. The lower median cannot establish a performance gain. The new maximum occurred at frame 14.

## Regional measurements

The script uses decoded 8-bit RGB. Y equals 0.2126 R + 0.7152 G + 0.0722 B. The near-white fraction counts Y ≥ 250. It cannot show whether HDR data clipped. R minus B indicates a color shift in the image. It does not measure the color temperature of a lamp. Fixed rectangles include some background as the camera moves.

| Region | Mean Y before → after | Mean R−B before → after | Near-white % before → after |
|---|---:|---:|---:|
| Wall base, frames 253–257 | 45.61 → 46.37 | −11.80 → −11.57 | 0 → 0 |
| Wet lane, frames 246–268 | 57.89 → 91.72 | 0.10 → 11.10 | 0 → 0 |
| Track within lane | 57.22 → 106.22 | −1.29 → 10.83 | 0 → 0 |
| Adjacent patch | 61.45 → 91.54 | 3.33 → 18.71 | 0 → 0 |
| Sheltered floor | 44.93 → 45.04 | −4.23 → −4.19 | 0 → 0 |
| Cloud opening, 5–9 s | 219.29 → 219.28 | 11.63 → 11.59 | 9.90 → 9.63 |
| Pavement, 5–9 s | 118.26 → 118.26 | 10.39 → 10.39 | 0 → 0 |
| Full frame, 5–9 s | 115.14 → 115.18 | — | 0.1795 → 0.1762 |

The wet lane has a wider range of tones. Its average P05–P95 changed from 38.74–94.17 to 54.89–135.05. The track is cooler than the adjacent patch but both still favor red over blue. Full-frame Y at frames 246–268 rose from 82.00 to 85.22. The near-white fraction stayed at 0.0823%. Small differences outside the bay can include compression noise.

## Review and limits

The video review used the two-panel recording, the new source and a private 12 fps copy of the supplied reference excerpt at 12:15–12:48. The reflected bands narrow during the approach. The chips are hard to see at half size. Mean Y at the base of the wall changed by less than 0.7 between adjacent samples in the five-frame crop. This short check cannot rule out flicker on individual edges. The reference stairwell still has more irregular damage, deeper recesses and a stronger transition to a bright window. The paths differ. No blind test established viewer equivalence.

Run the [environment route](../tests/terminal_walk.gd) with an existing output directory. Encode the images in numeric order at 60 fps. Run the [measurement script](../tools/testing/spall.py) from the project root with NumPy and FFmpeg.

```sh
godot --resolution 1920x1080 --disable-vsync --fixed-fps 60 --audio-driver Dummy --script tests/terminal_walk.gd -- /tmp/walk
python3 tools/testing/spall.py
```

Both platform packages passed a byte comparison against the exported game pack. The pack passed headless startup. The desktop launchers remain untested.
