"""Offline tests for the portable IPKJ library. Run after ./game-assets prepare."""
from collections import Counter
from functools import lru_cache
from io import BytesIO
import json
from pathlib import Path
import unittest

from ndspy.narc import NARC
import numpy as np
from PIL import Image

import sprite_library as sprites
from narc import decompress_lz77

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
        texture = portraits.decompress_lz11(assets[portraits.BATTLE / "729"])
        packed = np.frombuffer(texture, np.uint8, 16384, 48)
        atlas = np.stack((packed & 15, packed >> 4), axis=1).reshape(128, 256)
        source = files("a/0/5/8")[545]
        for i in range(3):
            expected = portraits.cells(source[3200*i:], False, False)
            np.testing.assert_array_equal(atlas[:80, i*80:(i+1)*80], expected)
        self.assertFalse(atlas[80:].any())
        self.assertFalse(atlas[:, 240:].any())

    def test_rocket_executives(self):
        portraits = sprites.portraits
        assets = dict(portraits.executives(files))
        for name, member in (("ariana", 175), ("archer", 176), ("petrel", 244)):
            self.assertEqual(assets[Path(f"mods/kanto/sprites/rocket-{name}.png")],
                             self.outputs[f"hgss/overworld/{member}.png"])
        for source, base, dx in ((580, 96, 0), (570, 104, -13), (590, 112, 3)):
            texture = portraits.decompress_lz11(assets[portraits.BATTLE / str(base + 1)])
            packed = np.frombuffer(texture, np.uint8, 16384, 48)
            image = np.stack((packed & 15, packed >> 4), axis=1).reshape(128, 256)
            bank = files("a/0/5/8")
            original = sprites.first_cell(bank[source], bank[source + 2], False)
            for x in (0, 80, 160):
                np.testing.assert_array_equal(image[:80, x:x+80], np.roll(original, dx, axis=1))
            self.assertEqual(assets[portraits.BATTLE / str(base + 7)],
                             self.outputs[f"hgss/battle/{source}/7"])
        texture = portraits.decompress_lz11(assets[portraits.VS / "5"])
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
