"""Measure matched mill clips. Run from the project root with NumPy and FFmpeg."""
import csv
from pathlib import Path

import numpy as np

from cloud import measure


def mill_samples(frame):
    if 300 <= frame < 600:
        return {
            "west_glass": (540, 394, 670, 445),
            "wall_and_twigs": (565, 287, 699, 392),
            "east_twigs": (986, 229, 1080, 357),
            "works": (505, 285, 697, 458),
        }
    return {}


def main():
    clips = {"Cargo": "1.3.21", "Mill": "1.3.22"}
    logs = [np.loadtxt(f"reports/{key.lower()}_after.csv", skiprows=1, delimiter=",") for key in clips]
    if any(log.shape != (600, 9) for log in logs) or not np.array_equal(logs[0][:, :7], logs[1][:, :7]):
        raise ValueError("Camera poses or gain do not match")
    with Path("reports/mill_regions.csv").open("w", newline="") as output:
        rows = csv.writer(output, lineterminator="\n")
        rows.writerow("version frame seconds gain area mean_y p05_y p95_y mean_r_b sd_r_b pct240 pct250".split())
        for log, (key, version) in zip(logs, clips.items()):
            source = Path(f"screenshots/{key}After.mp4")
            measure(source, log, rows, version, mill_samples)
            print(version, np.percentile(log[:, 7], [50, 95, 99, 100]))


if __name__ == "__main__":
    main()
