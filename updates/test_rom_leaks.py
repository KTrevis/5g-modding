"""Browser import publication checks. No ROM needed, except for the local build."""
import json
from pathlib import Path
import re
import struct
import unittest

import rom_leaks

ROOT = Path(__file__).resolve().parents[1]
IMPORT = ROOT / "build-web/import"
SHEET = rom_leaks.PNG + struct.pack(">I", 13) + b"IHDR" + bytes(13)
MODEL = b"BMD0\xff\xfe\x02\x00" + struct.pack("<IHH", 64, 16, 1) + bytes(48)


def patch(diff, extra):
    return struct.pack("<II", 0, len(diff)) + diff + extra


class RomLeakTests(unittest.TestCase):
    def rejects(self, message, files, patches=()):
        with self.assertRaisesRegex(ValueError, message):
            rom_leaks.check(files, patches)

    def test_png_in_a_patch(self):
        self.rejects("overworld has 1 PNG", {"overworld": patch(bytes(8), SHEET)}, ["overworld"])

    def test_nitro_resource(self):
        self.rejects("casino has 1 BMD0", {"casino": patch(bytes(8), MODEL)}, ["casino"])

    def test_known_fragments_cannot_grow(self):
        rom_leaks.check({"graphics": patch(bytes(8), SHEET * 4)}, ["graphics"])
        self.rejects("graphics has 5 PNG", {"graphics": patch(bytes(8), SHEET * 5)}, ["graphics"])

    def test_patch_without_rom_match(self):
        self.rejects("new copies nothing", {"new": patch(b"", b"compressed")}, ["new"])

    def test_programs_may_name_formats(self):
        rom_leaks.check({"tool.wasm": b"\0asm" + rom_leaks.PNG + b"\0BTX0\0NARC\0RGCN\xff\xfe\x01\x01\0"})
        rom_leaks.check({"tool.wasm": b"\0asm" + MODEL.replace(struct.pack("<I", 64), bytes(4), 1)})
        self.rejects("tool.wasm has 1 PNG", {"tool.wasm": b"\0asm" + SHEET})
        self.rejects("tool.wasm has 1 BMD0", {"tool.wasm": b"\0asm" + MODEL})

    def test_every_heartgold_sheet_has_a_generator(self):
        table = (ROOT / "mods/kanto/eidos/tables/overworld.txt").read_text()
        members = set(re.findall(r"^\s*\w+\s*=\s*hgss:(\d+)\b", table, re.M))
        jobs = json.loads((ROOT / "updates/generators/recipes.json").read_bytes()).values()
        self.assertTrue(members)
        self.assertLessEqual({f"hgss/overworld/{member}.png" for member in members}, {job["output"] for job in jobs})
        self.assertLessEqual(len(jobs), 256)

    @unittest.skipUnless((IMPORT / "manifest.json").is_file(), "run eidos/web/prepare_import.py first")
    def test_local_build(self):
        recipe = json.loads((IMPORT / "manifest.json").read_bytes())
        self.assertNotIn("overworld", recipe["resources"])
        self.assertFalse([name for name in recipe["files"] if name.startswith("hgss/")])
        rom_leaks.check({name: (IMPORT / name).read_bytes() for name in recipe["resources"]}, recipe["sources"])


if __name__ == "__main__":
    unittest.main()
