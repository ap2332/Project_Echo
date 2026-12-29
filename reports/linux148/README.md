# Linux launcher check · 1.4.8

[24-second desktop recording with sound](../../screenshots/Launch148.mp4) · [Screen changes](changes.csv) · [Quiet intervals](quiet.csv) · [Control recording](control.mp4)

**The Linux package starts, but the software renderer on this host cannot sustain playable motion.** This capture uses elapsed time. Long still sections are present in the actual display output. The [offline descent](../reveal.md) shows the game at a fixed playback rate.

## Package and controls

The test used the [Linux release tree](https://github.com/ap2332/Project_Echo/tree/v1.4.8-linux-x86_64) at commit `6680c241085d9c492dd5257720e138bf28a429c4`. The local tag matched the published commit. The test used a local Git archive. It did not test a web download.

1. Extract the tree to a fresh directory with spaces in its name. Run `sh Play.sh` from outside that directory. The launcher joined three parts into a 231497860-byte pack. Its SHA-256 matched the export (`9792c85c74896219f54cb6edc6c7df1712a507141828a642e275e83ff310cc72`). The first launch reached the menu without an audio device. Godot logged the missing device and used its dummy driver.
2. Start again with a private PulseAudio sink. The pack kept its inode, size and modification time. The second run used the same unmodified executable and launcher. The menu showed 1.4.8. This run took roughly two minutes from the initial Start Demo request to the first observed outdoor view. The test retried Enter while waiting. This was a manual observation interval.
3. Walk toward the entrance with W. Press Escape to pause. Select Quit with the keyboard. The launcher exited with code 0. No firing or interaction input was used.

[![First launch](menu.png)](menu.png)
[![Pause after the walk](pause.png)](pause.png)

## Capture limits

Godot 4.8 Forward+ ran on Vulkan llvmpipe in an isolated 1280 × 720 Xvfb session with two virtual CPUs. No hardware GPU or physical audio device was present. FFmpeg recorded the display at 5 Hz and the virtual sink monitor in stereo at 48 kHz. The game sent 44.1 kHz stereo to PulseAudio. The capture used H.264 and AAC. It starts after entry into the scene. W was held approximately 3–20 s into the recording. The recording has no speed adjustment or replacement sound.

Of 119 consecutive image pairs, four exceeded a mean absolute change of one gray level at 320 × 180. They occurred at 4.8, 11.0, 15.4 and 20.6 seconds. These are visible changes in a sampled recording. They do not count engine frames. The entrance canopy gets larger while the top of the building stays in view. The tree crowns frame the corners and the ground remains quite uniform. Long holds prevent a reliable assessment of motion. The reference at 12:15–12:48 is an indoor sequence with strong side light. This exterior run cannot establish visual parity.

Audio measured −38.1 LUFS integrated and −16.5 dBTP. Six intervals below −60 dB for at least 150 ms totaled 1.321 s. The longest lasted 337 ms. A second 24-second capture used the same recording settings with the game closed. It looped the audio from Descent148.mp4 through a fresh virtual sink on a blank screen. No intervals met the same threshold. This control differs in source signal and CPU load. It cannot separate scheduling, game mixing or capture effects. A physical output device and the Windows launcher remain untested.

## Repeat the measurements

Run the commands from the project root with FFmpeg, Python and NumPy. The first command updates the CSV files in this directory. The second command uses a separate output directory.

```sh
python3 tools/testing/desktop_capture.py
python3 tools/testing/desktop_capture.py reports/linux148/control.mp4 /tmp/echo-control
```

[Compare four launcher settings and inspect X11 update times](trials/README.md)
