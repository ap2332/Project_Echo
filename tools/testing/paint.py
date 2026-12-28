"""Run from the project root with NumPy and FFmpeg."""
import csv
from pathlib import Path
import subprocess

import numpy as np

from cloud import measure


PATCHES = {
    101: (180, 412, 372, 508),
    155: (190, 312, 510, 456),
    180: (550, 326, 1000, 433),
    210: (930, 375, 1380, 485),
    240: (1270, 450, 1700, 600),
}


def sample(frame):
    areas = {"paint": PATCHES[frame]} if frame in PATCHES else {}
    if frame < 72:
        areas["paint_hold"] = PATCHES[101]
    if 150 <= frame <= 230:
        # Approximate screen motion only. This does not track a physical point.
        x = 190 + (frame - 150) * 11
        areas["paint_turn"] = (x, 370, x + 200, 466)
    return areas


def first_second(path):
    raw = subprocess.check_output([
        "ffmpeg", "-threads", "1", "-v", "error", "-i", str(path),
        "-vf", "crop=192:96:180:412", "-frames:v", "60",
        "-pix_fmt", "rgb24", "-f", "rawvideo", "-"
    ])
    rgb = np.frombuffer(raw, np.uint8).reshape(60, 96, 192, 3)
    y = rgb @ np.array([.2126, .7152, .0722])
    change = np.abs(np.diff(y, axis=0))
    return change.mean(), np.percentile(change, 99)


def tile_contrast(path):
    # Use the same crop as the private reference review.
    raw = subprocess.check_output([
        "ffmpeg", "-threads", "1", "-v", "error", "-ss", "1.683333",
        "-i", str(path), "-frames:v", "1", "-vf", "crop=192:96:180:412",
        "-pix_fmt", "rgb24", "-f", "rawvideo", "-"
    ])
    rgb = np.frombuffer(raw, np.uint8).reshape(96, 192, 3)
    y = rgb @ np.array([.2126, .7152, .0722])
    return [np.median(y.reshape(96 // k, k, 192 // k, k).std((1, 3)))
            for k in (8, 32, 96)]


def main(clips=None, target="reports/paint_regions.csv"):
    clips = clips or [("1.3.12", "Roof"), ("1.3.13", "Paint")]
    logs = [np.loadtxt(f"reports/{name.lower()}_after.csv", skiprows=1, delimiter=",")
            for _, name in clips]
    if any(log.shape != (600, 9) for log in logs):
        raise ValueError("Expected two complete walks")
    if not np.array_equal(logs[0][:, :7], logs[1][:, :7]):
        raise ValueError("Camera poses or exposure gains differ")
    with Path(target).open("w", newline="") as out:
        writer = csv.writer(out, lineterminator="\n")
        writer.writerow("version frame seconds gain area mean_y p05_y p95_y mean_r_b sd_r_b pct240 pct250".split())
        for (version, name), log in zip(clips, logs):
            path = Path(f"screenshots/{name}After.mp4")
            measure(path, log, writer, version, sample)
            print(version, "median and P95 ms", np.percentile(log[:, 7], [50, 95]))
            print(version, "tile contrast", tile_contrast(path))
            print(version, "first second mean and P99 change", first_second(path))


if __name__ == "__main__":
    main()
