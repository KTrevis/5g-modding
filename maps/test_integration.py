"""Contrats des scènes de Kanto aux raccords de l'atlas."""
import json
import unittest
import subprocess
from pathlib import Path


if __package__:
    from .safari import grass_table
else:
    from safari import grass_table


class Integration(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        maps = Path(__file__).parent
        cls.zones = {z["zone"]: z for z in json.loads((maps / "zones.json").read_text())}
        cls.plans = {}
        for file in (maps / "plans").glob("*.json"):
            plan = json.loads(file.read_text())
            cls.plans[plan["zone"]] = plan

    def absolute(self, zone, at):
        source = self.zones[zone]
        return source["origin_x"] + at[0], source["origin_z"] + at[1]

    def test_safari_grass_matches_compiled_maps(self):
        maps = Path(__file__).parent
        actual = (maps.parent / "mods/kanto/safari_grass.lua").read_text()
        self.assertEqual(actual, grass_table(maps / "plans", maps / "zones.json"))

    def test_regional_geography(self):
        subprocess.run(["node", Path(__file__).with_name("kanto.mjs"), "--check"], check=True)

    def test_oak_escort(self):
        # intro.lua déclenche la scène sur les deux colonnes de la Route 1.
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
        # La rivière permet de passer derrière la clôture sans modifier la matrice.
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
        destinations = [804, *range(819, 828), 650]
        ferry = self.plans[828]["warps"]
        self.assertEqual([w["to"][0] for w in ferry], destinations)
        for index, warp in enumerate(ferry):
            port, dock = warp["to"]
            self.assertEqual(self.plans[port]["warps"][dock]["to"], [828, index])
        self.assertEqual(self.plans[804]["warps"][0]["to"][0], 726)
        self.assertEqual(self.plans[650]["warps"][0]["to"], [651, 0])
