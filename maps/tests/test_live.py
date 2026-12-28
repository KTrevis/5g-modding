"""Run with python3 -m unittest discover -s maps."""
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

from maps.live import digest, publish


class PublishTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.project = self.root / "village"
        self.mod = self.project / "mod"
        self.marker = self.project / "kenon-map.json"
        publish(self.stage("one", "first"), self.project)

    def stage(self, version, terrain):
        path = self.root / version
        (path / "mod").mkdir(parents=True)
        (path / "mod/terrain").write_text(terrain)
        (path / "mod/events").write_text("empty")
        (path / "mod/kenon.json").write_text('{"rom":"/local/game.nds"}')
        (path / "zones.json").write_text(version)
        return path

    def test_publish_to_mod_directory(self):
        workspace = self.root / "maps"
        workspace.mkdir()
        (workspace / "mod-name").write_text("kanto\n")
        target = self.root / "mods/kanto"
        publish(self.stage("a", "initial"), workspace)
        (target / "new-game.txt").write_text("431")
        (target / "new-game-flyover.txt").write_text("431 428 -2 17 11 5 -4 -3")
        publish(self.stage("b", "edited"), workspace)
        self.assertFalse((workspace / "mod").exists())
        self.assertFalse(target.is_symlink())
        self.assertTrue((target / "kenon-map.json").is_file())
        self.assertEqual((target / "terrain").read_text(), "edited")
        self.assertEqual((target / "new-game.txt").read_text(), "431")
        self.assertEqual((target / "new-game-flyover.txt").read_text(), "431 428 -2 17 11 5 -4 -3")
        self.assertEqual((workspace / "zones.json").read_text(), "b")
        (workspace / "mod-name").write_text("../outside")
        with self.assertRaisesRegex(ValueError, "mod name"):
            publish(self.stage("c", "bad"), workspace)

    def test_kanto_packs_follow_publication(self):
        workspace = self.root / "maps"
        workspace.mkdir()
        (workspace / "mod-name").write_text("kanto\n")
        packs = self.root / "assets/heartgold/packs.sha256"
        packs.parent.mkdir(parents=True)
        terrain = self.root / "mods/kanto/terrain"
        with patch("maps.live.ROOT", self.root.resolve()):
            packs.write_text("stale  terrain\n")
            publish(self.stage("a", "initial"), workspace)
            self.assertEqual(packs.read_text(), f"{digest(terrain)}  terrain\n")
            packs.write_text("stale  terrain\n")
            same = self.stage("b", "initial")
            (same / "zones.json").write_text("a")
            publish(same, workspace)
            self.assertEqual(packs.read_text(), f"{digest(terrain)}  terrain\n")
            # Players keep the imported pack. A generator produces the new one.
            recipes = self.root / "updates/generators/recipes.json"
            recipes.parent.mkdir(parents=True)
            recipes.write_text('{"room": {"output": "terrain"}}')
            packs.write_text("distributed  terrain\n")
            publish(self.stage("d", "initial"), workspace)
            self.assertEqual(packs.read_text(), "distributed  terrain\n")
            packs.write_text("stale  missing\n")
            with self.assertRaisesRegex(ValueError, "Missing HeartGold pack"):
                publish(self.stage("c", "edited"), workspace)
            self.assertEqual(terrain.read_text(), "initial")
            self.assertEqual(packs.read_text(), "stale  missing\n")

    def test_keep_manual_changes(self):
        before = self.marker.read_bytes()
        (self.mod / "events").write_text("trainer")
        (self.mod / "other").write_text("user")
        publish(self.stage("two", "second"), self.project)
        self.assertEqual((self.mod / "terrain").read_text(), "second")
        self.assertEqual((self.mod / "events").read_text(), "trainer")
        self.assertEqual((self.mod / "other").read_text(), "user")
        self.assertEqual((self.mod / "kenon.json").read_text().strip(), "{}")
        self.assertNotEqual(self.marker.read_bytes(), before)

    def test_conflict_prevents_partial_publish(self):
        before = self.marker.read_bytes()
        (self.mod / "terrain").write_text("manual")
        with self.assertRaisesRegex(ValueError, "Conflict"):
            publish(self.stage("two", "second"), self.project)
        self.assertEqual((self.mod / "terrain").read_text(), "manual")
        self.assertEqual((self.project / "zones.json").read_text(), "one")
        self.assertEqual(self.marker.read_bytes(), before)

    def test_remove_only_unmodified_optional_packs(self):
        stage = self.stage("custom", "first")
        pack = Path("a/0/1/4/94")
        (stage / "mod" / pack).parent.mkdir(parents=True)
        (stage / "mod" / pack).write_text("textures")
        publish(stage, self.project)
        dest = self.mod / pack
        dest.write_text("manual")
        with self.assertRaisesRegex(ValueError, "Conflict"):
            publish(self.stage("conflict", "second"), self.project)
        self.assertEqual(dest.read_text(), "manual")
        dest.write_text("textures")
        publish(self.stage("default", "second"), self.project)
        self.assertFalse(dest.exists())

    def test_missing_map_keeps_published_project(self):
        before = self.marker.read_bytes()
        stage = self.stage("two", "second")
        (stage / "mod/terrain").unlink()
        with self.assertRaisesRegex(ValueError, "Missing plan"):
            publish(stage, self.project)
        self.assertEqual((self.mod / "terrain").read_text(), "first")
        self.assertEqual(self.marker.read_bytes(), before)
