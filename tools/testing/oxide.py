"""Measure the lintel and a lobby control during the matched descent."""
import csv
from pathlib import Path

import numpy as np

from descent import measure


def compare(versions, output):
    regions = {
        'lintel': (81, 87, 460, 185, 760, 226),
        'left_pier': (81, 87, 320, 202, 398, 350),
        'hall_floor': (81, 87, 500, 290, 680, 415),
        'left_cover': (99, 99, 358, 56, 410, 103),
        'right_cover': (99, 99, 1028, 84, 1073, 126),
        'left_drop': (99, 99, 392, 143, 407, 226),
        'clip': (99, 99, 316, 57, 331, 99),
    }
    with Path(output).open('w', newline='') as file:
        writer = csv.writer(file, lineterminator='\n')
        writer.writerow('build frame area gain mean_y p05_y p95_y mean_r_b diff_x diff_y'.split())
        before, after = [measure(key, writer, regions) for key in versions]
    if not np.array_equal(before[:, :-1], after[:, :-1]):
        raise ValueError('Different motion or exposure')
    for log in (before, after):
        for first, last in [(34, 162), (60, 119)]:
            print(first, last, np.percentile(log[first:last+1, -1], [50, 95, 100]))
    print('Gain at the exit', after[81:88, 9])
    return before, after


if __name__ == '__main__':
    compare(('1416', '1417'), 'reports/oxide_regions.csv')
