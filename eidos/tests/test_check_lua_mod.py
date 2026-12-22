"""Integration checks for the Lua mod validator. Requires uv, LuaLS and lua_ui_preview."""
import json
from pathlib import Path
import subprocess
import tempfile
import unittest

if __package__:
    from .lua_fixtures import make_mod
else:
    from lua_fixtures import make_mod

ROOT = Path(__file__).resolve().parents[1]


class CheckLuaMod(unittest.TestCase):
    def setUp(self):
        work = tempfile.TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.mod = Path(work.name) / "probe"
        self.mod.mkdir()
        self.entry = self.mod / "main.lua"
        self.entry.write_text("Mod.OnLoad(function(reason) assert(reason == 'load') end)")
        self.manifest()

    def manifest(self, **fields):
        data = {"id": "probe", "lua": "main.lua", **fields}
        (self.mod / "eidos_mod.json").write_text(json.dumps(data))

    def check_mod(self, expected=None, *dependencies):
        result = subprocess.run(["uv", "run", "--script", ROOT / "tools/check_lua_mod.py",
                                 *dependencies, self.mod], text=True, capture_output=True)
        output = result.stdout + result.stderr
        if expected is None:
            self.assertEqual(result.returncode, 0, output)
        else:
            self.assertNotEqual(result.returncode, 0, output)
            self.assertIn(expected, output)

    def test_dependency(self):
        self.manifest(dependencies=["support"])
        self.check_mod("requires support")
        support = make_mod(self.mod.parent, "support", "return true")
        self.check_mod(None, support)

    def test_manifest(self):
        self.manifest(lua="../main.lua")
        self.check_mod("$.lua")
        self.manifest(lua="absent.lua")
        self.check_mod("missing Lua entry")

    def test_types(self):
        self.entry.write_text("Mod.Game.Move.loop(1)")
        self.check_mod("param-type-mismatch")
        self.entry.write_text('local a=assert(Mod.Game.GetNPC("iris"))\na:Teleport("east", 4)')
        self.check_mod("param-type-mismatch")
        self.entry.write_text('Mod.Game.OnZoneEnter("391", function() end)')
        self.check_mod("param-type-mismatch")
        play = ('Mod.Game.OnZoneEnter(391, function()\n'
                '  local a=assert(Mod.Game.GetNPC("iris"))\n'
                '  a:Play({Mod.Game.Move.wait(1)}, {onBlocked="wait"})\nend)')
        self.entry.write_text(play)
        self.check_mod()
        self.entry.write_text(play.replace('"wait"', '42'))
        self.check_mod("assign-type-mismatch")
        self.entry.write_text("Mod.OnUnload(42)")
        self.check_mod("param-type-mismatch")

    def test_quest_types(self):
        script = ("local Q=Mod.Quest()\nlocal oak=Q.map(433):npc(0)\n"
                  "oak:onTalk(function() oak:walkTo(Q.player)\n"
                  "  Q.player:walkTo(9,16)\n"
                  "  if Q.player:hasItem(627) then Q.player:handOverItem(627) end\n"
                  "  oak:say('Thank you!') end)")
        self.entry.write_text(script)
        self.check_mod()
        self.entry.write_text(script.replace("hasItem(627)", "hasItem('parcel')"))
        self.check_mod("param-type-mismatch")

    def test_quest_registry_types(self):
        script = """local Q = Mod.Quest()
Q.define {
    id = 'a', title = 'Visit', start = {zone = 1},
    objectives = {{id = 'go', kind = 'visitMap', zone = 2, text = 'Go'}},
}
Q.register()
local function inspect()
    local entry = Q.journal()[1]
    if entry then Q.status(entry.id) end
end
Q.onReady(inspect)
"""
        self.entry.write_text(script)
        self.check_mod()
        self.entry.write_text(script.replace("Q.status(entry.id)", "Q.status(42)"))
        self.check_mod("param-type-mismatch")

    def test_runtime(self):
        self.entry.write_text("Mod.OnLoad(function() error('rejected') end)")
        self.check_mod("main.lua:1: rejected")
        self.entry.write_text("local M=Mod.Game.Move\nM.loop({M.down(1)})")
        self.check_mod("Loop ends at")
        self.entry.write_text("Mod.OnUnload(function() error('cleanup failed') end)")
        self.check_mod("main.lua:1: cleanup failed")
        self.entry.write_text("require('missing')")
        self.check_mod("missing")


if __name__ == "__main__":
    unittest.main()
