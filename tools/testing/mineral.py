"""Repeat the fixed stair measurements and check directional texture contrast."""
import argparse
import csv
import sys

import numpy as np

from plaster import compare
from wall_scales import measure


def surfaces(reference, versions):
    rows = csv.writer(sys.stdout, lineterminator="\n")
    rows.writerow("source time_s x y mean_y p05 p95 r_b dx1 dy1 dx4 dy4 dx16 dy16 dx32 dy32".split())
    t = 753.833333
    rows.writerow(["reference", t, 758, 235, *measure(reference, t, 758, 235)])
    for version in versions:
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
    parser.add_argument("--pair", nargs=2, default=["149", "1410"],
                        help="Two recording IDs in chronological order")
    args = parser.parse_args()
    pair = tuple(args.pair)
    names = {("149", "1410"): "mineral", ("1410", "1411"): "seepage",
             ("1411", "1412"): "aggregate", ("1412", "1413"): "mortar",
             ("1413", "1414"): "lime", ("1414", "1415"): "flake"}
    if pair not in names:
        parser.error("No registered measurement set for this pair")
    if args.reference:
        surfaces(args.reference, pair)
    else:
        compare(f"reports/{names[pair]}_regions.csv", pair)
