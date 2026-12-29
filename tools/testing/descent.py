"""Measure the matched stair descent videos. Requires FFmpeg and NumPy."""
import csv
from pathlib import Path
import subprocess

import numpy as np


def measure(version, out, regions=None):
    log = np.loadtxt(f'reports/descent{version}.csv', delimiter=',', skiprows=1)
    if log.shape != (180, 11) or not np.array_equal(log[:, 0], np.arange(180)):
        raise ValueError('Incomplete movement data')
    print(version, 'wall ms, p50 p95 max', np.percentile(log[1:, -1], [50, 95, 100]))
    print('exposure', log[:, 9].min(), log[:, 9].max())
    regions = regions or {
        'top_steps': (40, 54, 310, 478, 584, 644),
        'left_wall': (70, 81, 42, 346, 196, 460),
        'lower_hall': (70, 81, 450, 306, 699, 425),
    }
    values = {area: [] for area in regions}
    command = ['ffmpeg', '-v', 'error', '-xerror', '-i', f'screenshots/Descent{version}.mp4',
               '-an', '-pix_fmt', 'rgb24', '-f', 'rawvideo', '-']
    with subprocess.Popen(command, stdout=subprocess.PIPE) as proc:
        for i in range(180):
            frame = np.frombuffer(proc.stdout.read(720*1280*3), dtype=np.uint8).reshape(720, 1280, 3)
            for area, (first, last, x, y, right, bottom) in regions.items():
                if not first <= i <= last:
                    continue
                r, g, b = frame[y:bottom, x:right].astype(np.float32).transpose(2, 0, 1)
                light = .2126*r+.7152*g+.0722*b
                row = [light.mean(), *np.percentile(light, [5, 95]), (r-b).mean(),
                       np.abs(np.diff(light, axis=1)).mean(), np.abs(np.diff(light, axis=0)).mean()]
                values[area].append(row)
                out.writerow([version, i, area, log[i, 9], *np.round(row, 4)])
        if proc.stdout.read(1) or proc.wait():
            raise ValueError('Unexpected frame count or decode failure')
    for area, rows in values.items():
        print(version, area, np.mean(rows, axis=0).round(3))
    return log


if __name__ == '__main__':
    with Path('reports/descent_regions.csv').open('w', newline='') as file:
        writer = csv.writer(file, lineterminator='\n')
        writer.writerow('build frame area gain mean_y p05_y p95_y mean_r_b diff_x diff_y'.split())
        before, after = [measure(key, writer) for key in ('146', '147')]
        if not np.array_equal(before[:, :-1], after[:, :-1]):
            raise ValueError('Different motion or exposure')
