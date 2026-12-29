"""Repeat the fixed stair measurements and check directional texture contrast."""
import argparse
import csv
import sys

import numpy as np

from plaster import compare
from wall_scales import measure


def surfaces(reference):
    rows = csv.writer(sys.stdout, lineterminator="\n")
    rows.writerow("source time_s x y mean_y p05 p95 r_b dx1 dy1 dx4 dy4 dx16 dy16 dx32 dy32".split())
    t = 753.833333
    rows.writerow(["reference", t, 758, 235, *measure(reference, t, 758, 235)])
    for version in ("149", "1410"):
        for frame in range(11, 16):
            t = frame / 30
            for x, y in ((324, 159), (548, 159), (772, 159)):
                values = measure(f"screenshots/Descent{version}.mp4", t, x, y)
                if not np.all(np.isfinite(values)):
                    raise ValueError("Invalid crop")
                rows.writerow([version, round(t, 6), x, y, *values])


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--reference", help="Path to the private reference video")
    args = parser.parse_args()
    if args.reference:
        surfaces(args.reference)
    else:
        compare("reports/mineral_regions.csv", ("149", "1410"))
