"""Climbs must lead somewhere, and connected zones must meet at one height."""
import json
from pathlib import Path
import unittest

from maps import relief

ROOT = Path(__file__).resolve().parents[2]


def flat(width, rows):
    """Ground from digits (half tiles), `S` for a flight and `<` for a slope down to the east."""
    kinds, cells = [], []
    for z, row in enumerate(rows):
        for x, c in enumerate(row):
            kinds.append("S" if c == "S" else "#" if c == "#" else ".")
            if c == "S":
                low = int(rows[z + 1][x])
                cells.append([low, low, low + 1, low + 1])
            elif c == "<":
                high = int(row[x - 1])
                cells.append([high, high - 1, high - 1, high])
            else:
                cells.append([0 if c == "#" else int(c)] * 4)
    return {"name": "Test", "width": width, "kinds": "".join(kinds), "cells": cells, "warps": []}


class Relief(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.zones = relief.solved()

    def test_a_landing_that_drops_at_once_is_a_hump(self):
        hump = flat(6, ["111<00", "S#####", "0#####"])
        self.assertEqual([h[2] for h in relief.humps({1: hump})], [[0, 1, 1, 1]])
        level = flat(6, ["111111", "S#####", "0#####"])
        self.assertEqual(list(relief.humps({1: level})), [])

    def test_no_published_flight_is_a_hump(self):
        self.assertEqual(list(relief.humps(self.zones)), [])

    def test_connected_zones_meet_at_the_same_height(self):
        published = {z["zone"]: z for z in json.loads((ROOT / "maps/zones.json").read_text())}
        edges = {}
        for zone, data in self.zones.items():
            ground, place = relief.Ground(data), published[zone]
            for i, cell in enumerate(ground.cells):
                if not ground.walkable(i):
                    continue
                x = place["origin_x"] + i % ground.width
                z = place["origin_z"] + i // ground.width
                sw, se, ne, nw = cell
                for side, ends in (((x, z, "h"), (nw, ne)), ((x, z + 1, "h"), (sw, se)),
                                   ((x, z, "v"), (nw, sw)), ((x + 1, z, "v"), (ne, se))):
                    edges.setdefault((place["matrix"], *side), []).append((ends, zone, x, z))
        for sides in edges.values():
            with self.subTest(at=sides[0][1:]):
                self.assertEqual(len({ends for ends, *_ in sides}), 1, sides)

    def test_the_road_to_the_league_keeps_climbing(self):
        route = relief.Ground(self.zones[750])
        levels = [route.cells[route.index(16, z)][0] for z in (89, 80, 72, 64, 58, 46, 40, 32, 24)]
        self.assertEqual(levels, [0, 2, 4, 6, 8, 8, 10, 12, 14])


if __name__ == "__main__":
    unittest.main()
