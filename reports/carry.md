# Camera movement · 1.4.1

[Before](../screenshots/CarryBefore.mp4) · [After](../screenshots/CarryAfter.mp4) · [Comparison with new audio](../screenshots/CarryComparison.mp4) · [Before data](carry_before.csv) · [After data](carry_after.csv)

Start at low volume. The clips contain sharp sounds and brief flashes. Watch the top edge of the loading door as the player turns and stops. At 5 seconds the recording cuts to a separate run in the yard. This cut cannot measure adaptation across the threshold.

## What changed

The camera now responds to changes in speed and to alternating foot contacts. A damped spring returns the view to rest. The combined spring offset has a limit of 0.056 radians. Set Camera shake to zero to disable this movement. The sound mix, lighting and materials stay the same in this comparison.

All 300 samples match for player position, speed, input yaw and exposure gain at log precision. The optional rings respond at frames 134 and 269 in both runs, with frame numbers starting at zero.

| Measurement in degrees | 1.4.0 | 1.4.1 |
|---|---:|---:|
| Warehouse turn, peak absolute roll | 1.322 | 2.138 |
| Warehouse return, peak absolute roll | 1.506 | 2.688 |
| Warehouse walk, pitch range | 0.460 | 1.104 |
| Warehouse stop, pitch range | 0.106 | 0.769 |
| Yard turn, peak absolute roll | 1.477 | 2.293 |
| Yard stop, pitch range | 0.153 | 0.750 |

At frames 126–133 in the warehouse, peak absolute roll is below 0.001° in both versions. The yard ring responds earlier in its run, so the same interval includes the animation there.

## Sound and timing

The source mix peaked at −6.36 dBFS. The decoded stereo AAC track in CarryAfter peaked at −6.48 dBFS, with an estimated peak of −6.01 dBTP at 4× sampling. Neither signal contained samples at full scale. The two prominent transients occur at 4.479 and 8.982 seconds. These measurements apply to this recording only.

| Interval between process callbacks in ms | Median | P95 | Maximum |
|---|---:|---:|---:|
| 1.4.0 | 1631.231 | 2928.915 | 48484.754 |
| 1.4.1 | 1702.567 | 2271.760 | 46294.997 |

The CSV files include the partial first interval. Statistics omit it. The median increased by 4.4%. The intervals include software rendering, readback and movie output. A video conversion ran during part of the baseline. Host load and large stalls limit the comparison. These data cannot isolate the cost of the spring or predict hardware frame rates.

## Visual review

The supplied reference at 12:15–12:48 was reviewed through a private 960 × 540, 12 fps proxy. The stair turn and blue doorway show larger changes in horizon angle, irregular chips on edges and bright window highlights broken up by debris. Echo shows more movement against the door frame in the new run. Its path remains more regular, its surfaces cleaner and the ring graphics deliberately stylized. The scenes and camera paths differ. No blind viewer test has established visual equivalence.

## Reproduction

Use Godot 4.8 Forward+ with the Low preset, FXAA and scale 1. The capture host used Xvfb, two virtual CPUs and llvmpipe without a hardware GPU. Copy the same [capture script](../tests/carry_walk.gd) into the 1.4.0 checkout. Use a different output path for each run.

```sh
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/carry.avi --script tests/carry_walk.gd -- /tmp/carry.csv
python3 tools/testing/carry.py
python3 tools/testing/orbit.py screenshots/CarryAfter.mp4
```

Each offline movie retains the first 300 of 305 frames for 10 seconds of playback at 30 fps. The originals use 1280 × 720 H.264 and 48 kHz stereo AAC. The comparison places two 960 × 540 views below labels. The audio tool reports peaks for the full file and three separate 3-second windows.

The mount test checks response at 24, 60 and 120 Hz, decay, the amplitude limit and the zero setting. The camera response and interaction tests also passed. Both platform archives passed a game data byte check. The exported pack passed headless startup. The desktop launchers were not run.
