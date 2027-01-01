"""The cache can be tested without a game dump or a graphical session."""
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

from assets.heartgold import cache


class AssetCache(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.shared = self.root / "shared"
        self.shared.mkdir()
        changed = patch.multiple(cache, CACHE=self.shared, ROOT=self.root, LOCAL=self.root / "extract")
        changed.start()
        self.addCleanup(changed.stop)

    def test_incomplete_cache_recovery(self):
        dest = self.shared / "prepared"
        calls = []

        def generate(stage):
            calls.append(1)
            stage.mkdir()
            (stage / "sample").write_bytes(b"asset")

        cache.build(dest, generate)
        cache.build(dest, generate)
        self.assertEqual(len(calls), 1)
        (dest / "sample").unlink()
        cache.build(dest, generate)
        self.assertEqual(len(calls), 2)
        self.assertEqual((dest / "sample").read_bytes(), b"asset")

    def test_preserve_edits_and_repair_missing_files(self):
        staged = self.shared / "generated"
        staged.mkdir()
        (staged / "sample").write_bytes(b"asset")
        (staged / ".complete.json").write_text(json.dumps({"sample": 5}))
        cache.LOCAL.mkdir()
        cache.install(staged, {})
        dest = self.root / "sample"
        self.assertEqual(dest.read_bytes(), b"asset")
        dest.write_bytes(b"local edit")
        cache.install(staged, {})
        self.assertEqual(dest.read_bytes(), b"local edit")
        self.assertEqual((staged / "sample").read_bytes(), b"asset")
        dest.unlink()
        cache.install(staged, {})
        self.assertEqual(dest.read_bytes(), b"asset")

    def test_failed_build_preserves_previous_version(self):
        dest = self.shared / "prepared"
        dest.mkdir()
        (dest / "sample").write_bytes(b"original")

        def fail(stage):
            stage.mkdir()
            raise ValueError("incomplete")

        with self.assertRaises(ValueError):
            cache.build(dest, fail)
        self.assertEqual((dest / "sample").read_bytes(), b"original")

    def test_headless_missing_rom(self):
        with patch.dict(cache.os.environ, {"EIDOS_WINDOW_HIDDEN": "1"}, clear=True):
            with self.assertRaisesRegex(ValueError, "HeartGold"):
                cache.choose_rom()
