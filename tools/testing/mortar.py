"""Measure differences between neighbouring parts of the upper stair wall."""
import argparse
import csv
import subprocess

import numpy as np

from grain_motion import frames, track

PAIRS = {("1412", "1413"): "mortar", ("1413", "1414"): "lime", ("1414", "1415"): "flake"}


def tiles(image):
    # 640 x 120 pixels on the upper wall, excluding the stripe and rail.
    rgb = image[130:250, 320:960].astype(float)
    y = rgb @ np.array([.2126, .7152, .0722])
    rb = rgb[..., 0] - rgb[..., 2]
    for row in range(3):
        for col in range(16):
            y0, x0 = row*40, col*40
            box = np.s_[y0:y0+40, x0:x0+40]
            light = y[box]
            yield (x0+320, y0+130, light.mean(), light.std(), rb[box].mean())


def compare(versions):
    prefix = PAIRS[versions]
    with open(f"reports/{prefix}_tiles.csv", "w", newline="") as file:
        writer = csv.writer(file, lineterminator="\n")
        writer.writerow("build frame x y mean_y std_y mean_r_b".split())
        for version in versions:
            raw = subprocess.check_output([
                "ffmpeg", "-v", "error", "-xerror", "-i", f"screenshots/Descent{version}.mp4",
                "-vf", r"select=between(n\,11\,15)", "-frames:v", "5",
                "-fps_mode", "passthrough", "-an", "-pix_fmt", "rgb24", "-f", "rawvideo", "-",
            ])
            images = np.frombuffer(raw, np.uint8).reshape(5, 720, 1280, 3)
            stats = []
            # Same 160 x 80 exposed area as in the 1.4.13 visual review.
            means = images[:, 132:212, 540:700].mean(axis=(1, 2))
            print(version, "RGB at 0.4 s", means[1], "Mean R/B", np.mean(means[:, 0]/means[:, 2]))
            for i, image in enumerate(images, 11):
                parts = list(tiles(image))
                writer.writerows([version, i, x, y, *np.round(values, 4)]
                                 for x, y, *values in parts)
                stats.append(np.std(np.array(parts)[:, 2:], axis=0))
            print(version, "Mean spatial SD of brightness, contrast and R-B", np.mean(stats, axis=0))
    data = list(track(*(frames(key) for key in versions)))
    with open(f"reports/{prefix}_motion.csv", "w", newline="") as file:
        writer = csv.writer(file, lineterminator="\n")
        writer.writerow("frame x y dx dy".split() + [f"{k}{v}" for v in versions for k in ("sd", "corr")])
        writer.writerows(data)
    print("Median local contrast and correlation", np.median(np.array(data)[:, 5:], axis=0))
    print("Matches at search limit", sum(max(abs(r[3]), abs(r[4])) == 16 for r in data))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--pair", nargs=2, default=["1412", "1413"])
    pair = tuple(parser.parse_args().pair)
    if pair not in PAIRS:
        parser.error("Unregistered pair")
    compare(pair)
