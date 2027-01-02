"""Offline Kanto library checks using the read-only local game-assets cache."""
import hashlib
import json
from pathlib import Path
import sys
import tempfile
import unittest

import heartgold_index
import model_patches

ROOT = Path(__file__).resolve().parents[1]
HG = ROOT / "assets/heartgold"
RAW = ROOT / "extract/heartgold/raw"
sys.path.insert(0, str(HG))
import ndspy.narc


class LibraryTests(unittest.TestCase):
    def test_building_pack_delta(self):
        import bsdiff4.core
        import struct

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp).resolve()
            (root / "extract").symlink_to(ROOT / "extract", target_is_directory=True)
            folder = root / "assets/heartgold"
            folder.mkdir(parents=True)
            recipes = root / "updates/generators/recipes.json"
            recipes.parent.mkdir(parents=True)
            recipes.write_text("{}")
            member = "a/2/2/9/74"
            original = (root / "extract/heartgold/kanto/mods/kanto" / member).read_bytes()
            digest = hashlib.sha256(original)
            (folder / "packs.sha256").write_text(f"{digest.hexdigest()}  {member}\n")
            compiled = root / "compiled/mod"
            path = compiled / member
            path.parent.mkdir(parents=True)
            modified = bytearray(original)
            modified[len(modified) // 2] ^= 1
            path.write_bytes(modified)
            self.assertEqual(model_patches.generate(root, compiled), 1)
            (name, payload), = model_patches.package_files(root)
            self.assertEqual(name, f"mods/kanto/hgss-patches/{member}.{hashlib.sha256(payload).hexdigest()}")
            self.assertEqual(payload[:32], digest.digest())
            self.assertEqual(payload[32:64], hashlib.sha256(modified).digest())
            a, b = struct.unpack_from("<II", payload, 64)
            blocks = payload[72:]
            self.assertEqual(bsdiff4.core.patch(original, blocks[:a], blocks[a:a+b], blocks[a+b:]), modified)
            path.write_bytes(original)
            self.assertEqual(model_patches.generate(root, compiled), 0)
            self.assertEqual(list(model_patches.package_files(root)), [])

    def test_library_edits(self):
        import bsdiff4.core
        import struct
        from PIL import Image
        from io import BytesIO
        import sprite_library

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp).resolve()
            (root / "eidos").symlink_to(ROOT / "eidos", target_is_directory=True)
            edit = root / "edits/hgss/overworld/165.png"
            edit.parent.mkdir(parents=True)
            source, _ = sprite_library.overworld(ndspy.narc.NARC((RAW / "a/0/8/1").read_bytes()).files[165])
            image = Image.open(BytesIO(source))
            image.putpixel((0, 0), 1)
            image.save(edit)
            self.assertEqual(model_patches.generate_assets(root, root / "edits"), 1)
            (name, payload), = model_patches.package_files(root)
            self.assertTrue(name.startswith(model_patches.PREFIX + "hgss/overworld/165.png."))
            self.assertEqual(payload[:32], hashlib.sha256(source).digest())
            a, b = struct.unpack_from("<II", payload, 64)
            blocks = payload[72:]
            self.assertEqual(bsdiff4.core.patch(source, blocks[:a], blocks[a:a+b], blocks[a+b:]), edit.read_bytes())
            model_patches.save(root / model_patches.ASSETS, {})
            self.assertEqual(list(model_patches.package_files(root)), [])

    def test_archive_members(self):
        index = json.loads(heartgold_index.build())
        self.assertEqual(len(index), 511)
        for i, item in enumerate(index):
            self.assertEqual(item["id"], i)
            data = (RAW / item["path"]).read_bytes()
            if data.startswith(b"NARC"):
                spans = item["members"]
                members = ndspy.narc.NARC(data).files
                self.assertEqual(len(spans), len(members))
                for (offset, size), member in zip(spans, members):
                    self.assertEqual(data[offset:offset+size], member)
            if data.startswith(b"SDAT"):
                self.assertTrue(item["members"])
                for offset, size in item["members"]:
                    self.assertEqual(len(data[offset:offset+size]), size)

if __name__ == "__main__":
    unittest.main()
