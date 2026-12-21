import json
import unittest
from pathlib import Path


class Route23(unittest.TestCase):
    def test_badge_checks_and_river(self):
        plan = json.loads((Path(__file__).parent / "plans/route-23.json").read_text())
        self.assertTrue(plan["surfable"])
        # Autoriser même les arbres et les décors pour majorer les détours possibles.
        def reachable(blocked=None, surf=True):
            seen = set()
            stack = [(16, 90)]
            while stack:
                x, z = stack.pop()
                if not (0 <= x < 32 and 0 <= z < 96) or (x, z) in seen or (x, z) == blocked:
                    continue
                tile = plan["rows"][z][x]
                if tile in ("cliff", "upper_cliff", "cliff_entrance", "fence") or isinstance(tile, dict):
                    continue
                if tile == "water" and not surf:
                    continue
                seen.add((x, z))
                stack.extend(((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1)))
            return seen

        self.assertIn((16, 23), reachable())
        self.assertNotIn((10, 9), reachable())
        self.assertNotIn((16, 23), reachable(surf=False))
        for z in (85, 77, 69, 61, 44, 36, 28):
            with self.subTest(z=z):
                self.assertNotIn((16, 23), reachable((16, z - 1)))

    def test_indigo_pass_is_continuous(self):
        maps = Path(__file__).parent
        route = json.loads((maps / "plans/route-23.json").read_text())
        plateau = json.loads((maps / "plans/plateau-indigo.json").read_text())
        self.assertEqual(route["north"], plateau["zone"])
        for src, dst in ((route, plateau), (plateau, route)):
            self.assertFalse(any(w["to"][0] == dst["zone"] for w in src["warps"]))
        for row in plateau["rows"][-4:] + route["rows"][:5]:
            self.assertEqual(row[20], "path")
        zones = {z["zone"]: z for z in json.loads((maps / "zones.json").read_text())}
        south, north = zones[750], zones[754]
        self.assertEqual(south["matrix"], north["matrix"])
        self.assertEqual(south["origin_x"], north["origin_x"])
        self.assertEqual(south["origin_z"], north["origin_z"] + len(plateau["rows"]))
        self.assertEqual(south["origin_z"], 32)  # Matrice utilisée par route23.lua
