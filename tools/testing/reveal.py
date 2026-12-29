"""Use the original descent decoder to compare the landing and controls."""
import csv

import numpy as np

from descent import measure

REGIONS = {
    "front_edge": (62, 64, 470, 107, 778, 139),
    "right_return": (61, 65, 830, 180, 1030, 310),
    "left_wall": (70, 81, 42, 346, 196, 460),
    "hall": (62, 64, 515, 238, 667, 344),
    "exit": (145, 155, 448, 190, 815, 463),
}

if __name__ == "__main__":
    with open("reports/reveal_regions.csv", "w", newline="") as file:
        writer = csv.writer(file, lineterminator="\n")
        writer.writerow("build frame area gain mean_y p05_y p95_y mean_r_b diff_x diff_y".split())
        before, after = [measure(key, writer, REGIONS) for key in ("147", "148")]
    if not np.array_equal(before[:, :-1], after[:, :-1]):
        raise ValueError("Movement or exposure changed")
    for start, stop in ((34, 163), (34, 80), (80, 120), (135, 163)):
        a, b = [np.percentile(log[start:stop, -1], [50, 95, 100]) for log in (before, after)]
        print(start, stop-1, a, b, "median change (%)", round(100*(b[0]/a[0]-1), 2))
