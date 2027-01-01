"""Every outdoor sign must have a campaign interaction on its actual tile."""
import json
from pathlib import Path
import subprocess
import unittest


ROOT = Path(__file__).resolve().parents[2]
# Black's outdoor sign and the four HGSS board models used in Kanto.
BOARDS = {153, 0xC000 + 29, 0xC000 + 31, 0xC000 + 32, 0xC000 + 33}


class SignTests(unittest.TestCase):
    def test_registered_tiles(self):
        maps = ROOT / "maps"
        zones = {z["zone"]: z for z in json.loads((maps / "zones.json").read_text())}
        signs = []
        for path in sorted((maps / "plans").glob("*.json")):
            plan = json.loads(path.read_text())
            zone = zones[plan["zone"]]
            for prop in plan.get("props", []):
                if prop["model"] in BOARDS:
                    x, z, _, _ = prop["bounds"]
                    signs.append([plan["zone"], zone["origin_x"] + x, zone["origin_z"] + z])
        self.assertTrue(signs)
        script = r"""
            dofile("mods/kanto/tests/campaign.lua")
            local Q = require("mods.scenario-kit.quest")
            local scene = require("mods.scenario-kit.scene")
            -- Run each tile immediately without a field renderer.
            scene.run = function(_, callback) callback() return true end
            local missing = {}
            local message
            Q.say = function(text) message = text end
            for zone, x, z in io.read("a"):gmatch("(%d+) (%d+) (%d+)") do
                local zone, x, z = tonumber(zone), tonumber(x), tonumber(z)
                Mod.Game.Zone = function() return zone end
                message = nil
                scene.interact({zone=zone, x=x, z=z})
                if not message or not message:find("%S") or message:match("^[%w_]+%.[%w_]+$") then
                    table.insert(missing, ("%d (%d, %d)"):format(zone, x, z))
                end
            end
            assert(#missing == 0, "Missing sign text: " .. table.concat(missing, ", "))
        """
        coords = "".join(f"{zone} {x} {z}\n" for zone, x, z in signs)
        result = subprocess.run(["lua", "-e", script], cwd=ROOT, input=coords, text=True, capture_output=True)
        self.assertEqual(result.returncode, 0, result.stderr)
