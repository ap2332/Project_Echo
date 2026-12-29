"""Measure differences between neighbouring parts of the upper stair wall."""
import csv
import subprocess

import numpy as np

from grain_motion import frames, track

VERSIONS = ("1412", "1413")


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


def compare():
    with open("reports/mortar_tiles.csv", "w", newline="") as file:
        writer = csv.writer(file, lineterminator="\n")
        writer.writerow("build frame x y mean_y std_y mean_r_b".split())
        for version in VERSIONS:
            raw = subprocess.check_output([
                "ffmpeg", "-v", "error", "-xerror", "-i", f"screenshots/Descent{version}.mp4",
                "-vf", r"select=between(n\,11\,15)", "-frames:v", "5",
                "-fps_mode", "passthrough", "-an", "-pix_fmt", "rgb24", "-f", "rawvideo", "-",
            ])
            images = np.frombuffer(raw, np.uint8).reshape(5, 720, 1280, 3)
            stats = []
            for i, image in enumerate(images, 11):
                parts = list(tiles(image))
                writer.writerows([version, i, x, y, *np.round(values, 4)]
                                 for x, y, *values in parts)
                stats.append(np.std(np.array(parts)[:, 2:], axis=0))
            print(version, "Mean spatial SD of brightness, contrast and R-B", np.mean(stats, axis=0))
    data = list(track(*(frames(key) for key in VERSIONS)))
    with open("reports/mortar_motion.csv", "w", newline="") as file:
        writer = csv.writer(file, lineterminator="\n")
        writer.writerow("frame x y dx dy sd1412 corr1412 sd1413 corr1413".split())
        writer.writerows(data)
    print("Median local contrast and correlation", np.median(np.array(data)[:, 5:], axis=0))
    print("Matches at search limit", sum(max(abs(r[3]), abs(r[4])) == 16 for r in data))


if __name__ == "__main__":
    compare()
