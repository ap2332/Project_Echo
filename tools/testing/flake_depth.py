"""Estimate parallax of changed pixels using the two stationary endpoint pairs."""
import csv
from pathlib import Path
import sys

import numpy as np
from flake_slide import read_tail


def best_shift(a, b, x, y):
    template = a[y:y+32, x:x+32].astype(float)
    template -= template.mean()
    search = b[y:y+32, x-520:x+32-464].astype(float)
    windows = np.lib.stride_tricks.sliding_window_view(search, (32, 32))[0]
    windows = windows - windows.mean((1, 2), keepdims=True)
    scale = np.linalg.norm(template)*np.linalg.norm(windows, axis=(1, 2))
    scores = (template*windows).sum((1, 2))/np.maximum(1e-8, scale)
    j = int(scores.argmax())
    return 520-j, float(scores[j])


def measure(frames):
    left, right = frames[2], frames[41]
    exposed = frames[3]-left
    reverse = frames[40]-right
    for y in range(192, 576, 32):
        for x in range(520, 1249, 32):
            if (np.abs(exposed[y:y+32, x:x+32]) >= 10).sum() < 96:
                continue
            wall, w_score = best_shift(left, right, x, y)
            edge, e_score = best_shift(exposed, reverse, x, y)
            yield x, y, wall, round(w_score, 5), edge, round(e_score, 5), edge-wall


if __name__ == "__main__":
    pairs = list(measure(read_tail(Path(sys.argv[1]))))
    with open("reports/flake_depth.csv", "w", newline="") as file:
        writer = csv.writer(file, lineterminator="\n")
        writer.writerow("x y wall_px wall_corr edge_px edge_corr extra_px".split())
        writer.writerows(pairs)
    valid = [p for p in pairs if min(p[3], p[5]) >= .55 and 464 < min(p[2],p[4]) and max(p[2],p[4]) < 520]
    print(len(valid), "of", len(pairs), "valid patches")
    if valid:
        print("Median wall and edge shift and difference", np.median(valid, axis=0)[[2,4,6]])
        print("Extra pixels P10 to P90", np.percentile(np.array(valid)[:,6], [10,90]))
