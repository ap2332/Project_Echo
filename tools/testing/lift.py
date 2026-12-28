"""Measure the paint at three distances in the two unscaled freight walks."""
import csv
from pathlib import Path
import subprocess

import numpy as np

from cloud import measure


def samples(i):
    if i < 72:
        return {"hold": (120, 400, 390, 530)}
    if i == 180:
        return {"blue": (570, 310, 836, 415), "shade": (842, 312, 1040, 405)}
    if i == 240:
        return {"jamb": (1160, 465, 1440, 637), "far_blue": (1500, 470, 1770, 620)}
    return {}


def edges(source, version, writer):
    # Use identical rectangles for each pose. The exposure still settles during the hold.
    command = ["ffmpeg", "-v", "error", "-nostdin", "-xerror", "-i", str(source),
               "-vf", r"select=lt(n\,72)+eq(n\,180)+eq(n\,240)", "-frames:v", "74",
               "-fps_mode", "passthrough", "-pix_fmt", "gray", "-f", "rawvideo", "-"]
    previous = None
    with subprocess.Popen(command, stdout=subprocess.PIPE) as ff:
        for frame in [*range(72), 180, 240]:
            raw = ff.stdout.read(1920 * 1080)
            y = np.frombuffer(raw, np.uint8).reshape(1080, 1920)
            for name, (left, top, right, bottom) in samples(frame).items():
                tile = y[top:bottom, left:right].astype(np.float32)
                step = ""
                if 0 < frame < 72:
                    step = round(float(np.abs(tile - previous).mean()), 4)
                previous = tile
                for distance in (1, 4, 12):
                    dx = np.abs(tile[:, distance:] - tile[:, :-distance])
                    dy = np.abs(tile[distance:] - tile[:-distance])
                    writer.writerow([version, frame, name, distance, round(float(dx.mean()), 4),
                                     round(float(dy.mean()), 4), step])
        if ff.stdout.read() or ff.wait():
            raise ValueError("Frame selection failed")


def main():
    clips = {"Grove": "1.3.18", "Lift": "1.3.19"}
    logs = [np.loadtxt(f"reports/{key.lower()}_after.csv", skiprows=1, delimiter=",") for key in clips]
    if any(log.shape != (600, 9) for log in logs) or not np.array_equal(logs[0][:, :7], logs[1][:, :7]):
        raise ValueError("Camera poses or gain do not match")
    with Path("reports/lift_regions.csv").open("w", newline="") as regions, \
            Path("reports/lift_edges.csv").open("w", newline="") as detail:
        rows = csv.writer(regions, lineterminator="\n")
        rows.writerow("version frame seconds gain area mean_y p05_y p95_y mean_r_b sd_r_b pct240 pct250".split())
        metrics = csv.writer(detail, lineterminator="\n")
        metrics.writerow("version frame area distance_px mean_abs_dx mean_abs_dy mean_abs_step".split())
        for log, (key, version) in zip(logs, clips.items()):
            source = Path(f"screenshots/{key}After.mp4")
            measure(source, log, rows, version, samples)
            edges(source, version, metrics)
            print(version, np.percentile(log[:, 7], [50, 95, 99, 100]))


if __name__ == "__main__":
    main()
