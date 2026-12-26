"""Check Kanto scenes at map boundaries."""
import json
import unittest
import subprocess
from pathlib import Path

from maps.safari import grass_table


class Integration(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        maps = Path(__file__).parents[1]
        cls.zones = {z["zone"]: z for z in json.loads((maps / "zones.json").read_text())}
        cls.plans = {}
        for file in (maps / "plans").glob("*.json"):
            plan = json.loads(file.read_text())
            cls.plans[plan["zone"]] = plan

    def absolute(self, zone, at):
        source = self.zones[zone]
        return source["origin_x"] + at[0], source["origin_z"] + at[1]

    def test_seafoam_bird_uses_b3f_graphics_bank(self):
        headers = (Path(__file__).parents[2] / "mods/kanto/a/0/1/2/0").read_bytes()
        def bank(zone):
            return int.from_bytes(headers[48 * zone + 2:48 * zone + 4], "little")

        self.assertEqual(bank(746), bank(745))
        self.assertNotEqual(bank(746), 138)

    def test_safari_grass_matches_compiled_maps(self):
        maps = Path(__file__).parents[1]
        actual = (maps.parent / "mods/kanto/safari_grass.lua").read_text()
        self.assertEqual(actual, grass_table(maps / "plans", maps / "zones.json"))

    def test_regional_geography(self):
        subprocess.run(["node", Path(__file__).parents[1] / "kanto.mjs", "--check"], check=True)

    def test_oak_escort(self):
        # intro.lua triggers the scene on both columns of Route 1.
        village, road = self.plans[428], self.plans[429]
        self.assertEqual(village["north"], 429)
        self.assertEqual(self.zones[428]["matrix"], self.zones[429]["matrix"])
        self.assertEqual(self.absolute(429, (16, 52)), (48, 244))
        self.assertEqual(self.absolute(429, (0, len(road["rows"]))), self.absolute(428, (0, 0)))
        lab = next(w for w in village["warps"] if w["to"] == [433, 0])
        self.assertEqual(self.absolute(428, lab["at"]), (54, 268))
        for row in road["rows"][52:-len(village["north_approach"])] + village["north_approach"]:
            self.assertTrue(set(row[16:18]) <= {"path", "grass"})

    def test_power_plant(self):
        # The river provides access behind the fence without changing the matrix.
        route, plant = self.plans[509], self.plans[511]
        self.assertTrue(route.get("surfable") or route.get("surfable_water"))
        for row in route["rows"][13:54]:
            self.assertEqual(row[29], "water")
        self.assertEqual(self.absolute(509, route["warps"][1]["at"]), (272, 114))
        self.assertEqual(route["warps"][1]["to"], [511, 0])
        self.assertEqual([w["to"] for w in plant["warps"]], [[509, 1], [509, 1]])

    def test_vermilion_pier(self):
        town, pier = self.plans[545], self.plans[650]
        self.assertEqual(pier["north"], 545)
        self.assertEqual(self.zones[545]["matrix"], self.zones[650]["matrix"])
        self.assertEqual(self.absolute(545, (54, 32)), self.absolute(650, (54, 0)))
        self.assertEqual(self.absolute(650, pier["warps"][0]["at"]), (138, 315))
        self.assertFalse(any(w["to"][0] == 650 for w in town["warps"]))
        self.assertFalse(any(w["to"][0] == 545 for w in pier["warps"]))

    def test_ferry_connections(self):
        destinations = [726, *range(810, 819), 650]
        cabin = self.plans[828]
        self.assertTrue(cabin["room"]["sea_backdrop"])
        # The ferry points the other way at Seven Island to clear the bridge.
        hull = next(p for p in cabin["props"] if p["at"] == [29, 25])
        for zone in destinations:
            self.assertTrue(any(p["model"] == hull["model"] and p.get("rotation") in (hull["rotation"], 300)
                                for p in self.plans[zone]["props"]))
        ferry = cabin["warps"]
        self.assertEqual([w["to"][0] for w in ferry], destinations)
        for index, warp in enumerate(ferry):
            port, dock = warp["to"]
            self.assertEqual(self.plans[port]["warps"][dock]["to"], [828, index])
        # Each pier is part of its town. The old pier maps only serve old saves.
        for zone in (804, *range(819, 828)):
            self.assertEqual(self.plans[zone]["warps"], [])
        self.assertEqual(self.plans[650]["warps"][0]["to"], [651, 0])
