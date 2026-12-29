"""Check both sides of the stair exit at the same height relative to the stripe."""
from enamel import compare


if __name__ == '__main__':
    compare(('1419', '1420'), 'reports/wall_wear_regions.csv', {
        'east_upper': (98, 100, 321, 133, 380, 204),
        'west_upper': (98, 100, 1046, 166, 1105, 237),
        'east_lower': (98, 100, 321, 288, 380, 359),
        'west_lower': (98, 100, 1011, 327, 1070, 398),
        'east_flank': (98, 100, 64, 183, 213, 327),
        'west_flank': (98, 100, 1124, 212, 1273, 356),
    })
