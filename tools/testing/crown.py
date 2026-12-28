"""Measure the yard skyline. Use FFmpeg, NumPy and SciPy from the project root."""
import csv
from pathlib import Path
import subprocess
import sys

import numpy as np
from scipy import ndimage

from alder import canopy
from paint import main as measure_walk

CLIPS = [("1.3.14", "Coat"), ("1.3.15", "Crown")]


def outline(y, threshold):
    # A component that reaches the base of the crop can belong to the canopy.
    labels, _ = ndimage.label(y < threshold, np.ones((3, 3)))
    anchored = np.unique(labels[-1])
    sizes = np.bincount(labels.ravel())
    sizes[anchored] = 0
    sizes[0] = 0
    connected = (labels > 0) & np.isin(labels, anchored)
    occupied = connected.any(axis=0)
    heights = connected[:, occupied].argmax(axis=0)
    return occupied.sum(), heights.std(), sizes[sizes >= 8].sum()


def profile(path, version, writer):
    # Sample every 100 ms. Keep odd crop coordinates by converting to RGB first.
    cmd = ["ffmpeg", "-nostdin", "-v", "error", "-xerror", "-ss", "6",
           "-i", str(path), "-vf", r"select=not(mod(n\,6)),format=rgb24,crop=480:285:1216:125",
           "-fps_mode", "passthrough", "-f", "rawvideo", "-"]
    rgb = np.frombuffer(subprocess.check_output(cmd), np.uint8).reshape(40, 285, 480, 3)
    for i, frame in enumerate(rgb):
        y = frame @ np.array([.2126, .7152, .0722])
        for threshold in (115, 127, 139):
            width, sd, isolated = outline(y, threshold)
            writer.writerow([version, 360 + i * 6, threshold, width, round(sd, 4), isolated])


if __name__ == "__main__":
    if "--outline-only" not in sys.argv:
        measure_walk(CLIPS, "reports/crown_regions.csv")
    with Path("reports/crown_outline.csv").open("w", newline="") as out:
        rows = csv.writer(out, lineterminator="\n")
        rows.writerow("version frame threshold occupied_columns skyline_sd_px isolated_area_px".split())
        for tag, clip in CLIPS:
            source = Path(f"screenshots/{clip}After.mp4")
            profile(source, tag, rows)
            print(tag, "edge contrast, stationary mean and P99 change", canopy(source))
