import json
import unittest
from pathlib import Path


class VictoryRoad(unittest.TestCase):
    def setUp(self):
        plans = Path(__file__).parent / "plans"
        self.floors = {}
        for name in ("route-23", "route-victoire-rdc", "route-victoire-1", "route-victoire-2"):
            plan = json.loads((plans / (name + ".json")).read_text())
            self.floors[plan["zone"]] = plan

    def test_return_warps(self):
        for zone in (751, 752, 753):
            for i, warp in enumerate(self.floors[zone]["warps"]):
                target, index = warp["to"]
                self.assertEqual(self.floors[target]["warps"][index]["to"], [zone, i])

    def test_plates(self):
        # Inclure les dresseurs, les objets et le puits dans les collisions.
        obstacles = {
            751: {(13, 16), (17, 7), (5, 6), (25, 17)},
            752: {(11, 18), (6, 11), (13, 5), (27, 9), (23, 23), (23, 5),
                  (12, 24), (5, 6), (20, 10), (27, 24)},
            753: {(12, 22), (7, 8), (19, 12), (24, 21), (5, 23), (25, 24), (22, 14)},
        }

        def walk(zone, start, blocked):
            seen, stack = set(), [start]
            while stack:
                x, z = stack.pop()
                if (x, z) in seen or (x, z) in blocked:
                    continue
                if self.floors[zone]["rows"][z][x] in ("cave_wall", "cave_rock", "cave_rim"):
                    continue
                seen.add((x, z))
                stack.extend(((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1)))
            return seen

        for zone, start, gate, push, goal in (
            (751, (8, 27), (14, 14), (8, 18), (24, 6)),
            (752, (6, 25), (8, 14), (8, 19), (15, 6)),
            (753, (6, 10), (15, 10), (10, 8), (22, 12)),
            (752, (26, 11), (24, 20), (22, 14), (25, 27)),
        ):
            with self.subTest(zone=zone, gate=gate):
                x, z = push
                self.assertEqual(self.floors[zone]["rows"][z + 2][x], "km010_067")
                self.assertNotIn(goal, walk(zone, start, {gate}))
                self.assertIn(push, walk(zone, start, obstacles[zone] | {gate, (x, z + 1)}))
                reached = walk(zone, start, obstacles[zone] | {(x, z + 2)})
                self.assertIn(goal, reached)
                if zone == 752 and gate == (24, 20):
                    self.assertIn((22, 5), reached)
                    self.assertNotIn((6, 25), reached)
                if zone == 753:
                    self.assertIn((26, 11), reached)
