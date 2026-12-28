# Door paint, light and cost after 1.3.13

![Two wall views with the two releases and three trials](../screenshots/BinderStudy.jpg)

[Pixel measurements](binder_samples.csv) · [Raw timings](binder_cost.csv) · [1.3.13 camera route](paint.md)

The upper row shows the wall near the rack at frame 101. The lower row shows the shutter at frame 180. All tests use the same 1.3.13 environment camera without player input. Only the surface shader changes. The crops are from lossless stills. The camera did not move between samples at a given pose. The captured videos use different compression and lens motion.

## A bright vertical stripe

At frame 101, a bright vertical mark runs through the blue paint. The original sky return uses the same texture channel as several stains. Trial A also uses that channel to set the paint color. This increases the contrast of the mark. B uses other channels and reduces the change in the paint color. C keeps the original normal texture sampling and changes the fine grain, normal strength and sky return. These are combined tests. They cannot establish the cost of one operation.

| Sample | Stripe excess | Rack R − B | Rack 8 px | Rack 96 px | Shutter 8 px |
|---|---:|---:|---:|---:|---:|
| 1.3.12 | 3.82 | −11.58 | 3.53 | 5.45 | 5.52 |
| 1.3.13 | 14.13 | −17.26 | 4.04 | 8.61 | 6.22 |
| A | 21.95 | −21.88 | 3.80 | 11.14 | 5.30 |
| B | 4.01 | −25.37 | 3.68 | 7.17 | 6.07 |
| C | 5.19 | −23.11 | 4.22 | 7.67 | 6.98 |

Stripe excess is the mean luma of the central strip minus the average of the two adjacent strips. Use three 20 × 82 rectangles starting at (330,388), (350,388) and (370,388). Luma uses 0.2126 R + 0.7152 G + 0.0722 B on 8-bit RGB. For the other columns, use 192 × 96 rectangles at (180,412) and (550,326). Each scale gives the median luma standard deviation in complete tiles of the indicated width. More negative R − B indicates more blue. The two shutter samples in the previous study used a wider rectangle.

## Timing protocol

Each experiment used one Godot 4.8 process with llvmpipe, two virtual CPUs, native 1920 × 1080, Low and FXAA. The timer covers the frame and image readback. It excludes file storage. Process CPU time sums user and system ticks across threads at 100 ticks per second. No hardware GPU was available.

A ran 1.3.13, 1.3.12, A and then the reverse order. It included a yard view at frame 530. B and C each ran against 1.3.13 in a separate process in forward and reverse order. Every process first rendered all its variants. Each stop omitted two frames and recorded three more in each measured round. Compare each trial with its own control. Each median uses six samples. The separate still preview for B needed termination after both image files were complete. Its times are excluded.

| Shader pair | Rack median ms | Shutter median ms | Yard median ms |
|---|---:|---:|---:|
| 1.3.12 → 1.3.13 | 3951 → 3811 | 3638 → 3673 | 2663 → 2497 |
| 1.3.13 → A | 3811 → 3913 | 3673 → 4144 | 2497 → 2654 |
| 1.3.13 → B | 4150 → 4899 | 4432 → 4541 | — |
| 1.3.13 → C | 3916 → 3983 | 4037 → 3831 | — |

The shutter median rose by 0.96% between the two releases. The fixed views did not reproduce the 8.5% increase in the full walk median. The yard also changed with the wall out of view. The sample size and run variation limit attribution. No desktop GPU result follows from these measurements.

A made the vertical mark more visible. B reduced it but increased the rack median by 18.1%. C reduced the mark by 63% and changed the two medians by +1.7% and −5.1%. In C, the absolute 8-pixel variation increased in both samples. We selected C for the moving test to check if the added contrast survived compression and whether motion exposed any new flicker.
