"""Offline cross-checks against the verified IPKJ cache and original converter."""
from collections import Counter
import csv
import json
from pathlib import Path
import unittest
import zipfile

import nitro3d

HERE = Path(__file__).resolve().parent
RAW = HERE.parents[1] / "extract/heartgold/raw"
REFERENCE = HERE.parent / "models/hgss/heartgold-jp.zip"


class NitroTests(unittest.TestCase):
    def test_native_assets(self):
        assets = dict(nitro3d.iter_assets(RAW))
        self.assertEqual(len(assets), 4132)
        self.assertEqual(len(nitro3d.extra_assets(RAW)), 34)
        self.assertEqual(Counter(Path(k).suffix for k in assets), {
            ".nsbmd": 2226, ".nsbtx": 1157, ".nsbca": 295, ".nsbtp": 193,
            ".nsbta": 192, ".nsbma": 65, ".nsbva": 4,
        })
        with zipfile.ZipFile(REFERENCE) as reference, (HERE / "library.tsv").open() as stream:
            for row in csv.DictReader(stream, delimiter="\t"):
                name = f"hgss/3d/{row['source']}/{row['member']}{Path(row['file']).suffix}"
                self.assertEqual(assets[name], reference.read(row["file"]), name)

    def test_stable_ids(self):
        index = json.loads(nitro3d.metadata(RAW)["hgss/3d/index.json"])
        self.assertEqual(len(index), 4132)
        self.assertEqual(index["hgss/3d/a/0/4/0/215.nsbmd"]["model"], 0xc000 + 215)
        self.assertEqual(index["hgss/3d/a/1/4/8/88.nsbmd"]["model"], 0xd000 + 88)
        self.assertNotIn("model", index["hgss/3d/a/0/4/0/271.nsbmd"])
        self.assertEqual(len({r["model"] for r in index.values() if "model" in r}), 558)
        terrain = {r["terrain"]: r["textures"] for r in index.values() if "terrain" in r}
        self.assertEqual(len(terrain), 106)
        self.assertEqual(sum(terrain.values()), 3658)
        self.assertEqual(terrain["hg000_"], 9)

    def test_reject_invalid_range(self):
        data = (RAW / "data/crystal.nsbmd").read_bytes()
        with self.assertRaises(ValueError):
            nitro3d._container_size(data, 0, 16, "0.nsbmd")
        with self.assertRaises(ValueError):
            nitro3d._container_size(data, 0, len(data), "0.nsbtx")


if __name__ == "__main__":
    unittest.main()
