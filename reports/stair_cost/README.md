# North stair timing check · 1.4.7

[Original descent](../descent.md) · [All synchronized intervals](raw.csv) · [Test script](../../tests/stair_cost.gd) · [Analysis](../../tools/testing/stair_cost.py)
## Findings

The fixed view did not reproduce the 14.4% increase seen during the original walk. Every comparison changed sign at least once. The measurements do not establish a speed improvement either. Keep the visible bevels and gaps until a repeatable cost is found.

![Fixed camera crops of A and B above C and D](variants.png)

| Case | Median ms across 16 intervals | Rendered primitives | Draw calls |
|---|---:|---:|---:|
| A | 2665.46 | 525751 | 1639 |
| B | 2724.42 | 525751 | 1637 |
| C | 2609.60 | 557901 | 1637 |
| D | 2538.27 | 557901 | 1636 |

Counts include render passes. They cannot be read as unique mesh triangles. All retained samples had the same counts within each case.

| Change in median interval | Block 1 | Block 2 | Block 3 | Block 4 | Paired median | Without block 1 |
|---|---:|---:|---:|---:|---:|---:|
| A → B · stone | +8.40% | +6.26% | −6.28% | +0.12% | +3.19% | +0.12% |
| B → C · geometry | −17.40% | +3.32% | −7.53% | −4.09% | −5.81% | −4.09% |
| C → D · metal | −13.10% | −8.25% | +9.85% | −1.31% | −4.78% | −1.31% |
| A → D · combined | −22.19% | +0.74% | −4.80% | −5.24% | −5.02% | −4.80% |

The first timed block overlapped the assembly of the four screenshot crops on the same host. The last column excludes this block. Computing ratios within each block gives a different result from dividing the pooled medians.

## Where the original walk slowed down

| Frames inclusive | 1.4.6 median ms | 1.4.7 median ms | Change |
|---|---:|---:|---:|
| 34–79 | 3745.01 | 3756.47 | +0.31% |
| 80–119 | 3172.02 | 3756.67 | +18.43% |
| 120–134 | 2988.41 | 3564.26 | +19.27% |
| 135–162 | 3273.82 | 3722.57 | +13.71% |
| 163–179 | 3325.59 | 3639.61 | +9.44% |

The early view shows the strips close up. At 4.50 s the view has cleared the steps. The difference persists in the hall. A visible metal surface alone is unlikely to explain the whole change. Off-camera shadow work, the shared material shader on other surfaces, debris, motion and host load remain possible contributors. These intervals are exploratory. A matched moving test with the shared shader changed across the building could separate that cost from the local differences. No game settings or assets changed for this check.


## What the test isolates

The recorded descent took 14.4% longer per median walking frame in 1.4.7. This check holds the camera still near frame 46. It compares four combinations in one process. It keeps the new chips, common scene materials, lighting and shadow settings in every combination.

| Case | Stone on the stair | Strip geometry | Strip material |
|---|---|---|---|
| A | 1.4.6 | Original | Original |
| B | 1.4.7 | Original | Original |
| C | 1.4.7 | Bevels and gaps | Original |
| D | 1.4.7 | Bevels and gaps | New metal |

Only the stair structure uses the earlier shader in A. The rest of the building still uses 1.4.7. C puts the old material on the new shape for diagnosis. A and C are experimental combinations. The C to D comparison includes any change in draw batching. The B to C comparison includes surface order and the extra fragments that the new shape covers.

## Method

Godot 4.8 Forward+ ran at 1280 × 720 with FXAA, a scale of 1.0 and the low preset. The host used two virtual CPUs and Vulkan llvmpipe. There was no hardware GPU. The view looks down the stair at 75 degrees vertical field of view and fixed exposure gain 1.36928. The menu, lens effects and foreground equipment are hidden. No player commands or movie encoding run during the measurement.

The timer starts before waiting for the next post-draw signal. It ends after a rendering server sync. The results include host scheduling. They do not measure a hardware GPU or predict live frame rate. The initial pass through D, C, B and A warms up the renderer and saves the views. It does not contribute to the summary. Each of the next four blocks places each case in a different position. Discard sample 0 after each switch and keep samples 1–4. This leaves 16 intervals per case. For paired changes, compare the two medians within each block, then take the median of the four percentage changes.

## Repeat on Linux

Use the project at this report's commit with Godot 4.8 and a working display. Fetch the 1.4.6 tag first if it is missing. The capture script writes diagnostic images to /dev/shm. Use a separate working copy to keep the published CSV intact.

```sh
git show v1.4.6:shaders/materials/field_surface.gdshader > /dev/shm/stone146.txt
godot --audio-driver Dummy --resolution 1280x720 --disable-vsync --fixed-fps 30 --script tests/stair_cost.gd -- /dev/shm/stone146.txt /dev/shm/bench147.csv
cp /dev/shm/bench147.csv reports/stair_cost/raw.csv
python3 tools/testing/stair_cost.py
```
