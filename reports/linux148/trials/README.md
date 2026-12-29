# Linux desktop trials · 1.4.8

[Buffered desktop recording with sound](../../../screenshots/Buffered148.mp4) · [All quiet intervals](quiet.csv) · [Earlier run and control](../README.md)

If PulseAudio sound stops briefly, try `PULSE_LATENCY_MSEC=160 sh Play.sh` in the extracted Linux folder. This requests more buffering for one session. It can increase the delay before you hear a sound. Use `sh Play.sh` to return to the default. The package and its settings did not change.

## Results

Each row links to the captured stereo track, image differences and X11 events. Counts include quiet intervals of at least 40 ms. The 150 ms column is a subset. The median uses only full intervals between window updates in the observation period.

| Launch option | Count | Quiet time (s) | ≥150 ms | Visible changes | Median update interval (ms) | LUFS-I | dBTP |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [One llvmpipe worker](worker.m4a) | 55 | 3.557 | 0 | [4](worker-changes.csv) | [5820](worker-events.csv) | −37.6 | −17.7 |
| [Default](default.m4a) | 40 | 2.536 | 1 | [5](default-changes.csv) | [3570.5](default-events.csv) | −37.7 | −18.3 |
| [160 ms request](buffer.m4a) | 3 | 0.246 | 0 | [11](buffer-changes.csv) | [1753.5](buffer-events.csv) | −36.5 | −17.0 |

The earlier default run had 76 intervals (5.604 s), including six of at least 150 ms. The control had three (0.396 s), all shorter than 150 ms. For the control, the game was closed and the sink played a different source. Quiet samples can occur during normal ambience. They do not prove that the device ran out of samples. No physical output delay was measured.

## Procedure and limits

- Use the [unchanged Linux package](https://github.com/ap2332/Project_Echo/tree/v1.4.8-linux-x86_64) with Low graphics, Vulkan llvmpipe and a CPU quota of two CPU seconds per second. Start a new Xvfb display and PulseAudio sink for each run. Retain the driver cache. Apply each option only to the game. The worker trial used `LP_NUM_THREADS=1`. A fourth trial limited the game to two of three available logical CPUs. The menu did not appear within five minutes. The screen remained black at the check. We stopped the trial and excluded it from the table. This single timeout does not establish the cause.
- Select Start Demo. Record 24 seconds at the entrance. Hold W from about 3 to 19 seconds. Use no interaction input. Record 1280 × 720 at 5 Hz and stereo audio at 48 kHz. Use the original elapsed time. The video samples show the same entrance but different travel distances. Each option had one run. Host load, startup timing and camera position can affect these results. The test cannot attribute a display speed change to audio buffering.
- Count adjacent samples with a mean absolute difference above one gray level at 320 × 180. XDamage reports updates to the game window, even if the picture looks the same. Event times use a monotonic clock just before capture starts. The first interval crosses that boundary. The server clock gives the interval in milliseconds. Video time can differ from the event clock. Neither measure gives engine frame times. Motion remains too slow to assess visual parity on this host.
- Copy AAC tracks without conversion. Decode to stereo float at 48 kHz. Count contiguous samples with both channel magnitudes below 0.001 for at least 1920 samples. Stop at 24 seconds to exclude padding. Measure loudness and true peak with FFmpeg EBU R128.

From the repository root, use FFmpeg, Python 3 and NumPy to repeat the checks.

```sh
python3 tools/testing/audio_intervals.py screenshots/Launch148.mp4 reports/linux148/control.mp4 reports/linux148/trials/*.m4a > /tmp/echo-quiet.csv
diff reports/linux148/trials/quiet.csv /tmp/echo-quiet.csv
python3 tools/testing/desktop_capture.py screenshots/Buffered148.mp4 /tmp/echo-buffer
diff reports/linux148/trials/buffer-changes.csv /tmp/echo-buffer/changes.csv
ffmpeg -i screenshots/Buffered148.mp4 -vn -af ebur128=peak=true -f null -
```
