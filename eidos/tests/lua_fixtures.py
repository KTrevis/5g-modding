"""Create isolated Lua probes in a test's temporary directory."""
import json
import os
from pathlib import Path

MODS = Path(__file__).resolve().parents[2] / "mods"
ACTORS = MODS / "actors"
SCENARIO_KIT = MODS / "scenario-kit"


def kanto_libraries():
    manifest = json.loads((MODS / "kanto/eidos_mod.json").read_text())
    return [MODS / name for name in manifest["dependencies"]]


def kanto_mods(path):
    """Use the actual shared libraries and the test's disposable Kanto copy."""
    return ";".join(map(str, [*kanto_libraries(), path]))


def game_env(**settings):
    return dict(os.environ, EIDOS_WINDOW_HIDDEN="1", SDL_MAC_BACKGROUND_APP="1", **settings)


def game_command(args, profile, mods, env, *options, reuse_profile=False):
    """Run a single-screen probe with play-test or a standalone Eidos binary."""
    game = args.game.resolve()
    if game == MODS.parent / "scripts/game/play-test":
        env.update(SAVE=str(profile / "saves/pokeblack.sav"), DATA=str(args.data.resolve()))
        # A restart probe uses the same temporary profile across processes.
        if reuse_profile:
            options = ("--profile-dir", profile, *options)
        return [game, "--mods", mods, *options]
    return [game, "--profile-dir", profile, "--data-root", args.data.resolve(),
            "--window", "--windowed", "--layout", "one", "--mod", mods, "--volume", "0", *options]


def make_mod(root, identifier="probe", source="", **metadata):
    mod = root / identifier
    mod.mkdir(parents=True)
    manifest = {"id": identifier, "api": 7, "lua": "main.lua", **metadata}
    (mod / "eidos_mod.json").write_text(json.dumps(manifest))
    (mod / "main.lua").write_text(source)
    return mod


def make_reload_pair(root, *, clock_dependencies=()):
    # dev_cli edits distance and checks the first wait at (4, 7).
    make_mod(root, "patrol", """
local Patrol = require("mods.actors.patrol")
local Game, Move = Mod.Game, Patrol.Move
local distance = 3
local route = Move.loop({
    Move.right(distance), Move.wait(30), Move.left(distance), Move.wait(30),
    Move.up(2), Move.down(2),
})
Game.OnZoneEnter(391, function(zone)
    local guard = Patrol.SpawnNPC({id="patrol-1", zone=zone, sprite=4, x=3, z=7})
    if not guard then return false end
    if guard:Play(route, {onBlocked="wait"}) then return true end
    guard:Stop()
    return false
end)
""", name="Patrol", dependencies=["actors"])
    make_mod(root, "session-clock", """
Mod.Session.ticks = Mod.Session.ticks or 0
Mod.OnFrame(function()
    Mod.Session.ticks = Mod.Session.ticks + 1
end)
""", name="Session Clock", state="session_clock", dependencies=clock_dependencies)
