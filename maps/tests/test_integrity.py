"""Cross-check published Kanto terrain against script and map sources."""
from collections import Counter, defaultdict
from itertools import combinations
import json
from pathlib import Path
import struct
import subprocess
import tempfile
import unittest

from maps import actors, audit_people, live, trainer_routes

ROOT = actors.ROOT
MAPS = ROOT / "maps"
MOD = ROOT / "mods/kanto"


class Atlas(unittest.TestCase):
    def test_fuchsia_ledge_landings(self):
        city = next(z for z in json.loads((MAPS / "zones.json").read_text()) if z["zone"] == 620)
        directions = {0x72: (1, 0), 0x73: (-1, 0), 0x75: (0, 1)}
        for x in range(city["origin_x"], city["origin_x"] + 64):
            for z in range(city["origin_z"], city["origin_z"] + 64):
                terrain, _, _ = audit_people.tile(620, x, z)
                if terrain in directions:
                    dx, dz = directions[terrain]
                    landing = audit_people.tile(620, x + dx, z + dz)
                    self.assertTrue(landing and not landing[1], (x, z, landing))

    def test_land_blocks_fit_the_field_loader(self):
        # The field reserves this much per block (BLOCK_BYTES in mesh.rs). A
        # larger file corrupts memory and crashes the game on entry.
        for path in (MOD / "a/0/0/8").iterdir():
            self.assertLessEqual(path.stat().st_size, 110_600, path.name)

    def test_kanto_ground_ignores_the_season(self):
        # Records after 209 are non-seasonal. Each has one building pack.
        records = (MOD / "a/0/1/3").read_bytes()
        original = (ROOT / "extract/black/raw/a/0/1/3").read_bytes()
        self.assertEqual(records[:2820], original)
        self.assertEqual(len(records), 2940)
        for area in range(282, 294):
            self.assertEqual(struct.unpack_from("<H", records, area * 10 + 2)[0], area)
            self.assertTrue((MOD / f"a/0/1/4/{area}").is_file())
            for arc in ("1/7/6", "2/2/9"):
                self.assertTrue((MOD / f"a/{arc}/{area - 210}").is_file())

    def test_moon_square(self):
        cave, square, shop = [json.loads((MAPS / f"plans/mt-moon{suffix}.json").read_text())
                              for suffix in ("", "-square", "-shop")]
        self.assertEqual([w["to"] for w in square["warps"]], [[455,4], [455,5], [984,0]])
        self.assertEqual([w["to"] for w in cave["warps"][4:]], [[983,0], [983,1]])
        self.assertEqual(shop["warps"][0]["to"], [983,2])
        # The south-facing ledge ends before the two-way path beside the cliff.
        for z, terrain in [(14, "grass"), (15, "ledge"), (16, "grass")]:
            self.assertEqual(square["rows"][z][17:27], [terrain] * 9 + ["grass"])
        # These mods load after Kanto. A duplicate slot silently changes the item in the shop.
        for other in ("navdex", "quality-of-life"):
            self.assertFalse((ROOT / "mods" / other / "a/0/2/4/678").exists())
            self.assertNotIn("678 =", (ROOT / "mods" / other / "a/0/0/2/54.msg").read_text())
        self.assertIn("678 = Heart Mail", (MOD / "a/0/0/2/54.msg").read_text())

    def test_trainer_tower_common_rooms(self):
        for name in ("lobby", "roof", "elevator"):
            with self.subTest(name=name):
                room = json.loads((MAPS / "plans" / f"sevii-tower-{name}.json").read_text())["room"]
                self.assertEqual(room["floor"], "km_tower")
                self.assertFalse(room.get("floor_regions"))

    def test_trainer_tower_courts(self):
        for floor in range(2, 10):
            with self.subTest(floor=floor):
                path = MAPS / "plans" / f"sevii-tower-upper-floor-{floor-1}.json"
                plan = json.loads(path.read_text())
                zone = 955 + floor
                self.assertEqual(plan["zone"], zone)
                room = plan["room"]
                self.assertEqual(room["floor"], "km_tower")
                self.assertEqual(room["floor_regions"], [
                    {"bounds": [7, 9, 5, 5], "texture": "km258_032", "stretch": True}
                ])
                self.assertEqual(room["panels"][0]["kind"]["wall_floor"], floor)
                self.assertTrue(room["partitions"]["railings"])
                for x in (5, 13):
                    walls = [(z, z+h) for left, z, w, h in room["partitions"]["bounds"]
                             if left <= x < left+w]
                    self.assertEqual([z for z in range(6, 16)
                                      if not any(a <= z < b for a, b in walls)], [11])
                down, up = plan["warps"]
                self.assertEqual(down["to"], [zone-1, 2 if floor == 2 else 1])
                self.assertEqual(up["to"], [zone+1, 0])
                self.assertEqual(up["at"], [15, 7])

    def test_interior_furniture_and_cave_edges(self):
        for path in (MAPS / "plans").glob("*.json"):
            plan = json.loads(path.read_text())
            for prop in plan.get("props", []):
                # HGSS beds and TVs, Black book stacks, no HGSS clock.
                self.assertNotIn(prop["model"], {32770, 32779, 53264, 53309}, path)
                if prop["model"] == 32786 and prop["bounds"][2] == 3:
                    self.assertEqual(prop.get("rotation"), 270, path)
            if plan.get("ice_cave") or plan.get("cave_palette"):
                self.assertNotIn("km000_065", str(plan["rows"]), path)

    def test_icefall_basement_model_budget(self):
        # The dense crystal field used to crash Eidos on the ladder from 1F.
        plan = json.loads((MAPS / "plans/icefall-cave-b1f.json").read_text())
        for chunk in plan["chunks"]:
            block = (MOD / "a/0/0/8" / str(chunk)).read_bytes()
            model, grid = struct.unpack_from("<II", block, 4)
            self.assertLessEqual(grid - model, 96 * 1024, chunk)

    def test_published_members(self):
        manifest = json.loads((MOD / "kenon-map.json").read_text())
        differences = []
        for member, expected in manifest["files"].items():
            file = MOD / member[4:] if member.startswith("mod/") else MAPS / member
            if live.digest(file) != expected:
                differences.append(member)
        self.assertEqual(differences, [], "Inspect independent Kenon edits before syncing")

    def test_rebuild(self):
        with tempfile.TemporaryDirectory() as tmp:
            stage = Path(tmp) / "stage"
            result = subprocess.run([ROOT / "scripts/maps/kenon-map", "compile", MAPS / "plans", stage],
                                    capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr[-1500:])
            live.check_routes((MAPS / "isolated.txt").read_text(), result.stderr)
            # Kenon stores the local ROM path independently. The synchronizer
            # replaces this file with an empty object before publication.
            manifest = json.loads((MOD / "kenon-map.json").read_text())["files"]
            self.assertEqual([str(f.relative_to(stage)) for f in stage.rglob("*")
                              if f.is_file() and f.name != "kenon.json"
                              and live.digest(f) != manifest.get(str(f.relative_to(stage)))], [])

    def test_scripted_reservations(self):
        self.assertEqual(actors.FILE.read_text(), actors.generate(), "Run python3 maps/actors.py")
        reserved = json.loads(actors.FILE.read_text())
        count = Counter()
        for kind, zone, x, z, name, _ in actors.declarations():
            if kind == "position" and name.startswith("kenon_"):
                slots = reserved.get(str(zone), {"cells": {}, "slots": 0})
                count[zone] += 1
                self.assertNotIn(f"{x},{z}", slots["cells"], name)
                self.assertLessEqual(count[zone] + slots["slots"], 16, zone)

    def test_people_match_their_ground(self):
        zones = range(audit_people.FIRST, audit_people.ZONES)
        problems = [row for row in audit_people.audit(zones) if row[-1]]
        self.assertEqual(problems, [])

    def test_center_visitors_look_varied(self):
        # Every Center shares one floor plan, so clones and a crowd facing the
        # camera stand out. Clerks and the nurse are native and not covered.
        centers = {p["zone"] for p in (json.loads(f.read_text()) for f in (MAPS / "plans").glob("*.json"))
                   if p.get("pokemon_center")}
        crowds = defaultdict(list)
        for kind, zone, x, z, name, args in actors.declarations():
            if kind == "position" and zone in centers:
                crowds[zone].append(args)
        for zone, people in crowds.items():
            with self.subTest(zone=zone):
                sprites = [sprite for _, sprite, _ in people]
                self.assertEqual(len(sprites), len(set(sprites)), sprites)
                if len(people) > 2:
                    self.assertGreater(len({facing for _, _, facing in people}), 1)

    def test_fences_turn_without_a_gap(self):
        # Two fence tiles that only touch by a corner are drawn apart. Banks of
        # a canal and quays may keep separate fences on each side of the water.
        for path in sorted((MAPS / "plans").glob("*.json")):
            rows = [[cell if isinstance(cell, str) else cell.get("terrain") for cell in row]
                    for row in json.loads(path.read_text()).get("rows", [])]
            for z, (row, below) in enumerate(zip(rows, rows[1:])):
                for x in range(min(len(row), len(below)) - 1):
                    a, b, c, d = row[x], row[x+1], below[x], below[x+1]
                    for pair, sides in (((a, d), (b, c)), ((b, c), (a, d))):
                        if pair == ("fence", "fence"):
                            self.assertTrue({"fence", "water"} & set(sides), (path.name, x, z))

    def test_trainers_look_somewhere_open(self):
        script = ('package.path="mods/kanto/?.lua" for id,l in pairs(require("data.trainer_looks")) '
                  'do print(id,l.sight,table.concat(l.dirs or {}," ")) end')
        lines = subprocess.check_output(["lua", "-e", script], cwd=ROOT, text=True)
        looks = {name: (int(sight), [int(d) for d in dirs.split()])
                 for name, sight, dirs in (line.split("\t") for line in lines.splitlines())}
        trainers = {name: (zone, x, z, args[1])
                    for kind, zone, x, z, name, args in actors.declarations() if kind == "sight"}
        self.assertEqual(looks.keys() - trainers.keys(), set())
        for name, (sight, dirs) in looks.items():
            with self.subTest(name=name):
                zone, x, z, reach = trainers[name]
                self.assertLessEqual(sight, reach)
                if not dirs:
                    continue  # Walkers are checked below.
                self.assertEqual(len(dirs), len(set(dirs)))
                self.assertLessEqual(set(dirs), {0, 1, 2, 3})
                around = [audit_people.tile(zone, x + dx, z + dz)
                          for dx, dz in ([(0, -1), (0, 1), (-1, 0), (1, 0)][d] for d in dirs)]
                self.assertGreater(sum(bool(t) and not t[1] for t in around), 1)

    def test_walking_trainers_leave_the_way_open(self):
        moves = trainer_routes.published()
        homes = trainer_routes.occupied()
        zones = {name: zone for zone, cells in homes.items() for name in cells if name in moves}
        cells = {name: trainer_routes.tiles(move, homes[zones[name]][name]) for name, move in moves.items()}
        for name, move in moves.items():
            with self.subTest(name=name):
                self.assertGreater(len(set(cells[name])), 1)
                if move["walk"]:
                    self.assertEqual(cells[name][-1], homes[zones[name]][name], "open round")
                for x, z in cells[name]:
                    self.assertTrue(trainer_routes.safe(zones[name], name, x, z), (x, z))
        for first, second in combinations(sorted(moves), 2):
            if zones[first] == zones[second]:
                with self.subTest(first=first, second=second):
                    self.assertFalse(set(cells[first]) & set(cells[second]))
                    self.assertEqual(list(trainer_routes.crowded(zones[first], first, second, moves)), [])

    def test_actor_positions_and_sight(self):
        zones = {z["zone"]: z for z in json.loads((MAPS / "zones.json").read_text())}
        plans = {p["zone"]: p for p in (json.loads(f.read_text()) for f in (MAPS / "plans").glob("*.json"))}
        # Walk on the published tiles, including crossings into adjacent
        # chunks of the same matrix. Each warp contributes an entry cell.
        targets = defaultdict(list)
        for kind, zone, x, z, name, args in actors.declarations():
            if plans[zone].get("pokemon_center"):
                continue  # Native floor, tested separately in Kenon.
            if kind == "sight":
                dx, dz = [(0, -1), (0, 1), (-1, 0), (1, 0)][args[0]]
                x, z = x + dx, z + dz
            if kind == "position" and args[0] == 0:
                kind = "scenery"
            targets[zones[zone]["matrix"]].append((zone, x, z, kind, name))
        for matrix, points in targets.items():
            cells, entrances = {}, []
            for zone, meta in zones.items():
                if meta["matrix"] != matrix:
                    continue
                plan = plans[zone]
                ox, oz = meta["origin_x"], meta["origin_z"]
                chunks = meta["chunks"]
                cols = len(plan["rows"][0])//32 if "rows" in plan else min(2, len(chunks))
                if plan.get("room", {}).get("celadon_gym"):
                    cols = 1  # The two greenhouse blocks run north to south.
                for i, chunk in enumerate(chunks):
                    if chunk == 0:
                        continue  # Empty matrix slot, no terrain file.
                    data = (MOD / "a/0/0/8" / str(chunk)).read_bytes()
                    offset, = struct.unpack_from("<I", data, 8)
                    for j in range(1024):
                        x = ox + i%cols * 32 + j%32
                        z = oz + i//cols * 32 + j//32
                        terrain, flags = struct.unpack_from("<HH", data, offset + 8 + 8*j)
                        cells[x, z] = zone, terrain, flags
                x, z = meta["spawn"]
                entrances.append((ox+x, oz+z))
                for warp in plan.get("warps", []):
                    x, z = warp["at"]
                    kind = warp["kind"]
                    if kind in ("door", "pad_up", "stairs_north"):
                        z += 1
                    elif kind in ("door_north", "exit", "pad_down", "stairs_south"):
                        z -= 1
                    elif kind in ("door_west", "up", "down_east", "pad_right"):
                        x -= 1
                    elif kind in ("door_east", "down", "pad_left", "exit_west"):
                        x += 1
                    entrances.append((ox+x, oz+z))
            seen = set()
            while entrances:
                x, z = entrances.pop()
                if (x,z) in seen or (x,z) not in cells or cells[x,z][2] & 1:
                    continue
                seen.add((x,z))
                entrances.extend([(x+1,z), (x-1,z), (x,z+1), (x,z-1)])
                for dx, dz, ledge in ((-1,0,0x73), (1,0,0x72), (0,1,0x75)):
                    if cells.get((x+dx,z+dz), (0,0))[1] == ledge:
                        entrances.append((x+2*dx,z+2*dz))
            if matrix == zones[650]["matrix"]:
                # The strip at the port's north edge is reached through Vermilion.
                ox, oz = zones[650]["origin_x"], zones[650]["origin_z"]
                for x in range(27, 39):
                    self.assertIn((ox + x, oz), seen)
            for zone, x, z, kind, name in points:
                with self.subTest(zone=zone, actor=name, kind=kind):
                    self.assertEqual(cells.get((x,z), (None,))[0], zone, (name,x,z))
                    self.assertFalse(cells[x,z][2] & 1, (name,x,z,"solid"))
                    if name in ("indigo-clerk", "indigo-nurse", "moon-clerk"):
                        counters = {"indigo-clerk": (755,15,19), "indigo-nurse": (755,6,19),
                                    "moon-clerk": (984,5,5)}
                        self.assertEqual((zone,x,z), counters[name])
                        self.assertTrue(cells[x,z+1][2] & 1)
                        self.assertIn((x,z+2), seen)
                    elif name in ("prize-items", "prize-clerk", "prize-machines"):
                        # Only the player side of the prize desk is accessible.
                        column = {"prize-items": 5, "prize-clerk": 6, "prize-machines": 7}[name]
                        self.assertEqual((zone,x,z), (585,column,4))
                        self.assertTrue(cells[x,z+1][2] & 1)
                        self.assertIn((x,z+2), seen)
                    elif kind != "scenery":
                        self.assertTrue((x,z) in seen, (name,x,z,"outside routes"))

    def test_water_does_not_mirror_swimmers(self):
        for path in (MOD / "a/0/0/8").iterdir():
            for pos, attr in audit_people.chunk(int(path.name)).items():
                if attr & 0xffff == 0x3d:
                    self.assertFalse(attr >> 16 & 0x40, (path.name, pos))

    def test_island_access_and_progression_boundaries(self):
        zones = {z["zone"]: z for z in json.loads((MAPS / "zones.json").read_text())}
        # Only the strip between the existing path and the island may open.
        # The rest of Route 12 must not let a visitor bypass Snorlax or Cut.
        for zone, name, limits, shore, landing in [
            (524, "route-12", (13,29,3,5), (12,30), (16,30)),
            (680, "safari-center", (12,24,8,2), (14,26), (14,23)),
        ]:
            plan = json.loads((MAPS / "plans" / (name+".json")).read_text())
            x,z,w,h = limits
            navigable = {(a,b) for a in range(x,x+w) for b in range(z,z+h)}
            flags = {}
            for i, chunk in enumerate(zones[zone]["chunks"]):
                data = (MOD / "a/0/0/8" / str(chunk)).read_bytes()
                offset, = struct.unpack_from("<I", data, 8)
                for j in range(1024):
                    pos = j%32, i*32 + j//32
                    terrain, flag = struct.unpack_from("<HH", data, offset + 8 + 8*j)
                    flags[pos] = flag
                    if terrain == 0x3d:
                        self.assertEqual(flag, 0x16 if pos in navigable else 1, (zone,pos))
            self.assertEqual({p for p,v in flags.items() if v == 0x16}, navigable)
            for cell in (shore, landing):
                self.assertFalse(flags[cell] & 1)
                self.assertTrue(any(abs(a-cell[0])+abs(b-cell[1]) == 1 for a,b in navigable))

    def test_regression_in_one_component_cannot_hide_behind_another(self):
        old = "Island · zone 524 · land 1 · water 0 · (10,30) · abc"
        changed = old.replace("(10,30) · abc", "(11,30) · def")
        live.check_routes(old, "")
        with self.assertRaisesRegex(ValueError, "524"):
            live.check_routes(old, changed)
