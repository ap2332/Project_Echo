"""Measure matched cargo clips. Run from the project root with NumPy and FFmpeg."""
import csv
from pathlib import Path

import numpy as np

from cloud import measure
from pane import floor_samples


def cargo_samples(frame):
    samples = floor_samples(frame)
    if frame < 72:
        samples.update({
            "lower": (956, 483, 1190, 668),
            "middle": (978, 212, 1170, 382),
            "left_cases": (719, 241, 886, 383),
            "totes": (563, 245, 665, 372),
            "contact": (986, 653, 1144, 673),
        })
    if frame == 146:
        samples["turn_cases"] = (1396, 345, 1670, 580)
    return samples


def main():
    clips = {"Pane": "1.3.20", "Cargo": "1.3.21"}
    logs = [np.loadtxt(f"reports/{key.lower()}_after.csv", skiprows=1, delimiter=",") for key in clips]
    if any(log.shape != (600, 9) for log in logs) or not np.array_equal(logs[0][:, :7], logs[1][:, :7]):
        raise ValueError("Camera poses or gain do not match")
    with Path("reports/cargo_regions.csv").open("w", newline="") as output:
        rows = csv.writer(output, lineterminator="\n")
        rows.writerow("version frame seconds gain area mean_y p05_y p95_y mean_r_b sd_r_b pct240 pct250".split())
        for log, (key, version) in zip(logs, clips.items()):
            source = Path(f"screenshots/{key}After.mp4")
            measure(source, log, rows, version, cargo_samples)
            print(version, np.percentile(log[:, 7], [50, 95, 99, 100]))


if __name__ == "__main__":
    main()
