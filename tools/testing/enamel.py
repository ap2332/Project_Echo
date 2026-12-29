"""Compare screen-space regions in two matched descents at 720p."""
import csv
from pathlib import Path

import numpy as np

from descent import measure


def compare(versions, output, extra=None):
    regions = {
        'west_wall': (70, 74, 903, 380, 995, 430),
        'east_wall': (70, 74, 160, 379, 239, 448),
        'east_pier': (70, 74, 297, 303, 382, 423),
        'lobby_control': (70, 74, 467, 324, 630, 430),
        'post': (72, 72, 220, 30, 249, 154),
        'handrail': (72, 72, 817, 437, 948, 482),
    }
    regions.update(extra or {})
    with Path(output).open('w', newline='') as stream:
        writer = csv.writer(stream, lineterminator='\n')
        writer.writerow('build frame area gain mean_y p05_y p95_y mean_r_b diff_x diff_y'.split())
        before, after = [measure(v, writer, regions) for v in versions]
    if not np.array_equal(before[:, :-1], after[:, :-1]):
        raise ValueError('Different motion or exposure')
    for key, log in zip(versions, (before, after)):
        counts = np.loadtxt(f'reports/descent{key}.trace.csv', delimiter=',', skiprows=1)
        if not np.array_equal(counts[:, 0], log[:, 0]) or not np.all(counts[:, 1] == 1):
            raise ValueError('Visibility or trace mismatch')
        print(key, 'frame 46 ms', log[46, -1], 'counters', counts[46, 2:])
        print(key, 'motion ms', np.percentile(log[34:163, -1], [50, 95, 100]))
    print('gain', after[70:75, 9])


if __name__ == '__main__':
    compare(('1418', '1419'), 'reports/enamel_regions.csv')
