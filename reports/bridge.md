# Transfer hall test · 1.3.2

[Watch the walk](../screenshots/Bridge.mp4) · [Frame measurements](bridge.csv)

The camera moves toward the warehouse through the enclosed passage. The old floor was almost white across its full width. The new deck has a quieter reflection on the left and bands of sunlight on the right.

| Variant | Left median | Right median | Area at 220 or higher |
| --- | ---: | ---: | ---: |
| linkBase · original metal and no fins | 245 | 246 | 100% |
| linkA · new deck and fins | 164 | 171 | 0% |
| linkB · new deck, fins and window transmission | 165 | 218 | 23.9% |

Each clip contains 72 silent frames at 1280 × 720. The fixed rate is 24 fps. Low quality uses a render scale of 1.0 for this test. Auto exposure stays on. The recordings use the same start position, view and forward input. This test does not measure real-time performance.

The table uses frames 12 through 59. For each frame, the test reads full-range luma from x = 558 to 693 and y = 502 to 527. Each half is 68 pixels wide. The table shows the median of each per-frame measurement. These values describe a small region of the floor. They are not whole-frame exposure targets.

The projection uses the direction of the afternoon sun at startup, the window spacing, the crossbar and the depth of the steel fins. The floor shader adds the transmitted light to the existing lighting. Moving objects cannot block this extra term. The seven fins have collision shapes. Other metal surfaces keep their original material.

## Repeat the walk

Run the commands from the project folder.

```sh
godot --resolution 1280x720 --audio-driver Dummy --disable-vsync --fixed-fps 24 --write-movie /tmp/bridge.avi --script tests/bridge_walk.gd
godot --resolution 1280x720 --audio-driver Dummy --disable-vsync --fixed-fps 24 --write-movie /tmp/baseline.avi --script tests/bridge_walk.gd -- --baseline
```

For each capture, remove the first three frames and keep three seconds. The baseline hides the fins and uses the original floor material. The intermediate recording was made before the transmission term was added.

The test suite passed. Jolt reported two job capacity warnings. The Linux build started in headless mode. The Windows build has not been tested on a Windows host.
