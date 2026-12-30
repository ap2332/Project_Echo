"""Compare texture gradients around the two pier bases and the clear path."""
import numpy as np

from enamel import compare


if __name__ == '__main__':
    versions = ('1422', '1423')
    compare(versions, 'reports/fallen_plaster_regions.csv', {
        'west_pile': (123, 123, 845, 429, 974, 488),
        'east_pile': (123, 123, 247, 456, 407, 502),
        'trail': (123, 123, 725, 329, 843, 426),
        'center': (123, 123, 478, 429, 636, 501),
        'west_approach': (112, 130, 775, 356, 1056, 492),
    })
    for version in versions:
        times = np.loadtxt(f'reports/descent{version}.csv', delimiter=',', skiprows=1)
        trace = np.loadtxt(f'reports/descent{version}.trace.csv', delimiter=',', skiprows=1)
        print(version, 'stalls', np.where(times[:, -1] > 10000)[0])
        print('frame 123', times[123], trace[123])
        for start, end in [(2, 33), (47, 111), (112, 130)]:
            region = slice(start, end+1)
            print(start, end, np.percentile(times[region, -1], [50, 95, 100]),
                  np.median(trace[region, 2:4], axis=0))
