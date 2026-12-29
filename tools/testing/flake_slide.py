"""Compare the two still endpoints of the lateral plaster inspection."""
import csv
import subprocess
import sys
from pathlib import Path

import numpy as np


def read_tail(movie):
    data = subprocess.check_output([
        "ffmpeg", "-v", "error", "-xerror", "-i", str(movie), "-an",
        "-vf", "trim=start_frame=180,format=gray", "-fps_mode", "passthrough", "-pix_fmt", "gray", "-f", "rawvideo", "-"
    ])
    return np.frombuffer(data, np.uint8).reshape(-1, 720, 1280).astype(np.int16)


def stats(frames, off, on):
    # Absolute luma changes isolate the strip from the stationary background.
    diff = np.abs(frames[on] - frames[off])
    mask = diff >= 10
    y, x = np.nonzero(mask)
    if not x.size:
        raise ValueError("No change detected")
    return [off + 180, on + 180, int(mask.sum()), float(diff[mask].mean()),
            int(x.min()), int(y.min()), int(x.max()), int(y.max())]


if __name__ == "__main__":
    frames = read_tail(Path(sys.argv[1]))
    if len(sys.argv) == 2:
        for i, frame in enumerate(frames[1:], 1):
            delta = np.abs(frame-frames[i-1])
            print(180+i, round(float(delta.mean()), 3), int((delta >= 10).sum()))
    else:
        with open("reports/flake_slide.csv", "w", newline="") as file:
            writer = csv.writer(file, lineterminator="\n")
            writer.writerow("off_frame on_frame pixels_ge_10 mean_change min_x min_y max_x max_y".split())
            for pair in sys.argv[2:]:
                off, on = map(int, pair.split(","))
                writer.writerow(stats(frames, off-180, on-180))
