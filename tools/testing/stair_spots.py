"""Measure local dark contrast in the three upper stair areas, frames 11 to 15."""
import csv
import subprocess

import numpy as np

from plaster import REGIONS


def local_mean(image, radius=16):
    # Integral image with a zero top row and left column.
    data = np.pad(image, radius, mode="reflect")
    table = np.pad(data.cumsum(0).cumsum(1), ((1, 0), (1, 0)))
    k = radius * 2 + 1
    return (table[k:, k:] - table[:-k, k:] - table[k:, :-k] + table[:-k, :-k]) / (k*k)


def samples(version):
    raw = subprocess.check_output([
        "ffmpeg", "-v", "error", "-xerror", "-i", f"screenshots/Descent{version}.mp4",
        "-vf", "select=between(n\\,11\\,15)", "-frames:v", "5", "-fps_mode", "passthrough",
        "-an", "-pix_fmt", "rgb24", "-f", "rawvideo", "-",
    ])
    for frame, rgb in enumerate(np.frombuffer(raw, np.uint8).reshape(5, 720, 1280, 3), 11):
        light = rgb @ np.array([.2126, .7152, .0722])
        avg = local_mean(light)
        for name in ("window_end", "mid_wall", "far_wall"):
            _, _, x, y, right, bottom = REGIONS[name]
            region = np.s_[y:bottom, x:right]
            percentages = [100*np.mean(light[region] < ratio*avg[region]) for ratio in (.75, .65)]
            yield [version, frame, name, *np.round(percentages, 4)]


if __name__ == "__main__":
    with open("reports/seepage_spots.csv", "w", newline="") as out:
        rows = csv.writer(out, lineterminator="\n")
        rows.writerow(["version", "frame", "area", "dark25_pct", "dark35_pct"])
        for key in ("1410", "1411"):
            rows.writerows(samples(key))
