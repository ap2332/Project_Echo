"""Measure the game mix and encoded demo with FFmpeg and NumPy."""
import subprocess
import sys
import numpy as np


def peak(samples):
    return round(20 * np.log10(max(float(np.max(np.abs(samples))), 1e-10)), 2)


def decode(path, rate):
    raw = subprocess.check_output([
        "ffmpeg", "-v", "error", "-xerror", "-i", path, "-vn", "-ac", "2",
        "-ar", str(rate), "-f", "f32le", "-"
    ])
    return np.frombuffer(raw, dtype="<f4").reshape(-1, 2)


for path in sys.argv[1:]:
    audio = decode(path, 48000)
    over = decode(path, 192000)
    print(path, len(audio) / 48000, "seconds")
    print("sample peak dBFS", peak(audio), "4x estimate dBTP", peak(over),
          "samples at full scale", np.sum(np.abs(audio) >= 32767 / 32768))
    for i in range(3):
        part = audio[i * 144000:(i + 1) * 144000]
        print(i, "peak dBFS", peak(part), "RMS dBFS", peak(np.sqrt(np.mean(part**2))),
              "peak time", round(i * 3 + np.argmax(np.abs(part)) / 96000, 3))
    if peak(over) >= 0 or peak(audio) < -45:
        raise ValueError("Check mix level")
