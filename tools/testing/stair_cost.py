"""Summarize the synchronized measurements in reports/stair_cost/raw.csv."""
import csv
from pathlib import Path
from statistics import median

path = Path(__file__).resolve().parents[2] / "reports" / "stair_cost" / "raw.csv"
with path.open(encoding="utf-8") as source:
    rows = list(csv.DictReader(source))

orders = ("DCBA", "ABDC", "BCAD", "CDBA", "DACB")
keys = [(b, v, i) for b, order in enumerate(orders) for v in order for i in range(5)]
if [(int(r["block"]), r["variant"], int(r["sample"])) for r in rows] != keys:
    raise ValueError("Unexpected run order or missing samples")
times = dict(zip(keys, (float(row["wall_ms"]) for row in rows)))

# Ignore the first pass and the first frame after each switch.
blocks = range(1, 5)
variants = "ABCD"
samples = range(1, 5)
for v in variants:
    group = [times[b, v, i] for b in blocks for i in samples]
    counts = {(r["primitives"], r["draw_calls"]) for r in rows
              if r["variant"] == v and r["block"] != "0" and r["sample"] != "0"}
    print(v, "median ms", round(median(group), 2), "primitives and draws", sorted(counts))
med = {(b, v): median(times[b, v, i] for i in samples) for b in blocks for v in variants}
for b in blocks:
    print("block", b, [round(med[b, v], 2) for v in variants])
for a, z in ("AB", "BC", "CD", "AD"):
    relative = [100 * (med[b, z] / med[b, a] - 1) for b in blocks]
    print(a, z, "paired change (%)", [round(x, 2) for x in relative],
          "median", round(median(relative), 2))
    print("  blocks 2–4 only", round(median(relative[1:]), 2))

# Check whether the original timing difference persists beyond the steps.
logs = []
for version in ("146", "147"):
    with (path.parents[1] / f"descent{version}.csv").open(encoding="utf-8") as source:
        logs.append(list(csv.DictReader(source)))
for start, stop in ((34, 80), (80, 120), (120, 135), (135, 163), (163, 180)):
    old, new = [median(float(row["wall_ms"]) for row in log[start:stop]) for log in logs]
    print(start, stop - 1, round(old, 2), round(new, 2), round(100 * (new / old - 1), 2))
