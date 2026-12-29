"""Compare the motion of small plaster details on the matched stair turn."""
import csv
import subprocess

import numpy as np

from stair_spots import local_mean

SIZE = 40
RADIUS = 16
VERSIONS = ("1411", "1412")


def frames(version):
    raw = subprocess.check_output([
        "ffmpeg", "-v", "error", "-xerror", "-i", f"screenshots/Descent{version}.mp4",
        "-vf", "select=between(n\\,11\\,15)", "-frames:v", "5", "-fps_mode", "passthrough",
        "-an", "-pix_fmt", "rgb24", "-f", "rawvideo", "-",
    ])
    rgb = np.frombuffer(raw, np.uint8).reshape(5, 720, 1280, 3)
    light = rgb @ np.array([.2126, .7152, .0722])
    return np.array([img - local_mean(img, 4) for img in light])


def unit(values):
    axes = (-2, -1)
    residual = values - values.mean(axis=axes, keepdims=True)
    norm = np.sqrt((residual**2).sum(axis=axes, keepdims=True))
    return residual / np.maximum(norm, 1e-9)


def offset(first, second, x, y):
    # Search on the mean of both builds. Apply one displacement to both.
    s, r = SIZE, RADIUS
    template = first[y:y+s, x:x+s]
    search = second[y-r:y+s+r, x-r:x+s+r]
    patches = np.lib.stride_tricks.sliding_window_view(search, (s, s))
    scores = (unit(patches) * unit(template)).sum(axis=(-2, -1))
    j, i = np.unravel_index(scores.argmax(), scores.shape)
    return int(i-r), int(j-r)


def track(a, b):
    shared = (a+b)*.5
    for t in range(4):
        for y in (159, 199):
            for x in range(324, 960, 80):
                dx, dy = offset(shared[t], shared[t+1], x, y)
                row = [11+t, x, y, dx, dy]
                for clip in (a, b):
                    p = clip[t, y:y+SIZE, x:x+SIZE]
                    q = clip[t+1, y+dy:y+dy+SIZE, x+dx:x+dx+SIZE]
                    row.extend([round(float(p.std()), 5), round(float((unit(p)*unit(q)).sum()), 5)])
                yield row


if __name__ == "__main__":
    data = list(track(*(frames(key) for key in VERSIONS)))
    with open("reports/aggregate_motion.csv", "w", newline="") as file:
        out = csv.writer(file, lineterminator="\n")
        out.writerow("frame x y dx dy sd1411 corr1411 sd1412 corr1412".split())
        out.writerows(data)
    print("Median contrast and correlation for each clip", np.median(np.array(data)[:, 5:], axis=0))
    print("Matches at search limit", sum(max(abs(r[3]), abs(r[4])) == RADIUS for r in data))
