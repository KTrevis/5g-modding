"""Cross-check published Kanto terrain against script and map sources."""
from collections import Counter, defaultdict
import json
from pathlib import Path
import struct
import subprocess
import tempfile
import unittest

from maps import actors, audit_people, live

ROOT = actors.ROOT
MAPS = ROOT / "maps"
MOD = ROOT / "mods/kanto"


class Atlas(unittest.TestCase):
    def test_land_blocks_fit_the_field_loader(self):
        # The field reserves this much per block (BLOCK_BYTES in mesh.rs). A
        # larger file corrupts memory and crashes the game on entry.
        for path in (MOD / "a/0/0/8").iterdir():
            self.assertLessEqual(path.stat().st_size, 110_600, path.name)

    def test_kanto_ground_ignores_the_season(self):
        # FireRed has no winter: the four seasonal slots hold the same pack.
        for area in (94, 130, 138):
            packs = {(MOD / "a/0/1/4" / str(area + season)).read_bytes() for season in range(4)}
            self.assertEqual(len(packs), 1, area)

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
            result = subprocess.run([ROOT / "kenon-map", "compile", MAPS / "plans", stage],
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
                    if name == "indigo-clerk":
                        # The shopkeeper serves players across the counter at (3,9).
                        self.assertIn((4,9), seen)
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
