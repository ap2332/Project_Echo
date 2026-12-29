"""Use the original descent decoder to compare the upper wall and controls."""
import csv

import numpy as np

from descent import measure

REGIONS = {
    "window_end": (11, 15, 110, 58, 417, 300),
    "mid_wall": (11, 15, 455, 97, 813, 305),
    "far_wall": (11, 15, 915, 157, 1100, 303),
    "enamel": (11, 15, 167, 374, 557, 483),
    "left_wall": (70, 81, 42, 346, 196, 460),
    "hall": (62, 64, 515, 238, 667, 344),
    "exit": (145, 155, 448, 190, 815, 463),
}

def compare(path, versions):
    with open(path, "w", newline="") as file:
        writer = csv.writer(file, lineterminator="\n")
        writer.writerow("build frame area gain mean_y p05_y p95_y mean_r_b diff_x diff_y".split())
        before, after = [measure(key, writer, REGIONS) for key in versions]
    if not np.array_equal(before[:, :-1], after[:, :-1]):
        raise ValueError("Movement or exposure changed")
    for start, stop in ((34, 163), (34, 80), (80, 120), (135, 163)):
        a, b = [np.percentile(log[start:stop, -1], [50, 95, 100]) for log in (before, after)]
        print(start, stop-1, a, b, "median change (%)", round(100*(b[0]/a[0]-1), 2))


if __name__ == "__main__":
    compare("reports/plaster_regions.csv", ("148", "149"))
