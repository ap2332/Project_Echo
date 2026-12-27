# Fabric in shade · 1.3.6

**Warning. The silent recordings contain muzzle flashes.**

[Compare both versions](../screenshots/ClothComparison.mp4) · [New recording](../screenshots/Cloth.mp4) · [Frame data](cloth.csv)

The earlier build is on the left. At 3.08 s, look at the left wrist below the sight. The previous material darkened the fabric twice under cover. The new material keeps the baked shadows along folds and applies the sky estimate once. A second texture sample adds fine variation to the weave.

| Area | 1.3.5 | 1.3.6 |
| --- | ---: | ---: |
| Left sleeve | 8 | 33 |
| Glove | 3 | 25 |
| Housing top | 145.5 | 145.75 |
| Housing rear | 18 | 18 |
| Loading door opening | 250 | 250 |
| Back wall | 47.25 | 47.5 |

Run `python3 tools/testing/foreground.py --cloth` with FFmpeg installed. Each value is the median of the four regional medians on frames 72 to 75. The script uses full-range grayscale at 768 × 432. The recordings use the same 108 camera samples at 1280 × 720, Low settings with native scale and a fixed 24 fps. Small differences can come from video compression. This test does not measure live performance.

The equipment test checks the four woven finishes and the transition into and out of cover. The loading door and housing are controls. The reference at 12:42.35 to 12:46.85 has stronger changes in reflected light as the camera moves past the doorway. The two scenes differ in layout and lighting. Regional brightness cannot establish whether viewers can identify a game.
