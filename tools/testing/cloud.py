"""Compare decoded 1080p daylight captures. Run at the repository root."""
import csv
from pathlib import Path
import subprocess

import numpy as np


# Pixel bounds are half-open. Use the same rectangles in both clips.
REGIONS = {
    "wall": (550, 326, 1000, 433),
    "sky_left": (410, 70, 795, 175),
    "opening": (475, 148, 750, 250),
    "sky_right": (1140, 70, 1510, 175),
    "crown": (1215, 345, 1560, 436),
    "fence": (1200, 493, 1530, 531),
    "pavement": (600, 695, 1320, 850),
    "water": (382, 713, 650, 766),
}


def measure(path, camera, writer, version, extra_regions=None):
    cmd = ["ffmpeg", "-nostdin", "-v", "error", "-xerror", "-i", str(path),
           "-an", "-pix_fmt", "rgb24", "-f", "rawvideo", "-"]
    with subprocess.Popen(cmd, stdout=subprocess.PIPE) as ff:
        for index in range(600):
            raw = ff.stdout.read(1080 * 1920 * 3)
            rgb = np.frombuffer(raw, np.uint8).reshape(1080, 1920, 3)
            y = rgb[:, :, 0]*np.float32(.2126) + rgb[:, :, 1]*np.float32(.7152) + rgb[:, :, 2]*np.float32(.0722)
            info = [version, index, round(index/60, 6), camera[index, 6]]
            writer.writerow(info+["full", round(float(y.mean()), 4), "", "", "", "",
                                  round(np.mean(y >= 240)*100, 5), round(np.mean(y >= 250)*100, 5)])
            regions = extra_regions(index) if extra_regions else {}
            if 300 <= index < 540:
                regions.update({k: v for k, v in REGIONS.items() if k not in ("wall", "water")})
            if index == 333:
                regions["water"] = REGIONS["water"]
            if index == 180:
                regions["wall"] = REGIONS["wall"]
            for name, (x0, y0, x1, y1) in regions.items():
                tile = y[y0:y1, x0:x1]
                colors = rgb[y0:y1, x0:x1].astype(np.float32)
                rb = colors[:, :, 0] - colors[:, :, 2]
                lo, hi = np.percentile(tile, [5, 95])
                values = [tile.mean(), lo, hi, rb.mean(), rb.std(),
                          np.mean(tile >= 240)*100, np.mean(tile >= 250)*100]
                writer.writerow(info + [name] + [round(float(v), 5) for v in values])
        if ff.stdout.read() or ff.wait():
            raise ValueError("Unexpected video length or decoder error")


def main():
    a, b = [np.loadtxt(f"reports/{key}_after.csv", skiprows=1, delimiter=",")
            for key in ["sill", "cloud"]]
    if a.shape != (600, 9) or b.shape != a.shape or not np.array_equal(a[:, :7], b[:, :7]):
        raise ValueError("Camera poses or gain do not match")
    with Path("reports/cloud_regions.csv").open("w", newline="") as out:
        writer = csv.writer(out, lineterminator="\n")
        writer.writerow("version frame seconds gain area mean_y p05_y p95_y mean_r_b sd_r_b pct240 pct250".split())
        measure("screenshots/SillAfter.mp4", a, writer, "1.3.8")
        measure("screenshots/CloudAfter.mp4", b, writer, "1.3.9")


if __name__ == "__main__":
    main()
