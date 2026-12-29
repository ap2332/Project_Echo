"""Measure changes between captured images and quiet intervals in a release video."""
import csv
from pathlib import Path
import re
import subprocess
import sys

import numpy as np

root = Path(__file__).resolve().parents[2]
clip = Path(sys.argv[1]) if len(sys.argv) > 1 else root / "screenshots/Launch148.mp4"
folder = Path(sys.argv[2]) if len(sys.argv) > 2 else root / "reports/linux148"
folder.mkdir(exist_ok=True, parents=True)
command = ["ffmpeg", "-hide_banner", "-xerror", "-i", str(clip)]
pixels = subprocess.check_output(command + ["-v", "error", "-vf", "scale=320:180",
                                             "-pix_fmt", "gray", "-f", "rawvideo", "-"])
frames = np.frombuffer(pixels, np.uint8).reshape(-1, 180, 320).astype("float32")
if len(frames) != 120:
    raise ValueError("Expected 24 seconds sampled at 5 Hz")
differences = np.abs(frames[1:] - frames[:-1]).mean(axis=(1, 2))
with (folder / "changes.csv").open("w", newline="") as output:
    writer = csv.writer(output, lineterminator="\n")
    writer.writerow(["sample", "time_s", "mean_absolute_change_8bit", "above_1"])
    for i, value in enumerate(differences, 1):
        writer.writerow([i, i / 5, round(float(value), 6), int(value > 1)])
print("Changes above 1", (np.flatnonzero(differences > 1) + 1) / 5)
log = subprocess.run(command + ["-vn", "-af", "silencedetect=n=-60dB:d=0.15",
                                "-f", "null", "-"], stderr=subprocess.PIPE,
                     check=True, text=True).stderr
times = re.findall(r"silence_(?:start|end|duration): ([\d.]+)", log)
if len(times) % 3:
    raise ValueError("Unexpected silence log")
with (folder / "quiet.csv").open("w", newline="") as output:
    writer = csv.writer(output, lineterminator="\n")
    writer.writerow(["start_s", "end_s", "duration_s"])
    writer.writerows(zip(times[::3], times[1::3], times[2::3]))
print("Quiet intervals", len(times) // 3, "seconds", sum(map(float, times[2::3])))
