"""Compare three nonregistered wall crops at the same output resolution."""
import csv
from pathlib import Path
import subprocess
import sys

import numpy as np


def measure(path, second, x, y):
    frame = subprocess.check_output([
        "ffmpeg", "-v", "error", "-xerror", "-ss", str(second), "-i", str(path),
        "-an", "-frames:v", "1", "-vf", "scale=1280:720:flags=area",
        "-pix_fmt", "rgb24", "-f", "rawvideo", "-",
    ])
    rgb = np.frombuffer(frame, np.uint8).reshape(720, 1280, 3)
    roi = rgb[y:y+80, x:x+224].astype(float)
    light = roi @ np.array([.2126, .7152, .0722])
    result = [light.mean(), *np.percentile(light, [5, 95]),
              (roi[..., 0] - roi[..., 2]).mean()]
    for offset in (1, 4, 16, 32):
        for axis in (1, 0):
            a = np.moveaxis(light, axis, 0)
            result.append(np.abs(a[offset:] - a[:-offset]).mean())
    return np.round(result, 3)


if __name__ == "__main__":
    output = csv.writer(sys.stdout, lineterminator="\n")
    output.writerow("source time_s x y mean_y p05 p95 r_b dx1 dy1 dx4 dy4 dx16 dy16 dx32 dy32".split())
    for label, clip, t, x, y in [
        ("reference", Path(sys.argv[1]), 753.833333, 758, 235),
        ("148", "screenshots/Descent148.mp4", .4, 324, 159),
        ("149", "screenshots/Descent149.mp4", .4, 324, 159),
    ]:
        output.writerow([label, t, x, y, *measure(clip, t, x, y)])
