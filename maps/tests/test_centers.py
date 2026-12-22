import json
import unittest
from pathlib import Path


class CenterCheckpoints(unittest.TestCase):
    def test_all_centers_return_to_their_own_town(self):
        maps = Path(__file__).parents[1]
        mod = maps.parent / "mods/kanto"
        manifest = json.loads((mod / "eidos_mod.json").read_text())
        self.assertIn("pokemon_centers centers.txt", manifest["tables"])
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
