"""Compare the stair descent and paired fixed-camera shader runs."""
import csv
from statistics import median

from enamel import compare


def paired_cost(path):
    with open(path, newline='') as stream:
        rows = list(csv.DictReader(stream))
    keys = {(int(r['block']), r['variant'], int(r['sample'])) for r in rows}
    if len(rows) != 50 or keys != {
        (b, v, i) for b in range(5) for v in 'AB' for i in range(5)
    }:
        raise ValueError('Incomplete paired run')
    changes = []
    matched = []
    for block in range(5):
        a, b = [median(float(r['wall_ms']) for r in rows
                       if int(r['block']) == block and r['variant'] == v
                       and int(r['sample']) >= 2) for v in 'AB']
        changes.append(100 * (b / a - 1))
        counters = {(r['primitives'], r['draw_calls']) for r in rows
                    if int(r['block']) == block and int(r['sample']) >= 2}
        if len(counters) == 1:
            matched.append(changes[-1])
        print(block, a, b, round(changes[-1], 2))
    print('paired % min median max', min(changes), median(changes), max(changes))
    print('matched blocks and median %', len(matched), median(matched))


if __name__ == '__main__':
    paired_cost('reports/cost1421.csv')
    compare(('1420', '1421'), 'reports/rail_return_regions.csv', {
        'left_stem': (72, 72, 240, 181, 247, 211),
        'right_stem': (72, 72, 1074, 193, 1081, 220),
        'east_lower': (98, 100, 321, 288, 380, 359),
        'west_lower': (98, 100, 1011, 327, 1070, 398),
    })
