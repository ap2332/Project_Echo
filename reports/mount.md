# Camera movement · 1.3.3

**Warning. The silent clip contains muzzle flashes.**

[Watch the test](../screenshots/Mount.mp4) · [Camera angles by input frame](mount.csv)

| Action | 1.3.2 | 1.3.3 |
| --- | ---: | ---: |
| First turn | 1.37° | 2.97° |
| Return turn | 0.83° | 2.19° |
| First shot | 0.57° | 0.72° |
| Aimed shot | 0.55° | 0.59° |

For each turn, the table gives the largest absolute roll angle. For each shot, it gives the maximum pitch in five samples minus the pitch one sample before the shot. These angles come from the camera mount. They include breathing and movement. The input frame numbers refer to the test log.

Run `godot --resolution 1280x720 --fixed-fps 24 --write-movie mount.avi --script tests/mount_walk.gd`. The test uses the Low preset with a render scale of 1.0. It applies two 43° turns, releases movement at frames 26 and 64, and fires at frames 34 and 79. Both runs have the same speed to within 0.001 m/s. The video omits startup and shutdown frames. Fixed-rate recording does not measure live frame rate.

The spring test uses a constant input for half a second at 24, 60 and 120 updates per second. It checks the angle, decay, output limit and reset with camera shake off. Variable mouse input can still give different results at different update rates.

The warehouse door stays visible through the sight. The shaded floor remains bright, and the racks still repeat. This test does not establish whether viewers can identify the game.

## Visual comparison

[Watch both runs together](../screenshots/MountComparison.mp4). The earlier build is on the left. The new build is on the right.

At 0.75 s the roof line tilts more in the new build. At 3.125 s the sight still frames the loading door. Changing camera movement had little effect on the brightness distribution.

| Sample | P5 | Median | P95 | Pixels at or below 40 |
| --- | ---: | ---: | ---: | ---: |
| 1.3.2 · warehouse, 3.125 s | 41 | 95 | 222 | 3.5% |
| 1.3.3 · warehouse, 3.125 s | 41 | 95 | 223 | 3.4% |
| Reference · outdoor turn, 05:38.500 | 5 | 48 | 215 | 44.1% |
| Reference · corridor, 12:45.167 | 2 | 31 | 173 | 56.2% |

FFmpeg scaled each frame to 640 × 360 with area sampling and full-range grayscale output. The reference is the supplied 60 fps video. The scenes, framing and coverage of the weapon differ. The values describe these frames only. Do not use them as global exposure targets.

The reference has warm masonry in the alley and cooler shadows in the corridor. Bright window edges spread color near the corners. The center retains fine detail. In the warehouse, try reducing fill under the racks, varying carton finishes and adding wear at loading points. Keep the sunlit doorway legible. Repeat the test with the same camera path.
