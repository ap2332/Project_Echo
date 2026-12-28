"""Compare the skylight and the shaded floor in the two source recordings."""
import csv
from pathlib import Path

import numpy as np

from cloud import measure


def floor_samples(frame):
    # Fixed image rectangles during the 1.2 s hold. The camera turns after this.
    if frame < 72:
        return {
            "lit_rack": (1060, 811, 1300, 866),
            "lit_near": (765, 1020, 959, 1074),
            "beam": (1030, 936, 1160, 957),
            "shade": (215, 700, 348, 753),
            "rack_box": (716, 263, 837, 335),
        }
    if frame == 146:
        return {"turn_lit": (1210, 947, 1460, 1040), "turn_shade": (555, 620, 780, 735)}
    if frame == 271:
        return {"sill": (620, 743, 1160, 778), "door_wall": (1520, 563, 1765, 719)}
    return {}


def main():
    clips = {"Lift": "1.3.19", "Pane": "1.3.20"}
    logs = [np.loadtxt(f"reports/{key.lower()}_after.csv", skiprows=1, delimiter=",") for key in clips]
    if any(log.shape != (600, 9) for log in logs) or not np.array_equal(logs[0][:, :7], logs[1][:, :7]):
        raise ValueError("Camera poses or gain do not match")
    with Path("reports/pane_regions.csv").open("w", newline="") as output:
        rows = csv.writer(output, lineterminator="\n")
        rows.writerow("version frame seconds gain area mean_y p05_y p95_y mean_r_b sd_r_b pct240 pct250".split())
        for log, (key, version) in zip(logs, clips.items()):
            source = Path(f"screenshots/{key}After.mp4")
            measure(source, log, rows, version, floor_samples)
            print(version, np.percentile(log[:, 7], [50, 95, 99, 100]))


if __name__ == "__main__":
    main()
