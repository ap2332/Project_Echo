# Orbit tokens and game audio · 1.4.0

[Watch the recording](../screenshots/Orbit.mp4) · [Frame log](orbit_frames.csv) · [Environment comparison](mill.md)

The nine-second video contains four sharp sounds and brief flashes. Start with low volume. Godot recorded the running game and its stereo mix together. A script selects three views and sends game input. There is no added soundtrack.

| Time | Location | Pulses | Ring responses | Reverb wet value at end | MP4 peak dBFS |
|---|---|---:|---:|---:|---:|
| 0–3 s | Reception exterior | 1 | 1 | 0.028 | −6.52 |
| 3–6 s | Inside bay 02 | 2 | 1 | 0.320 | −5.85 |
| 6–9 s | Wet yard | 1 | 1 | 0.028 | −6.71 |

## Controls and feedback

Select **Settings → Input → Orbit tokens**. Apply the change. The rings are off by default. They move, spin and expand with an amber glow on contact. They do not block movement or cause damage. Restart clears their state. The game uses the same environment as 1.3.22.

**Audio → EC-7 pulse** controls the pulse and its short synthetic accent. **Audio → Equipment** controls the other gear sounds. The game changes the delay, damping, room size and wet level with the location. The exterior sound has a short tail. Two pulses overlap with a longer reflection inside the loading bay. The master limiter ceiling is −2.5 dB. The measurements below apply to the recorded mix with the default volume settings.

| Audio | Sample peak dBFS | Estimated peak at 4× rate, dBTP | Full-scale samples |
|---|---:|---:|---:|
| Original PCM | −5.69 | −5.05 | 0 |
| Decoded AAC | −5.85 | −5.17 | 0 |

The first-person model lifts, dips and settles. Camera motion peaks later. The animation uses time curves. Camera shake can be set to zero. Frame 134 (4.467 s) logs the warehouse contact. The model pitch offset peaks at 0.08744 radians in that frame. The nearby camera pitch maximum occurs at frame 135. The audio peak occurs at 4.479 s. This checks recorded timing only. Display and device latency can differ.

## Review and limits

Video review covered all three views and a closer look from 4.43 to 4.68 seconds. The moving ring changes color and grows as the model lifts. The rear ring can also be seen through the door. The warehouse opening stays bright while rust and blue paint remain visible in shade. The supplied reference at 12:25.53 and 12:45.53 has stronger camera roll, raised paint flakes and small objects breaking up window light. The three stationary game views do not reproduce those movement cues. The rings are deliberately stylized. No blind audience test has established visual parity.

## Verification

The game ran on Godot 4.8 Forward+ Low at scale 1 with llvmpipe and two virtual CPUs. No hardware GPU was available. Godot took 10 minutes 32 seconds for 275 frames including shutdown. The MP4 retains the first 270 frames and nine seconds of matching audio. It uses H.264 at 1280 × 720 and 30 fps with stereo AAC at 48 kHz. The frame log contains elapsed time between process callbacks, including capture overhead. Excluding the first partial interval, the median was 1840 ms and P95 was 2999 ms. Playback rate does not measure live performance.

The input regression test passed all 13 checks. The demo checks initial visibility, the collision layer, mute, reactivation, one contact per ring and restart. The exported data passed a headless startup check and a byte comparison against both archive payloads. The desktop launchers were not tested.

Run these commands from the project root with Godot 4.8, FFmpeg and NumPy. Use a fresh settings profile for the capture.

```sh
godot --headless --fixed-fps 60 --script tests/fire.gd
godot --headless --fixed-fps 30 --script tests/orbit_demo.gd
godot --resolution 1280x720 --disable-vsync --fixed-fps 30 --write-movie /tmp/orbit.avi --script tests/orbit_demo.gd -- /tmp/orbit.csv
ffmpeg -i /tmp/orbit.avi -t 9 -vf scale=in_range=full:out_range=limited -c:v libx264 -preset fast -crf 15 -pix_fmt yuv420p -c:a aac -b:a 256k -movflags +faststart /tmp/orbit.mp4
python3 tools/testing/orbit.py /tmp/orbit.avi /tmp/orbit.mp4
```
