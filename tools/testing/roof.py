"""Measure projected light and shadow in the matched 10-second walk."""
from alder import compare


def floor_samples(frame):
    # Average paired areas while the camera holds. Use distinct samples
    # during the turn because the same pixel then covers different surfaces.
    if frame < 60:
        return {"sun": (1140, 830, 1270, 906),
                "steel": (1140, 957, 1270, 992)}
    if frame == 120:
        return {"turn_sun": (1160, 790, 1290, 850),
                "turn_steel": (1160, 897, 1290, 920)}
    if frame == 180:
        return {"shade": (628, 760, 758, 945)}
    if 210 <= frame < 300:
        areas = {"approach": (510, 780, 740, 920)}
        if frame == 240:
            areas.update(door_light=(515, 794, 645, 844),
                         door_shadow=(515, 890, 645, 926))
        return areas
    return {}


if __name__ == "__main__":
    compare(("relief", "roof"), ("1.3.11", "1.3.12"), floor_samples)
