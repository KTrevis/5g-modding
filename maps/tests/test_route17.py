"""Preserve the two cycling lanes and the openings at each end of the bridge."""
import json
import unittest
from pathlib import Path


class CyclingRoad(unittest.TestCase):
    def test_heartgold_bridge(self):
        plans = Path(__file__).parents[1] / "plans"
        route = json.loads((plans / "route-17.json").read_text())

        # Walkable strips in HeartGold land members 176–179, shifted 18
        # columns east in the Kenon plan. Each interval excludes its end.
        spans = [
            (12, 32, [(29, 44)]),
            (32, 39, [(24, 44)]),
            (39, 117, [(24, 34), (39, 44)]),
            (117, 125, [(24, 44)]),
            (125, 128, [(29, 39)]),
        ]
        for top, bottom, lanes in spans:
            expected = {x for left, right in lanes for x in range(left, right)}
            for z in range(top, bottom):
                row = route["rows"][z]
                deck = {x for x, tile in enumerate(row)
                        if tile == "grass"}
                self.assertEqual(deck, expected, f"Bridge row {z}")

        self.assertTrue(route["cycling_road"])
        self.assertEqual(route["north"], 536)
        self.assertEqual(sum(p["model"] == 0xC000 + 302 for p in route["props"]), 14)
        arches = [prop for prop in route["props"] if prop["model"] == 0xC000 + 303]
        self.assertEqual(sorted(prop["at"] for prop in arches),
                         [[41.5, z + 0.5] for z in range(40, 116, 3)])
        self.assertTrue(all(prop["passable"] for prop in arches))

        signs = [p for p in route["props"] if p["model"] == 0xC000 + 31]
        self.assertEqual(len(signs), 5)
        script = (plans.parents[1] / "mods/kanto/zones/routes/cycling.lua").read_text()
        for sign in signs:
            x, z, _, _ = sign["bounds"]
            self.assertEqual(route["rows"][z][x], "fence")
            self.assertEqual(route["rows"][z][x - 1], "grass")
            self.assertIn(f"sign(slope, {x}, {z},", script)

        north = json.loads((plans / "route-16.json").read_text())
        south = json.loads((plans / "route-18.json").read_text())
        approach = ["grass" if t == "hg_cy_gate" else t for t in north["rows"][-1][28:44]]
        self.assertEqual(approach, route["rows"][0][28:44])
        self.assertEqual(south["rows"][0][29:39], ["hg_cy_gate"] * 10)
