"""Measure camera-facing surfaces during the second stop before the flash."""
import csv
import sys

from warehouse import sample

# Pixel bounds at 768 x 432. Use two controls outside the gear silhouette.
REGIONS = {
    "sleeve": (212, 357, 268, 390),
    "glove": (299, 314, 319, 330),
    "housing_top": (347, 344, 421, 364),
    "housing_rear": (351, 309, 421, 332),
    "opening": (298, 244, 325, 258),
    "wall": (524, 170, 630, 235),
}


if __name__ == "__main__":
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(["version", "frame", *REGIONS])
    clips = [("1.3.4", "screenshots/Warehouse.mp4"),
             ("1.3.5", "screenshots/Foreground.mp4"),
             ("1.3.6", "screenshots/Cloth.mp4")]
    for version, path in (clips[1:] if "--cloth" in sys.argv else clips[:2]):
        for number, row in enumerate(sample(path, REGIONS, 72), 72):
            writer.writerow([version, number, *row])
