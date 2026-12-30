"""Measure reception light during the descent. Coordinates refer to 1280 x 720."""
import numpy as np

from enamel import compare


def timing(version):
    prefix = f'reports/descent{version}'
    frames = np.loadtxt(prefix + '.csv', delimiter=',', skiprows=1)
    phases = np.genfromtxt(prefix + '.phases.csv', delimiter=',', skip_header=1)
    if phases.shape != (180, 5) or not np.array_equal(phases[:, 0], frames[:, 0]):
        raise ValueError('Missing phase data')
    if phases[0, 1] != 0 or not np.isnan(phases[0, 2:]).all():
        raise ValueError('Unexpected startup draw')
    times = phases[1:, 2:] * .001
    if not np.all(phases[1:, 1] == 1) or not np.all(times >= 0):
        raise ValueError('Missing draw or negative time')
    if not np.allclose(times.sum(axis=1), frames[1:, -1], atol=.0001, rtol=0):
        raise ValueError('Intervals do not sum to the frame time')
    print(version, 'median ms by phase', np.median(times, axis=0))
    print('Lobby 118–159 ms', np.percentile(frames[118:160, -1], [50, 95, 100]))
    print('Frames over 10 s', phases[frames[:, -1] > 10000])
    print('Gain 0/72/132/179', frames[[0, 72, 132, 179], 9])
    return np.loadtxt(prefix + '.trace.csv', delimiter=',', skiprows=1)


if __name__ == '__main__':
    versions = ('1424', '1425')
    compare(versions, 'reports/lobby_light_regions.csv', {
        'landing_control': (40, 44, 310, 478, 584, 644),
        'door_glass': (132, 132, 510, 64, 622, 128),
        'apron_return': (132, 132, 466, 163, 646, 193),
        'sky_return': (132, 132, 452, 212, 666, 264),
        'near_slab': (132, 132, 448, 309, 684, 390),
        'side_window': (132, 132, 659, 141, 710, 159),
        'lobby_floor': (130, 134, 450, 164, 694, 304),
        'right_wall': (130, 134, 791, 176, 945, 251),
    })
    old, new = map(timing, versions)
    print('Trace differences by column', np.count_nonzero(old != new, axis=0))
