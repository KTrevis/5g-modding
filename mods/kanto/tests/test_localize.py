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
        shutil.copy(localize.ROOT / "languages.txt", self.root)
        shutil.copy(localize.ROOT / "kanto.dex", self.root)
        self.catalog = self.root / "strings.fr.txt"
        self.banks = self.root / "a/0/0/2"
        shutil.copytree(localize.ROOT / "a/0/0/2", self.banks)

    def test_kanto_machine_numbers(self):
        tables = localize.ROOT / "eidos/tables"
        items = localize.read(tables / "machine_items.txt")
        moves = localize.read(tables / "machine_moves.txt")
        self.assertEqual(items.keys(), moves.keys())
        self.assertEqual(len(items), len(set(items.values())))
        for machine, item in items.items():
            with self.subTest(machine=machine):
                self.assertGreaterEqual(int(machine.removeprefix("TM")), 96)
                # The bag appends the localized move name to the item name.
                self.assertEqual(self.base[f"msg.54.{item}"], machine)
                self.assertTrue(self.base[f"msg.279.{item}"].startswith(f"a {machine} ("))
                self.assertTrue(self.base[f"msg.280.{item}"].startswith(f"{machine}s ("))

    def test_regional_pc(self):
        (self.root / "islands.dex").write_text("ISLANDS\nISLANDS DEX\n25 501 6\n")
        strings = {**self.base, "region.islands": "Islands", "pc.islands.storage": "Ada's PC",
                   "pc.islands.report": "Elm: {1}", "pc.islands.unavailable": "Try later."}
        messages, profiles = localize.pc_bank(self.root, strings)
        self.assertIn('["islands"] = {start=41, species={25,501,6}}', profiles)
        self.assertIn('["kanto"] = {start=47,', profiles)
        self.assertIn("46 = Elm: Islands" + r"\nCaught: 3 of 3", messages)
        self.assertIn("49 = Oak: Kanto Pokédex" + r"\nCaught: 0 of 151", messages)
        localize.sync(localize.ROOT, self.base)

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

    def test_language_fallback_and_removal(self):
        for path in self.banks.glob("*.it.msg"):
            path.unlink()
        english = (self.banks / "44.msg").read_bytes()
        italian = self.root / "strings.it.txt"
        italian.write_text("msg.44.33 = Ciao!{BE01}\n")
        active = localize.sync(self.root, self.base, True)
        self.assertEqual(active, {"en": "en", "it": "it", "fr": "en", "de": "en", "es": "en"})
        self.catalog.write_text("msg.44.33 = Bonjour !{BE01}\n")
        self.assertEqual(localize.sync(self.root, self.base, True)["fr"], "fr")
        self.catalog.unlink()
        with self.assertRaisesRegex(ValueError, "--sync"):
            localize.sync(self.root, self.base)
        self.assertEqual(localize.sync(self.root, self.base, True)["fr"], "en")
        self.assertFalse((self.banks / "44.fr.msg").exists())
        self.assertEqual(localize.read(self.banks / "44.it.msg")["33"], "Ciao!{BE01}")
        self.assertEqual((self.banks / "44.msg").read_bytes(), english)

    def test_campaign_languages(self):
        path = self.root / "languages.txt"
        path.write_text("de = Deutsch\npt = Português\nes = Español\n")
        (self.root / "strings.pt.txt").write_text("msg.44.33 = Olá!{BE01}\n")
        active = localize.sync(self.root, self.base, True)
        self.assertEqual(active, {"de": "de", "pt": "pt", "es": "de"})
        self.assertEqual(localize.read(self.banks / "44.pt.msg")["33"], "Olá!{BE01}")
        for invalid in ("", "pt = ", "por = Portuguese", "pt = PT\npt = PT", "pt = " + "é" * 32):
            with self.subTest(invalid=invalid), self.assertRaises(ValueError):
                path.write_text(invalid)
                localize.languages(self.root)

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
