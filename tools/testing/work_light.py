"""Measure the work light, its reflection on the paint and unlit controls."""
from pathlib import Path
import subprocess

import numpy as np

from enamel import compare


def highlights(version):
    # Frame 72, with an inclusive 250 threshold in decoded RGB luma.
    frame = subprocess.check_output([
        'ffmpeg', '-v', 'error', '-ss', '2.4', '-i', f'screenshots/Descent{version}.mp4',
        '-frames:v', '1', '-pix_fmt', 'rgb24', '-f', 'rawvideo', '-'])
    y = np.frombuffer(frame, np.uint8).reshape(720, 1280, 3) @ [.2126, .7152, .0722]
    for area in (y, y[448:502, 37:108], y[508:537, 51:120]):
        print(version, 'Y >= 250', (area >= 250).sum(), '/', area.size)
    elapsed = np.loadtxt(Path('reports') / f'descent{version}.csv', delimiter=',', skiprows=1)[:, -1]
    print('light in view', np.percentile(elapsed[56:81], [50, 95, 100]))
    print('stalls', np.where(elapsed > 10000)[0])


if __name__ == '__main__':
    versions = ('1421', '1422')
    compare(versions, 'reports/work_light_regions.csv', {
        'lamp': (72, 72, 37, 448, 108, 502),
        'warm_paint': (72, 72, 51, 508, 120, 537),
        'below_rail': (72, 72, 72, 588, 110, 625),
        'early_pool': (66, 66, 139, 465, 174, 488),
    })
    for build in versions:
        highlights(build)
