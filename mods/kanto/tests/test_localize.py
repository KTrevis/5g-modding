"""Run with python3 mods/kanto/tests/test_localize.py."""
from pathlib import Path
import shutil
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import localize


class CatalogTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.base = localize.check(localize.ROOT)
        self.catalog = self.root / "strings.fr.txt"
        self.banks = self.root / "a/0/0/2"
        shutil.copytree(localize.ROOT / "a/0/0/2", self.banks)

    def test_partial_translation(self):
        self.catalog.write_text("intro.1_yo_2_gramps_isnt_around = {2}, hello! — {1}\n"
                                "msg.44.33 = Greetings!{BE01}\nmsg.44.34 =\n")
        localize.export(self.root, self.base, "fr", True)
        path = self.banks / "44.fr.msg"
        self.assertEqual(path.read_text(), localize.HEADER + "33 = Greetings!{BE01}\n")
        localize.export(self.root, self.base, "fr", False)
        self.catalog.write_text("")
        localize.export(self.root, self.base, "fr", True)
        self.assertFalse(path.exists())
        self.assertEqual(localize.read(self.banks / "44.msg")["33"], self.base["msg.44.33"])

    def test_invalid_translations(self):
        for line in ("msg.44.0 = Hello", "msg.44.33 = Hello", "intro.1_yo_2_gramps_isnt_around = {2}",
                     "trainer.empty = A\ntrainer.empty = B"):
            with self.subTest(line=line), self.assertRaises(ValueError):
                self.catalog.write_text(line)
                localize.export(self.root, self.base, "fr", True)

    def test_preserve_manual_file(self):
        path = self.banks / "44.fr.msg"
        path.write_text("33 = Greetings!{BE01}\n")
        self.catalog.write_text("")
        with self.assertRaises(ValueError):
            localize.export(self.root, self.base, "fr", True)
        self.assertEqual(path.read_text(), "33 = Greetings!{BE01}\n")


if __name__ == "__main__":
    unittest.main()
