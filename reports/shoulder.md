# Camera movement in a turn · 1.4.6

[New recording](../screenshots/ShoulderAfter.mp4) · [Side by side](../screenshots/ShoulderComparison.mp4) · [Earlier recording](../screenshots/CarryAfter.mp4) · [New log](shoulder_after.csv) · [Earlier log](carry_after.csv)

Start at low volume. Both recordings contain sharp sounds and brief flashes. Watch the top of the loading door between 0.6 and 2 seconds. The camera holds its tilt briefly when the view reverses. At five seconds the clip cuts to a separate run in the yard.

## Movement

The [camera mount](../scripts/camera/chest_rig.gd) filters the turn rate over time. Walking increases the response. The shoulder component also tips the camera down slightly. The combined bank has a limit of 0.185 radians before the shake setting and foot movement. Set **Camera → Camera shake** to zero to clear the shoulder response.

The baseline is the last published [moving sound comparison](carry.md) from 1.4.1. Versions 1.4.2 through 1.4.5 changed the environment. They kept the same player, audio, camera and recording scripts. The two clips show different wall and ground details. This comparison tests recorded motion and cannot isolate rendering costs.

All 300 samples match for position, speed, input yaw and exposure at log precision. The numbers below give the largest absolute roll in degrees. Frame numbers start at zero in each five-second view.

| Interval | 1.4.1 | 1.4.6 |
|---|---:|---:|
| Warehouse turn, 7–34 | 2.138 | 2.780 |
| Warehouse return, 35–55 | 2.688 | 3.425 |
| Warehouse stop, 106–117 | 0.491 | 0.492 |
| Warehouse rest, 126–133 | 0.00032 | 0.00032 |
| Yard turn, 7–34 | 2.293 | 2.945 |
| Yard return, 35–55 | 2.567 | 3.565 |
| Yard stop, 106–117 | 0.645 | 0.645 |

The review used the new video, the comparison and a private 960 × 540 proxy of the supplied reference. Around 12:32–12:38 the reference has stronger changes in horizon and height as the view rises through a dark stairwell. Echo has a more regular return and a flatter route. The illuminated rings deliberately identify a game interaction. These different scenes cannot establish visual parity. No blind test has been run.

## Sound and moving rings

The recording uses the existing game mix. No sound was added after capture. The comparison plays the 1.4.6 track. Each moving ring changes from cyan to amber and expands once. The two responses occur at the same frames as in 1.4.1.

| Location | Contact frame | Contact time | Audio peak | RMS 100–300 ms after contact |
|---|---:|---:|---:|---:|
| Warehouse | 134 | 4.467 s | 4.479 s | −21.23 dBFS |
| Yard | 269 | 8.967 s | 8.982 s | −35.58 dBFS |

The levels use both channels of the decoded MP4 at 48 kHz. The indoor sound persists longer. The measurements include the ambient mix and the response sound. They do not isolate reverb or measure device latency. Use **Audio → EC-7 pulse** to adjust volume and **Input → Orbit tokens** to show the optional rings.

| Track | Sample peak | Estimated peak at 4× | Full-scale samples |
|---|---:|---:|---:|
| Source PCM | −6.36 dBFS | −5.57 dBTP | 0 |
| Decoded AAC | −6.48 dBFS | −6.04 dBTP | 0 |

## Offline capture

Godot 4.8 recorded the running game with [scripted input](../tests/carry_walk.gd) on two virtual CPUs with Xvfb and llvmpipe. No hardware GPU was available. The capture used Forward+, Low, FXAA and full scale. It took 14 minutes and 1 second to record 305 frames. The clip uses the first 300 frames at 1280 × 720 with 48 kHz stereo AAC. The comparison has 1920 × 610 pixels. Both play for 10 seconds at 30 fps.

| Time between process callbacks, excluding frame zero | Median ms | P95 ms | Maximum ms |
|---|---:|---:|---:|
| 1.4.1 | 1702.57 | 2271.76 | 46295.00 |
| 1.4.6 | 2303.42 | 3138.36 | 56845.98 |

The median increased by 35.3% across these separate capture sessions. These times include offline work and do not predict live frame rates.

## Repeat the checks

Run the capture in a clean settings profile. Use FFmpeg and NumPy for the measurements. The [mount test](../tests/mount_flex.gd) checks the response at 24, 60 and 120 Hz, reversal, limits, decay and the zero setting.

```sh
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/shoulder.avi --script tests/carry_walk.gd -- /tmp/shoulder.csv
godot --headless --script tests/mount_flex.gd
python3 tools/testing/carry.py --shoulder
python3 tools/testing/orbit.py screenshots/ShoulderAfter.mp4
```

The Python commands above check the published files. Compare the new CSV with the published log separately.
