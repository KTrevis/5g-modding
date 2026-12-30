"""Resolve only mandatory source libraries, with explicit selections taking priority."""
import json
from pathlib import Path
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "eidos/tools"))
from resolve_mods import resolve


class Resolver(unittest.TestCase):
    def setUp(self):
        work = tempfile.TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.root = Path(work.name)
        self.mods = self.root / "mods"

    def mod(self, folder, **fields):
        path = self.mods / folder
        path.mkdir(parents=True)
        (path / "eidos_mod.json").write_text(json.dumps({"id": folder, **fields}))
        return path

    def test_local_closure(self):
        base = self.mod("base", library="lua")
        self.mod("optional", library="lua")
        middle = self.mod("middle", library="lua", dependencies=["base"], luaImports={"optional": "*"})
        probe = self.mod("probe", dependencies=["middle", "base"])
        self.assertEqual(resolve([probe], self.mods), [base, middle, probe])
        alias = self.mod("override", id="base", library="lua")
        self.assertEqual(resolve([probe, alias], self.mods), [alias, middle, probe])
        with self.assertRaisesRegex(ValueError, "ambiguous"):
            resolve([probe], self.mods)
        with self.assertRaisesRegex(ValueError, "duplicate"):
            resolve([base, alias], self.mods)

    def test_cycles_and_explicit_mods(self):
        a = self.mod("a", library="lua", dependencies=["b"])
        self.mod("b", library="lua", dependencies=["a"])
        with self.assertRaisesRegex(ValueError, "a -> b -> a"):
            resolve([a], self.mods)
        self.mod("other", lua="main.lua")
        game = self.mod("game", dependencies=["other"])
        with self.assertRaisesRegex(ValueError, "missing dependency other"):
            resolve([game], self.mods)

    def test_order_and_mixed_manifest(self):
        self.mod("late", order=1, library="lua")
        self.mod("mixed", library="lua", code="native")
        with self.assertRaisesRegex(ValueError, "later load order"):
            resolve([self.mod("early", dependencies=["late"])], self.mods)
        with self.assertRaisesRegex(ValueError, "missing dependency"):
            resolve([self.mod("demo", dependencies=["mixed"])], self.mods)

    def test_training(self):
        training = ROOT / "eidos/tests/fixtures/training"
        paths = resolve([training], ROOT / "mods")
        self.assertEqual({p.name for p in paths},
                         {"training", "trainer-kit", "battle-kit", "actors", "scenario-kit"})
        self.assertEqual(paths[-1], training)


if __name__ == "__main__":
    unittest.main()
