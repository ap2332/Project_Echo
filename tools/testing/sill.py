"""Measure decoded Sill clips. Run from the repository root with NumPy and FFmpeg."""
import csv
from pathlib import Path
import subprocess

import numpy as np


def measure(version):
    clip = Path(f"screenshots/Sill{version.title()}.mp4")
    command = ["ffmpeg", "-nostdin", "-v", "error", "-xerror", "-i", str(clip),
               "-an", "-pix_fmt", "rgb24", "-f", "rawvideo", "-"]
    log = np.loadtxt(f"reports/sill_{version}.csv", skiprows=1, delimiter=",")
    if log.shape != (600, 9) or not np.array_equal(log[:, 0], np.arange(600)):
        raise ValueError("Missing camera or time samples")
    rows = []
    with subprocess.Popen(command, stdout=subprocess.PIPE) as ff:
        for index in range(600):
            frame = np.frombuffer(ff.stdout.read(1080 * 1920 * 3), np.uint8)
            rgb = frame.reshape(1080, 1920, 3).astype(np.float32)
            y = rgb[:, :, 0]*.2126 + rgb[:, :, 1]*.7152 + rgb[:, :, 2]*.0722
            values = [np.mean(y >= 250)*100, np.mean(y >= 254.5)*100]
            if 300 <= index < 540:
                # Fixed windows on the outdoor leg. No semantic segmentation.
                for tile in (y[80:150, 720:1200], y[695:850, 600:1320]):
                    values.extend((np.mean(tile >= 250)*100, tile.mean(), tile.std()))
            else:
                values.extend([np.nan]*6)
            rows.append(values)
        if ff.stdout.read() or ff.wait():
            raise ValueError("Unexpected video length or decoder error")
    return log, np.array(rows)


def main():
    a, before = measure("before")
    b, after = measure("after")
    if not np.array_equal(a[:, :6], b[:, :6]):
        raise ValueError("Camera paths do not match")
    cols = ["gain", "near_white_pct", "white_pct", "sky_pct", "sky_mean", "sky_sd",
            "pavement_pct", "pavement_mean", "pavement_sd"]
    with open("reports/sill_exposure.csv", "w", newline="") as out:
        writer = csv.writer(out, lineterminator="\n")
        writer.writerow(["frame", "seconds"] + [v+"_"+c for v in ("before", "after") for c in cols])
        for i in range(600):
            data = [a[i, 6], *before[i], b[i, 6], *after[i]]
            writer.writerow([i, f"{i/60:.6f}"] + ["" if np.isnan(x) else f"{x:.6f}" for x in data])
    for camera, data in ((a, before), (b, after)):
        print("ms P50/P95/P99/max", np.percentile(camera[:, 7], [50, 95, 99, 100]))
        print("frame and save totals (s)", camera[:, 7:].sum(axis=0)/1000)
        print("all, peak, peak frame", data[:, 0].mean(), data[:, 0].max(), data[:, 0].argmax())
        print("5–9 s", data[300:540].mean(axis=0))
        for i in [60, 180, 240, 281, 300, 333, 360, 413, 480, 539, 590]:
            print(i, camera[i, 6], round(data[i, 0], 3))


if __name__ == "__main__":
    main()
