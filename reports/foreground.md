# Equipment in shade · 1.3.5

**Warning. The two silent recordings contain muzzle flashes.**

[Compare both builds](../screenshots/ForegroundComparison.mp4) · [New recording](../screenshots/Foreground.mp4) · [Frame data](foreground.csv)

The earlier build is on the left. At 1.12 s, compare the glove and the thin highlight along the sight. At 3.08 s, compare the housing against the loading door.

| Area | 1.3.4 | 1.3.5 |
| --- | ---: | ---: |
| Left sleeve | 60 | 8 |
| Glove | 50 | 3 |
| Housing top | 193 | 145.5 |
| Housing rear | 68 | 18 |
| Loading door opening | 250 | 250 |
| Back wall | 47.5 | 47.25 |

Run `python3 tools/testing/foreground.py` with FFmpeg installed. The script scales both recordings to 768 × 432 and uses full-range grayscale values from 0 to 255. Each cell gives the median of four regional medians at frames 72 through 75. These samples precede the second flash. Small changes can result from video compression.

Both recordings use the same input sequence in `tests/mount_walk.gd`, Low settings at native scale, 1280 × 720 and a fixed 24 fps. The recordings do not measure live frame rate.

## How it works

The equipment controller checks for solid cover overhead and along two rising paths behind the player. It samples about ten times per second. A filter smooths changes as the player crosses a threshold. The surface shader reduces reflected light on covered surfaces and keeps more light at grazing angles. The sight pin and scanner screen retain their emission.

The equipment test adds and removes a canopy. It checks the initial value, the transition, full cover and recovery. The estimate does not measure actual irradiance. Glass with collision can block a ray. Small openings and local lights can give a different result from the sky estimate.

In the supplied reference at 05:38, the dark gloves pick up warmth from the alley. At 12:45, the equipment forms a silhouette against the bright windows. The warehouse view has a cooler foreground with visible highlights. These scenes differ in geometry and lighting. This comparison does not establish whether viewers can distinguish the games.

The glove sample is close to black at 3 out of 255. Some fabric detail is lost. This matches the silhouette in the corridor more closely than the softer shadows in the alley. Check cloth under brighter cover before applying the same settings to other locations.
