"""Compare the two 30 fps movement logs. Run from the project root."""
import argparse
import numpy as np

parser = argparse.ArgumentParser()
parser.add_argument("--shoulder", action="store_true", help="Compare the 1.4.1 and 1.4.6 captures")
shoulder = parser.parse_args().shoulder
files = ('carry_after', 'shoulder_after') if shoulder else ('carry_before', 'carry_after')
labels = ('1.4.1', '1.4.6') if shoulder else ('1.4.0', '1.4.1')
old, new = [np.loadtxt('reports/' + key + '.csv', skiprows=1, delimiter=',') for key in files]
if old.shape != (300, 12) or new.shape != old.shape:
    raise ValueError('Expected two full recordings')
if not np.array_equal(old[:, :6], new[:, :6]):
    raise ValueError('Different movement or input')
for label, log in zip(labels, (old, new)):
    print(label, 'wall time p50, p95, max', np.percentile(log[1:, -1], [50, 95, 100]))
    for view in np.split(log, 2):
        if view[-1, 10] != 1:
            raise ValueError('Missing ring response')
        for key, a, b in [('pan', 7, 35), ('return', 35, 56), ('walk', 60, 105),
                          ('stop', 106, 118), ('settled', 126, 134)]:
            angles = view[a:b, 6:8]
            print(int(view[0, 0]), key, 'max abs roll, pitch range',
                  abs(angles[:, 0]).max(), np.ptp(angles[:, 1]).round(5))
    print('contacts', log[np.diff(log[:, 10], prepend=0) > 0, 0])
print('max gain change', abs(old[:, 9] - new[:, 9]).max())
