"""Check the matching service-mesh runs and their renderer counters."""
import numpy as np

from oxide import compare


def trace(name, route, delayed, frames=72):
    path = 'reports/' + name
    data = np.loadtxt(path + '.csv', delimiter=',', skiprows=1)
    counters = np.loadtxt(path + '.trace.csv', delimiter=',', skiprows=1)
    if data.shape != (frames, 11) or counters.shape != (frames, 8):
        raise ValueError(name + ': incomplete trace')
    if not np.array_equal(data[:, :-1], route[:frames, :-1]):
        raise ValueError(name + ': motion or gain mismatch')
    requested = np.ones(frames)
    if delayed:
        requested[:52] = 0
        requested[58:64] = 0
    if not np.array_equal(counters[:, 0], data[:, 0]) or not np.array_equal(counters[:, 1], requested):
        raise ValueError(name + ': visibility or frame mismatch')
    delta = np.diff(counters[:, 4:], axis=0, prepend=counters[:1, 4:])
    print(name, 'frame, ms, pipeline deltas (mesh surface draw specialization)')
    for i in range(40, 71):
        if delta[i].any() or i in (46, 52, 58, 64) or data[i, -1] > 5000:
            print(i, data[i, -1], delta[i].astype(int))


if __name__ == '__main__':
    before, after = compare(('1417', '1418'), 'reports/return_regions.csv')
    trace('delay1417', before, True)
    trace('descent1418', after, False, 180)
    trace('delay1418', after, True)
    trace('repeat1418', after, False)
