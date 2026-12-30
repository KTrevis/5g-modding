"""Integration checks for the Lua mod validator. Requires uv, LuaLS and lua_ui_preview."""
import base64
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

if __package__:
    from .lua_fixtures import ACTORS, SCENARIO_KIT, make_mod
else:
    from lua_fixtures import ACTORS, SCENARIO_KIT, make_mod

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
        preview = os.environ.get("EIDOS_LUA_PREVIEW")
        options = ["--preview", preview] if preview else []
        result = subprocess.run(["uv", "run", "--script", ROOT / "tools/check_lua_mod.py",
                                 *options, *dependencies, self.mod], text=True, capture_output=True)
        output = result.stdout + result.stderr
        if expected is None:
            self.assertEqual(result.returncode, 0, output)
        else:
            self.assertNotEqual(result.returncode, 0, output)
            self.assertIn(expected, output)

    def test_png_widget(self):
        assets = self.mod / "assets"
        assets.mkdir()
        (assets / "icon.png").write_bytes(base64.b64decode(
            "iVBORw0KGgoAAAANSUhEUgAAAAIAAAABCAYAAAD0In+KAAAAD0lEQVR4nGP4z8DwHwgZAA/5Av4tR4H0AAAAAElFTkSuQmCC"))
        self.entry.write_text("""
local assets, ui = Mod.Assets, Mod.UI
local image = assets.loadImage("assets/icon.png")
local icon = ui.drawImage(image, 12, 8)
icon:SetPosition(20, 10)
icon:SetVisible(true)
icon:SetTexture(image)
""")
        self.check_mod()
        self.entry.write_text('Mod.UI.drawImage("icon.png", 0, 0)')
        self.check_mod("param-type-mismatch")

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
        self.manifest(dependencies=["actors"])
        module = "local Patrol=require('mods.actors.patrol')\n"
        self.entry.write_text(module + "Patrol.Move.loop(1)")
        self.check_mod("param-type-mismatch", ACTORS)
        self.entry.write_text(module + 'local a=assert(Patrol.GetNPC("iris"))\na:Teleport("east", 4)')
        self.check_mod("param-type-mismatch", ACTORS)
        self.entry.write_text(module + 'Mod.Game.OnZoneEnter("391", function() end)')
        self.check_mod("param-type-mismatch", ACTORS)
        play = ('Mod.Game.OnZoneEnter(391, function()\n'
                '  local a=assert(Patrol.GetNPC("iris"))\n'
                '  a:Play({Patrol.Move.wait(1)}, {onBlocked="wait"})\nend)')
        self.entry.write_text(module + play)
        self.check_mod(None, ACTORS)
        self.entry.write_text(module + play.replace('"wait"', '42'))
        self.check_mod("assign-type-mismatch", ACTORS)
        self.entry.write_text(module + "Mod.OnUnload(42)")
        self.check_mod("param-type-mismatch", ACTORS)

    def test_field_types(self):
        script = """Mod.Field.Register(
    function(e) return e.object_id == 42 end,
    function(e) return e.zone == 1 end,
    function() Mod.Storage.SetBlocked(false) end)
"""
        self.entry.write_text(script)
        self.check_mod()
        self.entry.write_text(script.replace("SetBlocked(false)", "SetBlocked(42)"))
        self.check_mod("param-type-mismatch")
        self.entry.write_text(script.replace("function(e) return e.zone == 1 end", "42"))
        self.check_mod("param-type-mismatch")

    def test_quest_types(self):
        self.manifest(dependencies=["scenario-kit"])
        script = ("local Q=require('mods.scenario-kit.quest')\nlocal oak=Q.map(433):npc(0)\n"
                  "oak:onTalk(function() oak:walkTo(Q.player)\n"
                  "  Q.player:walkTo(9,16)\n"
                  "  if Q.player:hasItem(627) then Q.player:handOverItem(627) end\n"
                  "  oak:say('Thank you!') end)")
        self.entry.write_text(script)
        self.check_mod(None, SCENARIO_KIT)
        self.entry.write_text(script.replace("hasItem(627)", "hasItem('parcel')"))
        self.check_mod("param-type-mismatch", SCENARIO_KIT)

    def test_quest_registry_types(self):
        self.manifest(dependencies=["scenario-kit"])
        script = """local Q = require('mods.scenario-kit.quest')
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
        self.check_mod(None, SCENARIO_KIT)
        self.entry.write_text(script.replace("Q.status(entry.id)", "Q.status(42)"))
        self.check_mod("param-type-mismatch", SCENARIO_KIT)

    def test_runtime(self):
        self.entry.write_text("Mod.OnLoad(function() error('rejected') end)")
        self.check_mod("main.lua:1: rejected")
        self.manifest(dependencies=["actors"])
        self.entry.write_text("local M=require('mods.actors.patrol').Move\nM.loop({M.down(1)})")
        self.check_mod("Loop ends at", ACTORS)
        self.manifest()
        self.entry.write_text("Mod.OnUnload(function() error('cleanup failed') end)")
        self.check_mod("main.lua:1: cleanup failed")
        self.entry.write_text("require('missing')")
        self.check_mod("missing")

    def test_source_library(self):
        support = self.mod.parent / "support"
        support.mkdir()
        (support / "eidos_mod.json").write_text(json.dumps({
            "id": "support", "state": "independent", "library": "lua", "order": -100,
        }))
        (support / "example.lua").write_text("return {owner=Mod.namespace}")
        self.entry.write_text('local lib=require("mods.support.example"); assert(lib.owner=="probe")')
        self.check_mod("undeclared Lua dependency", support)
        self.manifest(dependencies=["support"])
        self.check_mod(None, support)

    def test_dotted_dependency(self):
        def library(folder, name, value):
            root = self.mod.parent / folder
            root.mkdir()
            (root / "eidos_mod.json").write_text(json.dumps({
                "id": name, "library": "lua", "order": -100,
            }))
            (root / "step.lua").write_text(f"return {value}")
            return root

        base = library("first", "core", 1)
        extra = library("second", "core.more", 2)
        self.manifest(dependencies=["core", "core.more"])
        self.entry.write_text('assert(require("mods.core.step")==1 and require("mods.core.more.step")==2)')
        self.check_mod(None, base, extra)

    def test_transitive_types(self):
        helper = self.mod.parent / "helper"
        helper.mkdir()
        (helper / "eidos_mod.json").write_text(json.dumps({
            "id": "helper", "library": "lua", "order": -90,
            "luaImports": {"scenario-kit": "1.0.0"},
        }))
        (helper / "entries.lua").write_text('return require("mods.scenario-kit.entries")')
        self.manifest(dependencies=["helper"])
        self.entry.write_text('require("mods.helper.entries").decode(42)')
        self.check_mod("param-type-mismatch", SCENARIO_KIT, helper)

    def test_dependency_types(self):
        self.manifest(dependencies=["scenario-kit"])
        self.entry.write_text('require("mods.scenario-kit.entries").decode(42)')
        self.check_mod("param-type-mismatch", SCENARIO_KIT)


if __name__ == "__main__":
    unittest.main()
