"""Measure decoded stereo quiet intervals. Requires FFmpeg and NumPy."""
import csv
from pathlib import Path
import subprocess
import sys

import numpy as np


def intervals(clip):
    audio = subprocess.check_output([
        "ffmpeg", "-v", "error", "-xerror", "-i", str(clip), "-vn", "-ar", "48000",
        "-ac", "2", "-f", "f32le", "-",
    ])
    stereo = np.frombuffer(audio, "<f4").reshape(-1, 2)
    if len(stereo) < 24 * 48000 or not np.isfinite(stereo).all():
        raise ValueError(f"Invalid or incomplete stream in {clip}")
    # AAC may contain padding. Limit each measurement to 24 seconds.
    quiet = np.max(np.abs(stereo[:24*48000]), axis=1) < 10 ** (-60 / 20)
    boundaries = np.flatnonzero(np.diff(np.r_[False, quiet, False]))
    return [(int(a), int(b)) for a, b in boundaries.reshape(-1, 2) if b-a >= 1920]


if __name__ == "__main__":
    if len(sys.argv) < 2:
        raise SystemExit("Provide one or more 24-second captures")
    output = csv.writer(sys.stdout, lineterminator="\n")
    output.writerow(["file", "first_sample", "end_exclusive", "start_s", "duration_ms", "at_least_150_ms"])
    for path in map(Path, sys.argv[1:]):
        spans = intervals(path)
        for start, stop in spans:
            output.writerow([path.name, start, stop, round(start / 48000, 6),
                             round((stop-start) / 48, 3), int(stop-start >= 7200)])
        print(path.name, len(spans), "intervals,", sum(b-a for a, b in spans)/48000,
              "s,", sum(b-a >= 7200 for a, b in spans), "at least 150 ms", file=sys.stderr)
