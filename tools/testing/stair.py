"""Check the two continuous stair recordings and measure decoded RGB samples."""
import csv
from pathlib import Path
import subprocess

import numpy as np


def samples(i):
    yield "full", (0, 0, 1280, 720)
    if 6 <= i < 20:
        yield "left_wall", (171, 269, 367, 432)
        yield "sky_at_base", (725, 148, 926, 213)
        yield "steps", (780, 414, 1040, 607)
    if 57 <= i < 66:
        yield "lower_window", (518, 278, 767, 339)
    if 117 <= i < 124:
        yield "upper_window", (365, 218, 887, 390)
        yield "side_at_top", (90, 208, 206, 356)
    if 157 <= i < 165:
        yield "view_out", (365, 147, 956, 497)
    if 226 <= i < 240:
        yield "turn", (604, 175, 926, 540)


def main():
    baseline = None
    with Path("reports/stair_regions.csv").open("w", newline="") as f:
        out = csv.writer(f, lineterminator="\n")
        out.writerow("version frame area gain mean_y p05_y p95_y mean_r_b pct250".split())
        for label, version in [("Before", "1.4.2"), ("After", "1.4.3")]:
            data = np.loadtxt(f"reports/stair_{label.lower()}.csv", delimiter=",", skiprows=1)
            if data.shape != (240, 10) or not np.array_equal(data[:, 0], np.arange(240)):
                raise ValueError("Incomplete route")
            if baseline is not None and not np.array_equal(baseline, data[:, :8]):
                raise ValueError("Pose or gain changed")
            baseline = data[:, :8]
            print(label, np.percentile(data[:, 8], [50, 95, 100]))
            cmd = ["ffmpeg", "-v", "error", "-xerror", "-i", f"screenshots/Stair{label}.mp4",
                   "-an", "-pix_fmt", "rgb24", "-f", "rawvideo", "-"]
            with subprocess.Popen(cmd, stdout=subprocess.PIPE) as decoder:
                for i in range(240):
                    rgb = np.frombuffer(decoder.stdout.read(1280*720*3), np.uint8).reshape(720, 1280, 3)
                    for area, (x, y, right, bottom) in samples(i):
                        r, g, b = rgb[y:bottom, x:right].astype(np.float32).transpose(2, 0, 1)
                        luma = .2126*r + .7152*g + .0722*b
                        stats = [luma.mean(), *np.percentile(luma, [5, 95]), (r-b).mean(),
                                 100*np.mean(luma >= 250)]
                        out.writerow([version, i, area, data[i, 7], *np.round(stats, 5)])
                if decoder.stdout.read() or decoder.wait():
                    raise ValueError("Unexpected video length or decode error")


if __name__ == "__main__":
    main()
