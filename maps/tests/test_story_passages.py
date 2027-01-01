"""Check the published collision grid on foot and with Surf."""
import unittest

from maps.trainer_routes import AROUND, ground


def reachable(zone, start, end, closed):
    # Allow every shore transition, even without the badge. A closed route
    # must stay closed regardless of where the player boards or lands.
    seen, stack = set(closed), [start]
    while stack:
        x, z = stack.pop()
        if (x, z) in seen or not ground(zone, x, z):
            continue
        if (x, z) == end:
            return True
        seen.add((x, z))
        stack.extend((x + dx, z + dz) for dx, dz in AROUND)
    return False


class StoryPassages(unittest.TestCase):
    def check_passage(self, zone, start, end, guards):
        with self.subTest(zone=zone, end=end):
            self.assertTrue(reachable(zone, start, end, []))
            self.assertFalse(reachable(zone, start, end, guards))

    def test_lab_exit(self):
        for x in range(6, 9):
            self.check_passage(433, (7, 10), (x, 12),
                               [(5, 12), (9, 12), (6, 11), (7, 11), (8, 11)])

    def test_tower_stairs(self):
        self.check_passage(503, (23, 13), (5, 13),
                           [(19, 9), (19, 10), (20, 7), (20, 8), (20, 9)])

    def test_three_island_from_ferry(self):
        self.check_passage(812, (121, 78), (120, 62), [(x, 68) for x in range(117, 127)])

    def test_four_island_from_ferry(self):
        bridge = [(x, 42) for x in range(17, 20)]
        self.assertTrue(reachable(813, (18, 49), (22, 41), bridge))
        self.check_passage(813, (18, 49), (22, 41), bridge + [(17, 49), (19, 49)])

    def test_nugget_bridge_from_cerulean(self):
        for z in (67, 54, 51, 48, 45, 42, 38):
            with self.subTest(row=z):
                bridge = [(x, z) for x in range(167, 170)]
                self.assertTrue(reachable(458, (168, 71), (168, 36), bridge))
                self.check_passage(458, (168, 71), (168, 36), bridge + [(171, 64)])

    def test_waterways(self):
        self.check_passage(745, (12, 15), (19, 15),
                           [(x, z) for x in (15, 16) for z in range(4, 28)])
        self.check_passage(746, (16, 19), (16, 10), [(x, 16) for x in range(3, 29)])
        self.check_passage(883, (18, 30), (18, 26), [(x, 28) for x in range(16, 21)])
        self.check_passage(886, (15, 27), (15, 21), [(x, 24) for x in range(14, 17)])
