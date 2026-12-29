"""Measure matched loading bay clips. Run from the project root with NumPy and FFmpeg."""
import csv
from pathlib import Path

import numpy as np

from cloud import measure


def spall_samples(frame):
    areas = {}
    if 253 <= frame <= 257:
        areas["plaster"] = (1280, 788, 1640, 852)
    if 246 <= frame <= 268:
        areas.update({"wet_lane": (420, 800, 1050, 995), "sheltered": (1440, 878, 1660, 985),
                      "track": (825, 822, 905, 940), "patch": (645, 822, 723, 940)})
    return areas


def main():
    clips = {"Mill": "1.3.22", "Spall": "1.4.2"}
    logs = [np.loadtxt(f"reports/{key.lower()}_after.csv", skiprows=1, delimiter=",") for key in clips]
    if any(log.shape != (600, 9) for log in logs) or not np.array_equal(logs[0][:, :7], logs[1][:, :7]):
        raise ValueError("Camera poses or gain do not match")
    with Path("reports/spall_regions.csv").open("w", newline="") as output:
        rows = csv.writer(output, lineterminator="\n")
        rows.writerow("version frame seconds gain area mean_y p05_y p95_y mean_r_b sd_r_b pct240 pct250".split())
        for log, (key, version) in zip(logs, clips.items()):
            source = Path(f"screenshots/{key}After.mp4")
            measure(source, log, rows, version, spall_samples)
            print(version, np.percentile(log[:, 7], [50, 95, 99, 100]))


if __name__ == "__main__":
    main()
