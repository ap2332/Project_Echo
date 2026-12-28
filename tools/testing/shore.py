"""Measure matched 1080p clips. Run at the repository root with NumPy and FFmpeg."""
import csv
from pathlib import Path

import numpy as np

from cloud import measure


def pavement(index):
    if not 360 <= index < 600:
        return {}
    # Fixed windows follow the frame, not individual stones.
    return {
        "lane": (714, 706, 1154, 802),
        "wet_left": (300, 820, 660, 1000),
        "shoulder": (1500, 820, 1690, 962),
        "far_pool": (1110, 575, 1560, 667),
    }


def main():
    clips = [("1.3.15", "Crown"), ("1.3.16", "Shore")]
    logs = [np.loadtxt(f"reports/{name.lower()}_after.csv", skiprows=1, delimiter=",")
            for _, name in clips]
    if any(log.shape != (600, 9) for log in logs) or not np.array_equal(logs[0][:, :7], logs[1][:, :7]):
        raise ValueError("Expected 600 matching camera poses and exposure values")
    with Path("reports/shore_regions.csv").open("w", newline="") as out:
        writer = csv.writer(out, lineterminator="\n")
        writer.writerow("version frame seconds gain area mean_y p05_y p95_y mean_r_b sd_r_b pct240 pct250".split())
        for (version, name), log in zip(clips, logs):
            path = Path(f"screenshots/{name}After.mp4")
            measure(path, log, writer, version, pavement)
            print(version, "median, P95, P99 and max ms", np.percentile(log[:, 7], [50, 95, 99, 100]))


if __name__ == "__main__":
    main()
