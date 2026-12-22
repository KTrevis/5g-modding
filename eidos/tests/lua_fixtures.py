"""Create isolated Lua probes in a test's temporary directory."""
import json


def make_mod(root, identifier="probe", source="", **metadata):
    mod = root / identifier
    mod.mkdir(parents=True)
    manifest = {"id": identifier, "api": 7, "lua": "main.lua", **metadata}
    (mod / "eidos_mod.json").write_text(json.dumps(manifest))
    (mod / "main.lua").write_text(source)
    return mod


def make_reload_pair(root):
    # dev_cli edits distance and checks the first wait at (4, 7).
    make_mod(root, "patrol", """
local Game, Move = Mod.Game, Mod.Game.Move
local distance = 3
local route = Move.loop({
    Move.right(distance), Move.wait(30), Move.left(distance), Move.wait(30),
    Move.up(2), Move.down(2),
})
Game.OnZoneEnter(391, function(zone)
    local guard = Game.SpawnNPC({id="patrol-1", zone=zone, sprite=4, x=3, z=7})
    if not guard then return false end
    if guard:Play(route, {onBlocked="wait"}) then return true end
    guard:Stop()
    return false
end)
""", name="Patrol")
    make_mod(root, "session-clock", """
Mod.Session.ticks = Mod.Session.ticks or 0
Mod.OnFrame(function()
    Mod.Session.ticks = Mod.Session.ticks + 1
end)
""", name="Session Clock", state="session_clock")
