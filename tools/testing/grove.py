"""Compare the south fence in the two matched source recordings."""
import csv
from pathlib import Path
import subprocess

import numpy as np

from alder import compare
from crown import outline


def windows(frame):
    if 360 <= frame < 600:
        return {"grove": (880, 70, 1450, 458)}
    return {}


def skyline(path, version, writer):
    # Include the gaps down to the fence. The fixed lamp and chimney remain.
    cmd = ["ffmpeg", "-v", "error", "-nostdin", "-xerror", "-ss", "6",
           "-i", str(path), "-vf", "crop=570:388:880:70,format=rgb24",
           "-f", "rawvideo", "-"]
    video = np.frombuffer(subprocess.check_output(cmd), np.uint8).reshape(240, 388, 570, 3)
    previous = None
    weights = np.array([.2126, .7152, .0722], dtype=np.float32)
    for i, frame in enumerate(video):
        y = frame @ weights
        change = np.abs(y - previous) if i else None
        previous = y
        for level in (115, 127, 139):
            width, sd, detached = outline(y, level)
            writer.writerow([version, i + 360, level, width, round(float(sd), 4), detached,
                             round(float((y >= level).mean() * 100), 4),
                             round(float(change.mean()), 4) if i else "",
                             round(float(np.percentile(change, 99)), 4) if i else ""])


if __name__ == "__main__":
    clips = {"mark": "1.3.17", "grove": "1.3.18"}
    compare(list(clips), list(clips.values()), windows)
    with Path("reports/grove_outline.csv").open("w", newline="") as output:
        writer = csv.writer(output, lineterminator="\n")
        writer.writerow("version frame threshold occupied_columns skyline_sd_px isolated_area_px bright_pct mean_step p99_step".split())
        for key, version in clips.items():
            skyline(Path(f"screenshots/{key.capitalize()}After.mp4"), version, writer)
