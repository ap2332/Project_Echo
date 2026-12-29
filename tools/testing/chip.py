"""Measure the stair wall at the two stops. Run with NumPy and FFmpeg."""
import argparse
import csv
from pathlib import Path
import subprocess

import numpy as np


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--patina", action="store_true", help="Compare 1.4.4 and 1.4.5")
    args = parser.parse_args()
    versions = [("Stair", "1.4.3"), ("Chip", "1.4.4"), ("Patina", "1.4.5")]
    pair = versions[1:] if args.patina else versions[:2]
    reference = None
    with Path(f"reports/{pair[-1][0].lower()}_regions.csv").open("w", newline="") as file:
        out = csv.writer(file, lineterminator="\n")
        fields = "version frame area gain mean_y p05_y p95_y mean_r_b gradient frame_delta".split()
        if args.patina:
            fields.append("pct_y_gt_120")
        out.writerow(fields)
        for key, version in pair:
            log = np.loadtxt(f"reports/{key.lower()}_after.csv", delimiter=",", skiprows=1)
            if log.shape != (240, 10) or not np.array_equal(log[:, 0], np.arange(240)):
                raise ValueError("Missing frames")
            if reference is not None and not np.array_equal(log[:, :8], reference):
                raise ValueError("Camera or exposure mismatch")
            reference = log[:, :8]
            print(key, "median, p95, max, slowest index", np.percentile(log[:, 8], [50, 95, 100]),
                  np.argmax(log[:, 8]))
            cmd = ["ffmpeg", "-v", "error", "-xerror", "-i", f"screenshots/{key}After.mp4",
                   "-an", "-pix_fmt", "rgb24", "-f", "rawvideo", "-"]
            previous = {}
            with subprocess.Popen(cmd, stdout=subprocess.PIPE) as decoder:
                for i in range(240):
                    rgb = np.frombuffer(decoder.stdout.read(1280*720*3), np.uint8).reshape(720, 1280, 3)
                    if 6 <= i < 20:
                        areas = {"base": (70, 270, 355, 625)}
                    elif 225 <= i < 240:
                        areas = {"landing": (788, 190, 1110, 535), "glass": (350, 145, 590, 392)}
                    else:
                        continue
                    for name, (x, y, right, bottom) in areas.items():
                        r, g, b = rgb[y:bottom, x:right].astype(np.float32).transpose(2, 0, 1)
                        light = .2126*r + .7152*g + .0722*b
                        edge = sum(np.abs(np.diff(light, axis=axis)).mean() for axis in [0, 1])*.5
                        delta = round(float(np.abs(light-previous[name]).mean()), 5) if name in previous else ""
                        previous[name] = light
                        stats = [light.mean(), *np.percentile(light, [5, 95]), (r-b).mean(), edge]
                        row = [version, i, name, log[i, 7], *np.round(stats, 5), delta]
                        if args.patina:
                            row.append(round(float((light > 120).mean()) * 100, 5))
                        out.writerow(row)
                if decoder.stdout.read() or decoder.wait():
                    raise ValueError("Unexpected length or decoder error")


if __name__ == "__main__":
    main()
