import json
import unittest
from pathlib import Path


class Route2(unittest.TestCase):
    def test_forest_and_cut_shortcuts(self):
        plan = json.loads((Path(__file__).parents[1] / "plans/route-2.json").read_text())
        rows = plan["rows"]
        blocked = set()

        def obstacle(x, z, width, height):
            blocked.update((x + i, z + j) for i in range(width) for j in range(height))

        for z, row in enumerate(rows):
            for x, tile in enumerate(row):
                if tile == "tree":
                    obstacle(x, z, 2, 2)
                elif tile in ("fence", "blocked"):
                    blocked.add((x, z))
        for prop in plan["props"]:
            obstacle(*prop["bounds"])

        north, middle, grass, south = (14, 30), (21, 42), (16, 77), (16, 85)
        trees = {north, middle, grass, south}
        for x, z in trees:
            self.assertEqual(rows[z][x], "grass")

        def reach(start, *cut, walk=False):
            seen = set()
            stack = [start]
            walls = blocked | trees.difference(cut)
            while stack:
                x, z = stack.pop()
                if not (0 <= z < len(rows) and 0 <= x < len(rows[z])):
                    continue
                if (x, z) in seen or (x, z) in walls:
                    continue
                # Overestimate possible bypasses, but prove access on foot
                # without even needing to jump a ledge or cross the cave.
                if walk and rows[z][x] not in ("path", "grass", "flowers", "tall_grass"):
                    continue
                seen.add((x, z))
                stack.extend(((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1)))
            return seen

        town, city, cave = tuple(plan["spawn"]), (12, 0), (19, 28)
        self.assertIn((8, 68), reach(town, walk=True))
        self.assertIn((7, 28), reach(city, walk=True))
        self.assertNotIn(cave, reach(city))
        self.assertNotIn((21, 43), reach(cave))
        self.assertNotIn((21, 43), reach(town))
        self.assertNotIn(city, reach(town, middle, north))
        self.assertNotIn(city, reach(town, grass, south, middle))
        self.assertNotIn(city, reach(town, grass, south, north))
        for opening in (grass, south):
            path = reach(town, opening, middle, north, walk=True)
            self.assertIn(city, path)
            self.assertIn(cave, path)
            self.assertIn((18, 40), path)
