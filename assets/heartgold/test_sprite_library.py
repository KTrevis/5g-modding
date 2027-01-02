"""Offline tests for the portable IPKJ library. Run after ./scripts/assets/game-assets prepare."""
from collections import Counter
from functools import lru_cache
from io import BytesIO
import json
from pathlib import Path
import unittest

from ndspy.narc import NARC
import numpy as np
from PIL import Image

import portraits
import sprite_library as sprites
from narc import decompress_lz11, decompress_lz77

RAW = Path(__file__).resolve().parents[2] / "extract/heartgold/raw"


@lru_cache(None)
def files(archive):
    return NARC((RAW / archive).read_bytes()).files


class TestSpriteLibrary(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.outputs = dict(sprites.generate(files))
        cls.index = json.loads(cls.outputs["hgss/sprites.json"])

    def test_billboards(self):
        rows = self.index["overworld"]
        self.assertEqual(set(rows), {str(i) for i, b in enumerate(files("a/0/8/1"))
                                     if b.startswith(b"BTX0")})
        self.assertEqual(Counter(r["mode"] for r in rows.values()),
                         {"walk": 175, "follower": 574, "still": 83})
        for i, row in rows.items():
            png = Image.open(BytesIO(self.outputs[f"hgss/overworld/{i}.png"]))
            self.assertEqual(png.mode, "P")
            self.assertEqual(png.info["transparency"], 0)
            self.assertLess(png.getextrema()[1], 16)
            self.assertEqual(png.size, {13: (384, 32), 108: (32, 32), 4096: (256, 32),
                                        4335: (384, 64)}[row["like"]])

    def test_local_walkers_match_library(self):
        mod = RAW.parents[2] / "mods/kanto"
        table = (mod / "eidos/tables/overworld.txt").read_text()
        self.assertIn("0x3123 = hgss:59 like 0x0D", table.splitlines())
        self.assertEqual(self.index["overworld"]["59"]["like"], 13)
        # The generator writes the same indices and colours without compression.
        for member in (59, 115, 116, 141, 187):
            sheet = f"hgss/overworld/{member}.png"
            local, library = (Image.open(BytesIO(data)) for data in ((mod / sheet).read_bytes(), self.outputs[sheet]))
            self.assertEqual(local.size, library.size)
            self.assertEqual(local.tobytes(), library.tobytes())
            self.assertEqual(local.getpalette(), library.getpalette())
            self.assertEqual(local.convert("RGBA").tobytes(), library.convert("RGBA").tobytes())

    def test_pwt_battle_portraits(self):
        import black2
        import hashlib

        root = RAW.parents[2]
        original = NARC((root / "extract/black/raw/a/0/7/2").read_bytes())
        targets = {760: 102, 768: 103, 776: 104, 784: 105, 800: 106, 808: 107,
                   816: 108, 848: 138, 856: 137, 896: 187, 928: 139}
        self.assertLessEqual(len(original.files), min(targets))
        self.assertEqual(len(black2.JOBS), 8 * len(targets))
        self.assertEqual(len(black2.OUTPUTS), len(black2.JOBS))
        for job in black2.JOBS:
            member = int(Path(job["output"]).name)
            self.assertEqual(job["output"], f"a/0/7/2/{member}")
            index = targets[member - member % 8] * 8 + member % 8
            self.assertEqual(job["inputs"], [f"u32/{index}", "rom/black2/418"])
            data = (root / "mods/kanto" / job["output"]).read_bytes()
            self.assertEqual(len(data), job["limit"])
            self.assertEqual(hashlib.sha256(data).hexdigest(), job["sha256"])

    def test_young_trainer_portraits(self):
        root = RAW.parents[2]
        bank = files("a/0/5/8")
        # Bug Catcher, Camper and Youngster
        for first, picture, member in ((f, p, m) for f, p in ((936, 30), (944, 20), (952, 10)) for m in range(8)):
            source = dict(sprites.trainer(bank, picture, False))
            data = (root / f"mods/kanto/a/0/7/2/{first + member}").read_bytes()
            if member in (0, 1):
                self.assertEqual(decompress_lz11(data), decompress_lz77(source[member]))
            elif member == 7:
                self.assertEqual(data, source[7])
            else:
                self.assertEqual(data, portraits.rig()[member])

    def test_walk_directions(self):
        source = files("a/0/8/1")[165]
        start = 20 + sprites.u32(source, 40)
        png = Image.open(BytesIO(self.outputs["hgss/overworld/165.png"]))
        for direction, idle in enumerate((0, 9, 2, 4)):
            x = direction * 96
            pixels = np.asarray(png.crop((x, 0, x+32, 32))).flatten()
            self.assertEqual((pixels[::2] | pixels[1::2] << 4).tobytes(),
                             source[start+512*idle:start+512*(idle+1)])

    def test_red_kanto(self):
        portraits = sprites.portraits
        assets = dict(portraits.generate(files))
        self.assertEqual(assets[Path("mods/kanto/sprites/rival-red.png")],
                         self.outputs["hgss/overworld/170.png"])
        # Red keeps his HGSS walk cycle, while his full battle set comes from PWT.
        for member in range(896, 904):
            self.assertNotIn(portraits.BATTLE / str(member), assets)

    def test_rocket_executives(self):
        portraits = sprites.portraits
        assets = dict(portraits.executives(files))
        for name, member in (("ariana", 175), ("archer", 176), ("petrel", 244)):
            self.assertEqual(assets[Path(f"mods/kanto/sprites/rocket-{name}.png")],
                             self.outputs[f"hgss/overworld/{member}.png"])
        for source, base, dx in ((580, 904, 0), (570, 912, -13), (590, 920, 3)):
            texture = portraits.decompress_lz11(assets[portraits.BATTLE / str(base + 1)])
            packed = np.frombuffer(texture, np.uint8, 16384, 48)
            image = np.stack((packed & 15, packed >> 4), axis=1).reshape(128, 256)
            bank = files("a/0/5/8")
            original = sprites.first_cell(bank[source], bank[source + 2], False)
            np.testing.assert_array_equal(image[:80, :80], np.roll(original, dx, axis=1))
            self.assertEqual(assets[portraits.BATTLE / str(base + 7)],
                             self.outputs[f"hgss/battle/{source}/7"])
        texture = portraits.decompress_lz11(assets[portraits.VS / "80"])
        packed = np.frombuffer(texture, np.uint8, 8192, 48)
        indices = np.stack((packed & 15, packed >> 4), axis=1)
        image = indices.reshape(16, 16, 8, 8).transpose(0, 2, 1, 3).reshape(128, 128)[:64]
        for section, colour in zip(np.array_split(image, 3, axis=1), (1, 9, 4)):
            self.assertTrue(np.any(section == colour))

    def test_portraits(self):
        self.assertEqual(self.index["battle"], list(range(0, 645, 5)))
        self.assertEqual(len(self.index["vs"]), 29)
        for kind, sizes, palette in (("battle", {0: 3248, 1: 16448}, 7),
                                     ("vs", {0: 8256}, 22)):
            for source in self.index[kind]:
                root = f"hgss/{kind}/{source}/"
                self.assertEqual(self.outputs[root + str(palette)][:4], b"RLCN")
                for offset, size in sizes.items():
                    raw = decompress_lz77(self.outputs[root + str(offset)])
                    self.assertEqual(raw[:4], b"RGCN")
                    self.assertEqual(len(raw), size)

    def test_standard_and_reversed_cells(self):
        for source in (230, 515):
            bank = files("a/0/5/8")
            image = sprites.first_cell(bank[source], bank[source+2], False)
            np.testing.assert_array_equal(image, sprites.portraits.cells(bank[source], False, False))
        bank = files("a/1/0/9")
        image = sprites.first_cell(bank[239], bank[240], True)
        np.testing.assert_array_equal(image[:64, 16:112], sprites.portraits.cells(bank[239], True, True))


if __name__ == "__main__":
    unittest.main()
