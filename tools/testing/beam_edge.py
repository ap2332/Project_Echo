"""Compare the broken beam and check all timed draw intervals."""
import numpy as np

from enamel import compare


if __name__ == '__main__':
    compare(('1423', '1424'), 'reports/beam_edge_regions.csv', {
        'west_break': (84, 84, 694, 177, 814, 196),
        'west_corner': (84, 84, 955, 226, 1002, 257),
        'upper_face': (84, 84, 495, 133, 591, 155),
        'lobby': (84, 84, 490, 280, 678, 353),
        'opening': (81, 87, 655, 148, 869, 218),
    })
    phases = np.genfromtxt('reports/descent1424.phases.csv', delimiter=',', skip_header=1)
    elapsed = np.loadtxt('reports/descent1424.csv', delimiter=',', skiprows=1)
    if phases.shape != (180, 5) or not np.array_equal(phases[:, 0], elapsed[:, 0]):
        raise ValueError('Incomplete phase log')
    if phases[0, 1] != 0 or not np.isnan(phases[0, 2:]).all():
        raise ValueError('Frame zero must have no draw')
    times = phases[1:, 2:] / 1000
    if not np.all(phases[1:, 1] == 1) or not np.all(times >= 0):
        raise ValueError('Missing or overlapping draw')
    if not np.allclose(times.sum(axis=1), elapsed[1:, -1], atol=.0001, rtol=0):
        raise ValueError('Phase times do not match the wall clock')
    print('Median phases in ms', np.median(times, axis=0))
    print('Intervals >10s', phases[elapsed[:, -1] > 10000])
    for v in ('1423','1424'):
        trace = np.loadtxt(f'reports/descent{v}.trace.csv', delimiter=',', skiprows=1)
        print(v, '84', trace[84])
