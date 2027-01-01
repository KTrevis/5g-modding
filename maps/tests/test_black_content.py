"""Run after ./scripts/assets/game-assets prepare. Include ignored files actually mounted by Eidos."""
import hashlib
import json
from pathlib import Path
import re
import struct
import unittest

ROOT = Path(__file__).resolve().parents[2]
MODS = ROOT / "mods"
BLACK = ROOT / "extract/black/raw"


def members(path):
    data = path.read_bytes()
    if data[:4] != b"NARC" or data[16:20] != b"BTAF":
        raise ValueError(path)
    count = struct.unpack_from("<H", data, 24)[0]
    start = data.index(b"GMIF", 28 + count * 8) + 8
    for i in range(count):
        a, b = struct.unpack_from("<II", data, 28 + 8*i)
        yield memoryview(data)[start+a:start+b]


def extension(path, index, old, new):
    # Zone headers are one member. All 427 original records must survive.
    if path == "kanto/a/0/1/2":
        return new.startswith(old) and len(new) % 48 == 0
    # Field cameras form a flat array of 44-byte records.
    if path == "kanto/a/0/6/0":
        return new.startswith(old) and len(new) % 44 == 0
    # The character table stores its count first. Only the count and tail may grow.
    if path == "kanto/a/0/4/8" and index == 0:
        codes = [row[0] for row in struct.iter_unpack("<H26x", new[4:])]
        extra = codes[(len(old)-4)//28:]
        return (new[4:len(old)] == old[4:] and len(codes) == int.from_bytes(new[:4], "little")
                and len(set(codes)) == len(codes) and all(0x3000 <= c < 0x3800 for c in extra))
    return False


class BlackContent(unittest.TestCase):
    def test_archives(self):
        self.assertTrue((BLACK / "a/0/0/2").is_file(), "Run ./scripts/assets/game-assets prepare")
        errors = []
        # Flat overrides elsewhere in the data root (fonts, loose NARCs, etc.).
        for native in BLACK.rglob("*"):
            rel = native.relative_to(BLACK)
            if rel.parts[0] in {"a", "wb_sound_data.sdat"} or not native.is_file():
                continue
            for mod in MODS.glob(f"*/{rel}"):
                if not mod.is_file() or mod.read_bytes() != native.read_bytes():
                    errors.append(str(mod.relative_to(MODS)))
        for folder in sorted(MODS.glob("*/a/*/*/*")):
            path = folder.relative_to(MODS).as_posix()
            base = BLACK / folder.relative_to(folder.parents[3])
            self.assertTrue(base.is_file(), f"Missing original archive for {path}")
            if folder.is_file():
                data, old = folder.read_bytes(), base.read_bytes()
                if path == "kanto/a/0/1/3" and data.startswith(old) and len(data) % 10 == 0:
                    continue  # Non-seasonal area records appended to a flat array.
                if data != old:
                    errors.append(path)
                continue
            original = list(members(base))
            for file in sorted(folder.iterdir()):
                if not re.match(r"^\d+(?:\.|$)", file.name):
                    continue
                i = int(file.name.split(".")[0])
                if i >= len(original):
                    continue
                if file.suffix == ".msg":
                    count = struct.unpack_from("<H", original[i], 2)[0]
                    hits = [int(s.split("=")[0]) for s in file.read_text().splitlines()
                            if s.strip() and not s.startswith("#") and int(s.split("=")[0]) < count]
                    if hits:
                        errors.append(f"{path}/{file.name}: {len(hits)} native lines {hits}")
                else:
                    data = file.read_bytes()
                    if data != original[i] and not extension(path, i, bytes(original[i]), data):
                        errors.append(f"{path}/{i}")
        self.assertFalse(errors, "\n" + "\n".join(errors))

    def test_campaign(self):
        kanto = MODS / "kanto"
        manifest = json.loads((kanto / "eidos_mod.json").read_text())
        self.assertEqual(manifest["campaign"], "kanto")
        self.assertIn("extra_tm extra_tm.txt", manifest["tables"])
        self.assertIn("trade_items trade_items.txt", manifest["tables"])
        self.assertEqual(hashlib.sha256((kanto / "extra_tm.txt").read_bytes()).hexdigest(),
                         "0ffdd26619967a7945f6508553e7236bd450ea761a31d33ffdfa96c8482d0401")
        trades = [(i, item, to) for i, record in enumerate(members(BLACK / "a/0/1/9"))
                  for method, item, to in struct.iter_unpack("<HHH", record) if method in (5, 6, 7)]
        self.assertEqual(len(trades), 22)
        lua = (kanto / "tests/link_cable.lua").read_text()
        for species, item, to in trades:
            self.assertIn(f"{{{species},{item},{to}}}" if item else f"[{species}]={to}", lua)
        self.assertNotRegex((kanto / "campaign/rod_migration.lua").read_text(), r"\b44[56]\b")

    def test_tables(self):
        items = len(list(members(BLACK / "a/0/2/4")))
        classes = struct.unpack_from("<H", list(members(BLACK / "a/0/0/2"))[191], 2)[0]
        codes = {int(key, 0) for key in re.findall(r"(?m)^\s*(\w+)\s*=",
                 (MODS / "followers/eidos/tables/overworld.txt").read_text())}
        for path in MODS.glob("*/eidos/tables/*.txt"):
            for line in path.read_text().splitlines():
                fields = line.partition("#")[0].split()
                if not fields:
                    continue
                key = fields[0]
                where = f"{path.relative_to(MODS)}: {key}"
                if path.stem in ("machine_items", "machine_moves"):
                    self.assertRegex(key.upper(), r"^TM\d+$", where)
                    self.assertGreaterEqual(int(key[2:]), 96, where)
                    if path.stem == "machine_items":
                        self.assertGreaterEqual(int(line.split("=")[1].split()[0]), items, where)
                elif path.stem in ("item_icons", "reusable_items", "trainer_classes"):
                    self.assertGreaterEqual(int(key.split("=")[0]), classes if path.stem == "trainer_classes" else items, where)
                elif path.stem == "battle_spots":
                    zone = int(fields[2])
                    self.assertGreaterEqual(zone, 427, where)
                    self.assertRegex(key, rf"^[AT]{zone}\.", where)
                elif path.stem == "overworld":
                    self.assertIn(int(key.split("=")[0], 0), range(0x3000, 0x3f00), where)
                elif path.stem in ("overworld-colours", "overworld-hgss-slots"):
                    self.assertIn(int(key, 16), codes, where)
                else:
                    self.fail("Review new table: " + where)

    def test_regional_pc(self):
        bank = list(members(BLACK / "a/0/0/3"))[314]
        self.assertEqual(struct.unpack_from("<H", bank, 2)[0], 41)
        # Match the complete commands relative to each field script entry.
        # Only the PC may have these signatures at the hooked offsets.
        signatures = {0xa2: (175, 3, 0xffff, 3), 0x5b6: (52, 38, 2), 0x5bc: (28, 10382)}
        hits = {offset: [] for offset in signatures}
        for member, script in enumerate(members(BLACK / "a/0/5/7")):
            for pos in range(0, len(script) - 3, 4):
                if script[pos:pos+2] == b"\x13\xfd":
                    break
                entry = pos + 4 + struct.unpack_from("<I", script, pos)[0]
                for offset, words in signatures.items():
                    start = entry + offset - 0x1e
                    if script[start:start+2*len(words)] == struct.pack("<" + "H"*len(words), *words):
                        hits[offset].append((member, entry))
        for offset, matches in hits.items():
            self.assertEqual(matches, [(868, 0x1e)], hex(offset))

    def test_lua_and_manifests(self):
        # Review new data hooks. Lua has no arbitrary VFS writer. This scan
        # covers direct registrations, not the semantics of arbitrary programs.
        exports = {
            "adventure/checkpoints.lua": {"checkpoint_ids", "checkpoint_site", "checkpoint_tile", "checkpoint_mode"},
            "adventure/rods.lua": {"rod_items", "rod_members", "rod_shortcuts", "rod_codes", "rod_weights"},
            "kanto/systems/field/field_services.lua": {"encounter_grace", "field_margins"},  # added zones only
            "navdex/main.lua": {"item_shortcuts", "item_codes"},  # shortcut 200, item 676
            "visual-effects/field.lua": {"door_travel"},  # only SLID blocks
        }
        # Campaign unlocks are confined to the separate save checked above.
        flags = {"kanto/main.lua": ("runningShoes", "0x963"),
                 "kanto/zones/pallet/starter.lua": ("partyMenu", "0x961"),
                 "kanto/quests/parcel.lua": ("wirelessClub", "0x73")}
        # Campaign-specific unlocks and Hall of Fame use the campaign copy.
        writes = {
            "BadgeSet": {"regions/registry.lua"},
            "GivePokedex": {"scenario-kit/interactions.lua"},
            "NationalDexSet": {"scenario-kit/interactions.lua", "kanto/quests/parcel.lua"},
            "StartGameClear": {"kanto/zones/league/hall_of_fame.lua"},
            "SetMoveReminder": {"kanto/systems/field/field_services.lua"},  # intentional convenience
            "setMapRegions": {"regions/registry.lua"},  # campaign catalog
            "SetPokedexRegions": set(),
            "WorkSet": set(),
        }
        trainers = len(list(members(BLACK / "a/0/9/2")))
        for path in MODS.rglob("*.lua"):
            if "tests" in path.parts:
                continue
            key = path.relative_to(MODS).as_posix()
            src = re.sub(r"--[^\n]*", "", path.read_text())
            if key == "regions/pc.lua":
                # These field commands use temporary operands or skip the native evaluation.
                hooks = re.findall(r'\bMod\.OnScript\s*\(\s*"field"\s*,\s*(\d+)\s*,', src)
                self.assertCountEqual(hooks, ["175", "52", "28"])
                self.assertEqual(len(re.findall(r"\bMod\.OnScript\s*\(", src)), 3)
            else:
                self.assertNotRegex(src, r"\bMod\.OnScript\s*\(", key)
            for call in re.findall(r"\.(\w+)\s*\(", src):
                if call in writes:
                    self.assertIn(key, writes[call], f"{key}: {call}")
            if key == "navdex/main.lua":
                self.assertRegex(src, r"local\s+ITEM\s*=\s*676\b")
                self.assertRegex(src, r"local\s+SHORTCUT\s*=\s*200\b")
            for table in re.findall(r"""Mod\.ExportTable\s*\(\s*["']([^"']+)""", src):
                self.assertIn(table, exports.get(key, ()), key)
            for flag in re.findall(r"\.FlagSet\s*\(\s*([^,]+),", src):
                self.assertIn(key, flags)
                name, value = flags[key]
                self.assertEqual(flag.strip(), name, key)
                self.assertRegex(src, rf"local\s+{name}\s*=\s*{value}\b", key)
            if re.search(r"""Mod\.On\s*\(\s*["']battle\.trainer_mon["']""", src):
                self.assertIn(key, {"trainer-kit/trainer.lua", "kanto/zones/pallet/blue.lua", "kanto/zones/league/champion.lua"})
                self.assertIn("e.trainer_id ~=", src, key)
            for row in re.findall(r"(?:\.StartTrainerDuel|:battle)\s*\(\s*(\d+)\s*[,)]", src):
                self.assertGreaterEqual(int(row), trainers, key)
        for file in MODS.glob("*/eidos_mod.json"):
            manifest = json.loads(file.read_text())
            self.assertFalse(manifest.get("overrides") or manifest.get("rules"), file)
            for declaration in manifest.get("tables", []):
                table, name = declaration.split()
                if table == "field_camera" and file.parent.name == "cinematics":
                    continue  # Intentional camera settings
                if table == "unsellable_items" and file.parent.name == "quality-of-life":
                    rows = [line.partition("#")[0].strip() for line in (file.parent / name).read_text().splitlines()]
                    self.assertEqual([row for row in rows if row], ["677 = 1"])
                    self.assertGreaterEqual(677, len(list(members(BLACK / "a/0/2/4"))))
                    self.assertTrue((file.parent / "a/0/2/4/677").is_file())
                    continue
                self.assertEqual(file.parent.name, "kanto", file)
                self.assertIn(table, {"kanto_centers", "map_markers", "kanto_rods", "kanto_weights", "kanto_shortcuts",
                                      "extra_tm", "trade_items", "shiny_charm", "encounter_grace", "field_margins"})
                for line in (file.parent / name).read_text().splitlines():
                    if not line.partition("#")[0].strip():
                        continue
                    key, value = map(int, line.partition("#")[0].split("="))
                    if table == "extra_tm":
                        self.assertTrue(0 < key <= 386 and 0 < value < (1 << 27), line)
                    elif table == "trade_items":
                        self.assertEqual((key, value), (675, 1))
                    elif table == "shiny_charm":
                        self.assertEqual((key, value), (0, 679))
                        self.assertLessEqual(value, manifest["limit.items"])
                        self.assertTrue((file.parent / "a/0/2/4" / str(value)).is_file())
                    elif table == "kanto_shortcuts":
                        self.assertGreater(key, 25)
                        self.assertGreaterEqual(value, 627)
                    elif table == "kanto_centers":
                        if key > 0:
                            self.assertGreaterEqual(key, 427, line)
                        if key >= -1:
                            self.assertGreaterEqual(value, 427, line)  # interior and town
                        else:
                            self.assertIn(key, (-3, -2))  # coordinates
                    else:
                        self.assertGreaterEqual(key & 65535, 427, line)
                        if table == "kanto_rods":
                            self.assertGreaterEqual(key >> 16, 627)

    def test_sound_and_wasm(self):
        # sdat.txt declarations always append. A flat file replaces the archive.
        with (BLACK / "wb_sound_data.sdat").open("rb") as stream:
            header = stream.read(64)
            info = struct.unpack_from("<I", header, 24)[0]
            stream.seek(info)
            block = stream.read(40)
            self.assertEqual(block[:4], b"INFO")
            for kind, expected in ((0, 2076), (2, 1986), (3, 1986)):
                stream.seek(info + struct.unpack_from("<I", block, 8 + 4*kind)[0])
                self.assertEqual(struct.unpack("<I", stream.read(4))[0], expected)
        for path in MODS.glob("*/wb_sound_data.sdat"):
            self.assertTrue(path.is_dir() and (path / "sdat.txt").is_file(), path)
            for line in (path / "sdat.txt").read_text().splitlines():
                fields = line.split()
                if fields and not fields[0].startswith("#"):
                    self.assertIn(fields[0], ("seq", "wavarc", "bank"))
                    self.assertTrue((path / fields[3]).is_file(), line)
        # Intentional VFS writes to battle palettes by Better Shinies only.
        reviewed = {"quality-of-life/mod.wasm": "e6c01eeab38beb150c3e0f6f6fe5b02b67be4e3e4d2f58c32ed614b847bf34c8"}
        for path in MODS.rglob("*.wasm"):
            data = path.read_bytes()
            if b"vfs_member_set" in data:
                self.assertEqual(hashlib.sha256(data).hexdigest(), reviewed.get(str(path.relative_to(MODS))), path)
