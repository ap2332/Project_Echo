# Warehouse test · 1.3.4

**Warning. The videos contain muzzle flashes.**

[Compare both builds](../screenshots/WarehouseComparison.mp4) · [New recording](../screenshots/Warehouse.mp4) · [Raw values](warehouse.csv)

The left view shows 1.3.3. The right view shows 1.3.4. Look below the orange rack beam, then follow the strip of light across the concrete. The open aisle is darker. The window and back wall retain their brightness.

| Area | 1.3.3 | 1.3.4 |
| --- | ---: | ---: |
| Floor by rack | 234 | 185 |
| Floor below beam | 169 | 124.5 |
| Sunlit concrete | 235 | 205.5 |
| Open aisle | 196 | 128 |
| Lower cartons | 141 | 116.5 |
| Upper window | 248 | 248 |
| Back wall | 48 | 48 |

Run `python3 tools/testing/warehouse.py` with FFmpeg installed. The script scales each frame to 768 × 432 with area sampling and full-range grayscale output. The table gives the median of four regional medians on a scale of 0 to 255. Frames 26 to 29 show the rack just before the first shot. Small differences can result from compression. The two floor samples near the rack include different amounts of direct light.

Both recordings use the [same camera sequence](../tests/mount_walk.gd), Low settings at native scale, 1280 × 720 and a fixed 24 fps. They do not measure live performance. The test checks 24 rack locations through their collision shapes, the sun direction and material settings.

## Limits

The material approximates the light pattern for the fixed roof and storage plan. It changes the surface color, roughness and occlusion. A moving object cannot block this material effect. The scene still uses the existing light sources and shadow maps.

The supplied reference at 12:45 shows a narrow pool of window light, debris that breaks up the light and a dark foreground. The warehouse has a broader lit area, cleaner edges and more repeated containers. The views have different layouts. Matching their overall brightness would not establish visual equivalence.
