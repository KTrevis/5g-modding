import json
import unittest
from pathlib import Path


class Route23(unittest.TestCase):
    def test_badge_checks_and_river(self):
        plan = json.loads((Path(__file__).parents[1] / "plans/route-23.json").read_text())
        self.assertTrue(plan["surfable"])
        rows = plan["rows"]
        obstacles = set()
        water = set()
        for z, row in enumerate(rows):
            for x, tile in enumerate(row):
                terrain = tile["terrain"] if isinstance(tile, dict) else tile
                if terrain == "water":
                    water.add((x, z))
                elif terrain == "tree":
                    obstacles.update((x + dx, z + dz) for dx in range(2) for dz in range(2))
                elif terrain not in ("path", "grass", "tall_grass", "flowers"):
                    obstacles.add((x, z))
        for prop in plan["props"]:
            x, z, w, h = prop["bounds"]
            obstacles.update((x + dx, z + dz) for dx in range(w) for dz in range(h))

        gates = [(18, 150), (11, 141), (17, 124), (18, 113), (12, 95), (17, 62), (9, 36)]
        obstacles.update((x - 2, z + 1) for x, z in gates)

        def reachable(start, blocked=()):
            seen, stack = set(), [start]
            while stack:
                x, z = stack.pop()
                if not (0 <= x < len(rows[0]) and 0 <= z < len(rows)):
                    continue
                if (x, z) in seen or (x, z) in obstacles or (x, z) in blocked:
                    continue
                seen.add((x, z))
                stack.extend(((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1)))
            return seen

        start = (12, 154)
        entrance = (9, 31)
        exit_tile = (22, 31)
        self.assertIn(entrance, reachable(start))
        self.assertNotIn(exit_tile, reachable(start))
        self.assertIn((20, 0), reachable(exit_tile))
        self.assertNotIn(entrance, reachable(start, water))
        for x, z in gates:
            with self.subTest(z=z):
                span = {(x + dx, z) for dx in (-1, 0, 1)}
                self.assertTrue(span <= reachable(start))
                self.assertNotIn(entrance, reachable(start, span))
                if z in (113, 95):
                    self.assertTrue(span <= water)

    def test_indigo_pass_is_continuous(self):
        maps = Path(__file__).parents[1]
        route = json.loads((maps / "plans/route-23.json").read_text())
        plateau = json.loads((maps / "plans/indigo-plateau.json").read_text())
        self.assertEqual(route["north"], plateau["zone"])
        for src, dst in ((route, plateau), (plateau, route)):
            self.assertFalse(any(w["to"][0] == dst["zone"] for w in src["warps"]))
        for row in plateau["rows"][-4:] + route["rows"][:5]:
            self.assertIn(row[20], ("path", "stairs"))
        zones = {z["zone"]: z for z in json.loads((maps / "zones.json").read_text())}
        south, north = zones[750], zones[754]
        self.assertEqual(south["matrix"], north["matrix"])
        self.assertEqual(south["origin_x"], north["origin_x"])
        self.assertEqual(south["origin_z"], north["origin_z"] + len(plateau["rows"]))
        self.assertEqual(south["origin_z"], 32)  # Matrix used by route23.lua
