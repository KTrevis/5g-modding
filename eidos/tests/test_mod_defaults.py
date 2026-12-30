"""Check mod defaults at the launcher boundary without starting the game."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]


class ModDefaultsTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory(prefix="profile defaults ")
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.settings = self.root / "profiles/play/settings.ini"
        self.preset = ROOT / "mods/quality-of-life"

    def launch(self, *mods):
        env = dict(os.environ, GAME="/usr/bin/true", SAVE="", EIDOS_WINDOW_HIDDEN="1")
        subprocess.run([ROOT / "eidos/tools/play-mods.sh", ";".join(map(str, mods))],
                       cwd=self.root, env=env, check=True)

    def test_hidden_save_skips_first_run_prompts_without_preset(self):
        game = self.root / "game"
        game.write_text('#!/bin/sh\ncat "$TMPDIR"/eidos-mods.*/settings.ini > observed\n')
        game.chmod(0o755)
        save = self.root / "demo.sav"
        save.write_bytes(b"demo")
        env = dict(os.environ, GAME=str(game), SAVE=str(save), TMPDIR=str(self.root), EIDOS_WINDOW_HIDDEN="1")
        subprocess.run([ROOT / "eidos/tools/play-mods.sh", ROOT / "mods/regions"],
                       cwd=self.root, env=env, check=True)
        text = (self.root / "observed").read_text()
        self.assertIn("ui_theme = kosmos", text)
        self.assertIn("battle_models = 2", text)
        self.assertNotIn("run_mode", text)
        self.assertFalse(self.settings.exists())

    def test_launcher_leaves_profile_defaults_to_the_engine(self):
        self.launch(self.preset)
        self.assertFalse(self.settings.exists())
        custom = "[controls]\nrun_mode = hold\nfast_forward_speed = max\n"
        self.settings.write_text(custom)
        self.launch(self.preset)
        self.assertEqual(self.settings.read_text(), custom)


if __name__ == "__main__":
    unittest.main()
