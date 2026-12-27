"""Compare the two fixed camera takes. Run from the repository root."""
import csv
import statistics
import subprocess
import sys

# Half-open rectangles at 768 x 432, between the end of the turn and the first shot.
REGIONS = {
    "rack_foot": (328, 285, 388, 295),
    "under_beam": (398, 289, 425, 294),
    "sun_patch": (201, 312, 248, 320),
    "open_floor": (496, 275, 588, 298),
    "cartons": (361, 241, 390, 268),
    "window": (586, 108, 648, 124),
    "back_wall": (147, 164, 265, 222),
}


def sample(path, regions=REGIONS, start=26):
    raw = subprocess.check_output([
        "ffmpeg", "-v", "error", "-i", path, "-vf",
        f"trim=start_frame={start}:end_frame={start + 4},scale=768:432:flags=area:out_range=full,format=gray",
        "-f", "rawvideo", "-"
    ])
    size = 768 * 432
    if len(raw) != 4 * size:
        raise ValueError(f"Expected four frames in {path}")
    for i in range(4):
        frame = raw[i * size:(i + 1) * size]
        yield [statistics.median(b"".join(frame[y * 768 + x0:y * 768 + x1]
                                         for y in range(y0, y1)))
               for x0, y0, x1, y1 in regions.values()]


if __name__ == "__main__":
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(["version", "frame", *REGIONS])
    for version, path in [("1.3.3", "screenshots/Mount.mp4"),
                          ("1.3.4", "screenshots/Warehouse.mp4")]:
        for number, row in enumerate(sample(path), 26):
            writer.writerow([version, number, *row])
