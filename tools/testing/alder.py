"""Measure the matched daylight route and the final stationary tree crowns."""
import csv
from pathlib import Path
import subprocess

import numpy as np

from cloud import measure


def canopy(path):
    # Stay inside the right-hand canopy. Exclude the lamp, sky and fence.
    cmd = ["ffmpeg", "-nostdin", "-v", "error", "-xerror", "-ss", "6",
           "-i", str(path), "-vf", "crop=340:90:1216:346,format=gray",
           "-f", "rawvideo", "-"]
    y = np.frombuffer(subprocess.check_output(cmd), np.uint8).reshape(240, 90, 340)
    y = y.astype(np.float32)
    # The camera stops at 9.3 seconds. Wind and video compression still vary.
    stationary = y[204:]
    gradient = np.abs(np.diff(y, axis=2)).mean(axis=(1, 2))
    change = np.abs(np.diff(stationary, axis=0))
    return gradient.mean(), change.mean(), np.percentile(change, 99)


def compare(keys, versions, extra_regions=None):
    data = [np.loadtxt(f"reports/{key}_after.csv", skiprows=1, delimiter=",")
            for key in keys]
    if any(a.shape != (600, 9) for a in data) or not np.array_equal(data[0][:, :7], data[1][:, :7]):
        raise ValueError("Camera poses or gain do not match")
    with Path(f"reports/{keys[-1]}_regions.csv").open("w", newline="") as out:
        writer = csv.writer(out, lineterminator="\n")
        writer.writerow("version frame seconds gain area mean_y p05_y p95_y mean_r_b sd_r_b pct240 pct250".split())
        for camera, key, version in zip(data, keys, versions):
            path = Path(f"screenshots/{key.capitalize()}After.mp4")
            measure(path, camera, writer, version, extra_regions)
            print(version, "one-pixel contrast, stationary mean and P99 change", canopy(path))


if __name__ == "__main__":
    compare(("cloud", "alder"), ("1.3.9", "1.3.10"))
