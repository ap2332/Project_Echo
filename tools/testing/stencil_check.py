"""Compare visible paint in the center of the matched approach to bay 02."""
import csv
from pathlib import Path
import subprocess

import numpy as np


def crop(name):
    # The number is fully inside this rectangle at 6.0–8.0 seconds.
    cmd = ["ffmpeg", "-v", "error", "-nostdin", "-xerror", "-ss", "6",
           "-i", f"screenshots/{name}After.mp4", "-frames:v", "121",
           "-vf", "crop=400:340:760:660,format=gray", "-f", "rawvideo", "-"]
    return np.frombuffer(subprocess.check_output(cmd), np.uint8).reshape(121, 340, 400)


def main():
    before, after = crop("Shore"), crop("Mark")
    with Path("reports/mark_stencil.csv").open("w", newline="") as output:
        writer = csv.writer(output, lineterminator="\n")
        writer.writerow("frame threshold before_px after_px change_pct".split())
        for level in (170, 185, 200):
            counts = [(video >= level).sum(axis=(1, 2)) for video in (before, after)]
            if np.any(counts[0] == 0):
                raise ValueError("No bright paint in reference crop")
            change = 100.0 * (counts[1] / counts[0] - 1)
            for i, value in enumerate(change):
                writer.writerow([360 + i, level, counts[0][i], counts[1][i], round(value, 4)])
            print(level, "median area change (%)", np.median(change),
                  "frame 480", change[-1], "P95 step (pp)", np.percentile(abs(np.diff(change)), 95))


if __name__ == "__main__":
    main()
