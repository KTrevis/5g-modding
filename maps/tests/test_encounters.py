"""Check the tables and the actual encounter flags in the published mod."""
import hashlib
import json
from pathlib import Path
import re
import struct
import unittest

MAPS = Path(__file__).resolve().parents[1]
ARCHIVES = MAPS.parent / "mods/kanto/a"


def encounter_row(grass=None, surf=None, fishing=None, plan={}):
    row = bytearray(232)

    def phenomenon(key, rate=1):
        return {"rate": rate, "slots": plan[key]} if key in plan else None

    ripple_fishing = phenomenon("ripple_fishing", (fishing or {}).get("rate"))
    row[7] = "spot_encounters" in plan and plan.get("floor_encounters", False)
    for table, method, offset in [(grass, 0, 8), (surf, 3, 152),
                                  (phenomenon("spot_encounters"), 2, 104),
                                  (phenomenon("ripple_encounters"), 4, 172),
                                  (fishing, 5, 192), (ripple_fishing or fishing, 6, 212)]:
        if table:
            row[method] = table["rate"]
            for i, slot in enumerate(table["slots"]):
                struct.pack_into("<HBB", row, offset + 4*i, *slot)
    return bytes(row)


class WildEncounters(unittest.TestCase):
    @unittest.skipUnless((MAPS.parent / "extract/heartgold/raw/a/0/3/7").is_file(),
                         "requires local HeartGold encounters")
    def test_mt_silver_heartgold_tables(self):
        from maps.hgss_land import PLACES, narc, wild

        tables = narc("a/0/3/7")
        for zone, place in PLACES.items():
            plan = json.loads((MAPS / "plans" / (place["file"] + ".json")).read_text())
            with self.subTest(zone=zone):
                if place["wild"] is None:
                    self.assertNotIn("grass_encounters", plan)
                    continue
                data = tables[place["wild"]]
                self.assertEqual(data[20:44], data[44:68])  # morning and day
                ground, water, rates = wild(data)
                self.assertEqual(plan["grass_encounters"], ground["grass_encounters"])
                if zone in (968, 969, 970):
                    for key, method, index in (("surf_encounters", "surf", 1),
                                               ("fishing_encounters", "super", 5),
                                               ("665", "old", 3), ("666", "good", 4)):
                        source = plan["rod_encounters"] if key.isdigit() else plan
                        self.assertEqual(source[key], {"rate": rates[index], "slots": water[method]})

    def test_kanto_species(self):
        johto = set()
        for path in (MAPS / "plans").glob("*.json"):
            plan = json.loads(path.read_text())
            with self.subTest(zone=plan["zone"]):
                tables = list(plan.get("rod_encounters", {}).values())
                for key in ("grass_encounters", "surf_encounters", "fishing_encounters"):
                    if key in plan:
                        tables.append(plan[key])
                for table in tables:
                    for species, *_ in table["slots"]:
                        self.assertIn(species, range(1, 252))
                        if species > 151:
                            johto.add(species)
                for key in ("spot_encounters", "ripple_encounters", "ripple_fishing"):
                    for species, *_ in plan.get(key, []):
                        self.assertIn(species, range(10, 152))

        self.assertEqual(johto, {
            161, 165, 167, 177, 187, 193, 194, 198, 201, 202,
            206, 211, 214, 218, 220, 225, 227, 231, 246,
            195, 208, 215, 232, 247,  # Mt. Silver
        })

    def test_every_kanto_species_can_be_caught(self):
        """Without trades, gifts or evolution. New arrivals keep to one 1% slot."""
        rare = {1, 2, 3, 4, 5, 6, 7, 8, 9, 18, 26, 31, 34, 36, 38, 40, 45, 59, 68, 71,
                103, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 149, 151}
        scripted = {144, 145, 146, 150}  # The birds and Mewtwo
        safari = (MAPS.parent / "mods/kanto/zones/fuchsia/safari.lua").read_text()
        rows = safari.split("local slots = {", 1)[1].split("\n}", 1)[0]
        wild = {int(n) for n in re.findall(r"\{(\d+),\d+\}", rows)}
        places = []
        for path in (MAPS / "plans").glob("*.json"):
            plan = json.loads(path.read_text())
            tables = list(plan.get("rod_encounters", {}).values())
            tables += [plan[key] for key in ("surf_encounters", "fishing_encounters") if key in plan]
            tables += [{"slots": plan[key]} for key in
                       ("spot_encounters", "ripple_encounters", "ripple_fishing") if key in plan]
            for table in tables:
                weights = table.get("weights") or [1] * len(table["slots"])
                found = {slot[0] for slot, weight in zip(table["slots"], weights) if weight}
                self.assertFalse(found & rare, path.name)
                wild |= found
            for i, (species, *_) in enumerate(plan.get("grass_encounters", {}).get("slots", [])):
                wild.add(species)
                if species in rare:
                    self.assertIn(i, (10, 11), path.name)  # Black's two 1% ground slots
                    places.append(species)
        self.assertEqual(sorted(places), sorted(rare))
        self.assertEqual(set(range(1, 152)) - wild, scripted)

    def test_dungeon_floors_pause_after_a_battle(self):
        lines = (ARCHIVES.parent / "encounter_grace.txt").read_text().splitlines()
        grace = dict(tuple(map(int, line.split(" = "))) for line in lines if not line.startswith("#"))
        plans = [json.loads(p.read_text()) for p in (MAPS / "plans").glob("*.json")]
        floors = {p["zone"] for p in plans if p.get("floor_encounters")}
        self.assertEqual(grace, dict.fromkeys(floors, 8))
        self.assertGreaterEqual(min(grace), 428)

    def test_published_rods_and_weights(self):
        manifest = json.loads((ARCHIVES.parent / "kenon-map.json").read_text())["files"]

        def read_table(name):
            data = (ARCHIVES.parent / name).read_bytes()
            self.assertEqual(hashlib.sha256(data).hexdigest(), manifest["mod/" + name])
            lines = data.decode().splitlines()
            values = dict(tuple(map(int, line.split(" = "))) for line in lines)
            self.assertEqual(len(values), len(lines))
            return values

        rods = read_table("fishing_rods.txt")
        weights = read_table("fishing_weights.txt")
        expected_weights, expected_rods, shared = {}, {}, {}
        fishing_zones = set()
        for path in (MAPS / "plans").glob("*.json"):
            plan = json.loads(path.read_text())
            zone = plan["zone"]
            tables = plan.get("rod_encounters", {})
            if "fishing_encounters" in plan:
                tables["447"] = plan["fishing_encounters"]
                fishing_zones.add(zone)
            for item, table in tables.items():
                key = (int(item) << 16) | zone
                if "weights" in table:
                    self.assertEqual(sum(table["weights"]), 100)
                    expected_weights[key] = sum(w << (7*i) for i, w in enumerate(table["weights"][:4]))
                if item != "447":
                    expected_rods[(int(item) << 16) | 0xffff] = 1
                    index = rods[key]
                    self.assertIn(index, range(112, 0xffff))
                    expected = encounter_row(fishing=table)
                    self.assertEqual((ARCHIVES / "1/2/6" / str(index)).read_bytes(), expected)
                    expected_rods[key] = shared.setdefault(expected, index)
        self.assertEqual(rods, expected_rods)
        self.assertEqual(weights, expected_weights)
        self.assertEqual(len(fishing_zones), 53)
        for item in (665, 666):
            zones = {key & 0xffff for key in rods if key >> 16 == item}
            self.assertEqual(zones, fishing_zones | {496, 0xffff})

    def test_published_tables_and_terrain(self):
        headers = (ARCHIVES / "0/1/2/0").read_bytes()
        ground, water = set(), set()
        spots, ripples, bridges = set(), set(), set()
        with_spots, with_ripples = set(), set()
        for path in (MAPS / "plans").glob("*.json"):
            plan = json.loads(path.read_text())
            zone = plan["zone"]
            with self.subTest(zone=zone, name=plan["name"]):
                index, = struct.unpack_from("<H", headers, zone * 48 + 20)
                grass = plan.get("grass_encounters")
                surf = plan.get("surf_encounters")
                fishing = plan.get("fishing_encounters")
                if not (grass or surf or fishing or plan.get("rod_encounters")):
                    self.assertEqual(index, 0xffff)
                    # Safari handles its own admission, steps and battle rules.
                    if zone not in range(680, 684):
                        self.assertNotIn('"tall_grass"', path.read_text())
                    continue
                self.assertIn(index, range(112, 0xffff))
                if "spot_encounters" in plan:
                    with_spots.add(zone)
                if "ripple_encounters" in plan:
                    self.assertIn("ripple_fishing", plan)
                    with_ripples.add(zone)
                record = (ARCHIVES / "1/2/6" / str(index)).read_bytes()
                self.assertEqual(record, encounter_row(grass, surf, fishing, plan))
                if zone in range(680, 684):
                    # The Safari ticket controls grass rolls even with a fishing row.
                    self.assertFalse(grass or surf)
                    continue

                for chunk in filter(None, plan["chunks"]):
                    block = (ARCHIVES / "0/0/8" / str(chunk)).read_bytes()
                    grid, = struct.unpack_from("<I", block, 8)
                    for i in range(1024):
                        terrain, flags = struct.unpack_from("<HH", block, grid + 8 + 8*i)
                        # What MAP_ATTR_GetEncounterEffectKind reads.
                        if terrain == 0x20:
                            self.assertTrue(plan.get("bridge_shadows"))
                            self.assertFalse(flags & 5)
                            bridges.add(zone)
                        elif flags & 4 and terrain == 0x3d:
                            ripples.add(zone)
                        elif flags & 4 and terrain in (4, 10):
                            spots.add(zone)
                        if flags & 4:
                            self.assertFalse(flags & 1)
                            if flags & 2:
                                water.add(zone)
                            else:
                                self.assertTrue(terrain == 4 or plan.get("floor_encounters"))
                                self.assertNotIn(terrain, (5, 8, 9))
                                ground.add(zone)
                self.assertEqual(zone in ground, bool(grass))
                if surf:
                    self.assertIn(zone, water)

        # A phenomenon the field can raise always has Pokémon behind it, and
        # every table has at least one tile to appear on.
        safari = set(range(680, 684))
        self.assertEqual(with_spots - safari, spots)
        self.assertEqual(with_ripples - safari, ripples)
        self.assertEqual(bridges, {468, 524, 527})

        # 23 land routes, Viridian Forest and 22 dungeon floors. The Tower
        # and Safari Zone use scripted rolls. Route 20 spans two maps.
        routes = {429,440,451,454,471,515,518,495,514,509,521,524,527,530,
                  533,536,539,542,725,748,750,468,469}
        caves = {442,455,456,457,511,512,513,641,735,736,737,738,742,743,
                 744,745,746,751,752,753,763,764,765}
        self.assertEqual({z for z in ground if z < 810}, routes | caves)
        self.assertEqual(len([z for z in ground if z >= 810]), 54)
