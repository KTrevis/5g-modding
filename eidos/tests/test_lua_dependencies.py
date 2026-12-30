"""Load real and synthetic campaigns through the desktop Lua runtime."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

if __package__:
    from .lua_fixtures import MODS, make_mod
else:
    from lua_fixtures import MODS, make_mod

HERE = Path(__file__).resolve().parent
PREVIEW = Path(os.environ.get("EIDOS_LUA_PREVIEW", HERE.parent / "build-sdk/engine/lua_ui/lua_ui_preview"))


class LuaDependencies(unittest.TestCase):
    def setUp(self):
        work = tempfile.TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.root = Path(work.name)

    def library(self, name, source, **imports):
        path = self.root / name
        path.mkdir()
        (path / "eidos_mod.json").write_text(json.dumps({
            "id": name, "library": "lua", "version": "1.2.3", "order": -100,
            "luaImports": imports,
        }))
        (path / "api.lua").write_text(source)
        return path

    def check(self, *paths, error=None):
        result = subprocess.run([PREVIEW, "--check", *paths], capture_output=True, text=True)
        log = result.stdout + result.stderr
        if error:
            self.assertNotEqual(result.returncode, 0, log)
            self.assertIn(error, log)
        else:
            self.assertEqual(result.returncode, 0, log)
            self.assertNotIn("Lua error", log)

    def test_isolated_campaign(self):
        self.check(*(MODS / name for name in ("actors", "battle-kit", "scenario-kit", "trainer-kit")),
                   HERE / "fixtures/training")

    def test_academy(self):
        campaign = HERE / "fixtures/academy"
        libraries = json.loads((campaign / "eidos_mod.json").read_text())["dependencies"]
        self.check(*(MODS / name for name in libraries), campaign)

    def test_independent_modules(self):
        probe = make_mod(self.root, dependencies=["scenario-kit", "adventure"], source="""
            assert(require("mods.scenario-kit.scene").run)
            assert(require("mods.adventure.fishing"))
            assert(not Mod.Loaded["mods.scenario-kit.quest"])
            assert(not Mod.HasLibrary("actors"))
        """)
        self.check(MODS / "scenario-kit", MODS / "adventure", probe)

    def test_transitive_import_does_not_grant_direct_access(self):
        base = self.library("base", "return 42")
        helper = self.library("helper", 'return require("mods.base.api")', base="1.2.2")
        probe = make_mod(self.root, dependencies=["helper"], source="""
            assert(require("mods.helper.api") == 42)
            assert(not Mod.HasLibrary("base"))
        """)
        self.check(base, helper, probe)
        self.check(helper, probe, error="missing Lua dependency")
        (probe / "main.lua").write_text('require("mods.helper.api")\nrequire("mods.base.api")')
        self.check(base, helper, probe, error="undeclared Lua dependency")

    def test_optional_versions(self):
        base = self.library("base", "return 42")
        for version in ("1.2.4", "2.0.0", "0.9.9"):
            probe = make_mod(self.root, "probe" + version.replace(".", ""),
                             'assert(not Mod.HasLibrary("base"))', luaImports={"base": version})
            self.check(probe)
            self.check(base, probe)
            (probe / "main.lua").write_text('require("mods.base.api")')
            self.check(base, probe, error="incompatible Lua dependency")

    def test_cycle(self):
        left = self.library("left", 'return require("mods.right.api")', right="*")
        right = self.library("right", 'return require("mods.left.api")', left="*")
        probe = make_mod(self.root, dependencies=["left"], source='require("mods.left.api")')
        self.check(left, right, probe, error="cyclic require")


if __name__ == "__main__":
    unittest.main()
