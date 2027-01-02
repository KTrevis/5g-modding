import json
import tempfile
import unittest
from pathlib import Path

from maps import audit_people


class CenterCheckpoints(unittest.TestCase):
    def test_all_centers_return_to_their_own_town(self):
        maps = Path(__file__).parents[1]
        mod = maps.parent / "mods/kanto"
        manifest = json.loads((mod / "eidos_mod.json").read_text())
        self.assertIn("kanto_centers centers.txt", manifest["tables"])
        entries = {}
        for line in (mod / "centers.txt").read_text().splitlines():
            if line and not line.startswith("#"):
                zone, town = map(int, line.split("="))
                self.assertNotIn(zone, entries)
                entries[zone] = town
        home = json.loads((maps / "plans/player-house.json").read_text())
        self.assertEqual(entries.pop(0), home["zone"])
        self.assertEqual(entries.pop(-1), home["warps"][0]["to"][0])
        x, z = home["npcs"][0]["at"]
        self.assertEqual((entries.pop(-2), entries.pop(-3)), (x + 1, z))
        self.assertNotIn(home["zone"], entries)
        expected = {}
        for path in (maps / "plans").glob("*.json"):
            plan = json.loads(path.read_text())
            if plan.get("pokemon_center"):
                exits = [w for w in plan["warps"] if w["kind"] == "exit"]
                self.assertEqual(len(exits), 1, path)
                expected[plan["zone"]] = exits[0]["to"][0]
        self.assertEqual(entries, expected)

    def test_center_walls_block_the_full_building(self):
        maps = Path(__file__).parents[1]
        zones = {z["zone"]: z for z in json.loads((maps / "zones.json").read_text())}
        centers = 0
        for path in sorted((maps / "plans").glob("*.json")):
            plan = json.loads(path.read_text())
            for prop in plan.get("props", []):
                if prop["model"] != 0:
                    continue
                centers += 1
                zone = zones[plan["zone"]]
                x, z = map(int, prop["at"])
                # Black's model is seven tiles wide behind its five-tile entrance row.
                walls = [(a, b) for b in range(z - 2, z + 2) for a in range(x - 3, x + 4)]
                walls += [(a, z + 2) for a in range(x - 2, x + 3)]
                for a, b in walls:
                    with self.subTest(plan=path.stem, tile=(a, b)):
                        tile = audit_people.tile(plan["zone"], a + zone["origin_x"], b + zone["origin_z"])
                        self.assertTrue(tile and tile[1])
        self.assertEqual(centers, 19)

    def test_mt_silver_generator_closes_the_planned_tiles(self):
        from assets.heartgold import cache
        root = Path(__file__).parents[2]
        plan = json.loads((root / "maps/plans/mt-silver.json").read_text())
        recipe = json.loads((root / "updates/generators/recipes.json").read_text())["silver_center"]
        self.assertEqual(recipe["inputs"][1:],
                         [f"u32/{z * 32 + x}" for x, z in plan["closed_after_import"]])
        base = root / "extract/heartgold/kanto/mods/kanto"
        if not (base / recipe["output"]).is_file():
            self.skipTest("Run ./scripts/assets/game-assets prepare with Black/White data")
        with tempfile.TemporaryDirectory() as tmp:
            # Checks the output against the recipe's hash.
            cache.run_generator("silver_center", Path(tmp) / "block", {"base/": base})
