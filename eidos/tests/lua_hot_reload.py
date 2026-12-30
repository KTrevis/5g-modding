"""Run an opt-in Pokemon Black smoke test on a copy of a zone 391 save and temporary Lua probes."""
import argparse
import os
import re
from pathlib import Path
import shutil
import subprocess
import tempfile
import time

from lua_fixtures import ACTORS, make_reload_pair

ROOT = Path(__file__).resolve().parents[1]


def replace(path, source):
    pending = path.with_suffix(".tmp")
    pending.write_text(source, encoding="utf-8")
    pending.replace(path)


def run(args, temp):
    profile = temp / "profile"
    (profile / "saves").mkdir(parents=True)
    shutil.copyfile(args.save, profile / "saves/pokeblack.sav")
    (profile / "settings.ini").write_text("[layout]\nui_theme = kosmos\n[extras]\nbattle_models = 2\n")
    make_reload_pair(temp, clock_dependencies=["actors"])
    patrol = temp / "patrol/main.lua"
    clock = temp / "session-clock/main.lua"
    clock.write_text('require("mods.actors.patrol")\n' + clock.read_text())
    original = patrol.read_text()
    # The clock owns OnFrame. Patrol uses OnZoneEnter, leaving OnFrame free.
    def probe(source, checks):
        return """
local register = Mod.OnFrame
Mod.OnFrame = function(callback)
    register(function(t)
        callback(t)
        %s
    end)
end
""" % checks + source

    replace(patrol, original + """
local acquired
Mod.OnFrame(function(t)
    if not acquired then
        if not Mod.Game.FieldReady() or not Patrol.GetNPC('patrol-1') then return end
        acquired = assert(Patrol.ControlNPC('guide', 0))
        print("test:patrol-ready")
    else
        assert(Patrol.GetNPC('guide') and Patrol.GetNPC('patrol-1'))
        print('old-patrol-alive', t)
    end
end)
Mod.OnLoad(function(reason) print('patrol-load', reason) end)
Mod.OnUnload(function(reason) print('patrol-unload', reason) end)
""")
    replace(clock, probe(clock.read_text(),
                         "assert(t == Mod.Session.ticks); print('clock', t, Mod.Session.ticks, Mod.Game.Zone())"))
    cmd = [args.game.resolve(), "--profile-dir", profile, "--data-root", args.data.resolve(),
           "--mod", f"{ACTORS};{temp / 'session-clock'};{temp / 'patrol'}", "--volume", "0",
           "--window", "--windowed", "--layout", "one", "--screenshot-dir", temp]
    script = temp / "steps"
    env = dict(os.environ, EIDOS_UI_SCRIPT=str(script), EIDOS_WINDOW_HIDDEN="1", SDL_MAC_BACKGROUND_APP="1")
    steps = "mash field A 35\nawait patrol-ready\n"
    if args.console:
        steps += """pckey F1
type Mod.Session
pckey Return
type #Mod.Loaded['mods.actors.patrol'].ListNPCs()
pckey Return
pckey Right
type Mod.Session
pckey Return
type #Mod.Loaded['mods.actors.patrol'].ListNPCs()
pckey Return
type $BAD_SYNTAX
pckey Return
type $LOOP
pckey Return
type 41+1
pckey Return
shot console
pckey Escape
"""
        env.update(EIDOS_LUA_TRACE="1", BAD_SYNTAX="local =", LOOP="while true do end")
    steps += "shot ready\nawait rejected\n"
    if args.console:
        steps += "pckey F1\nshot rejected\npckey Escape\n"
    script.write_text(steps + "shot alive\nawait recovered\nshot final\nquit\n")
    log = temp / "game.log"
    with log.open("wb") as stream:
        game = subprocess.Popen(cmd, env=env, cwd=temp, stdout=stream, stderr=subprocess.STDOUT)
        try:
            def checkpoint(name):
                deadline = time.monotonic() + 60
                while not (temp / f"{name}.bmp").exists():
                    if game.poll() is not None or time.monotonic() > deadline:
                        raise RuntimeError(f"Expected {name}.bmp, exit={game.poll()}, log={log.read_text(errors='replace')[-900:]}")
                    time.sleep(0.005)

            checkpoint("ready")
            replace(patrol, "local M = require('mods.actors.patrol').Move\nprint('test:rejected'); M.loop({M.down(3)})")
            checkpoint("alive")
            replace(patrol, original + """
local done
Mod.OnFrame(function(t)
    if not done and Patrol.GetNPC("patrol-1") then
        done = true
        assert(Patrol.ControlNPC('guide', 0):Stop())
        assert(Patrol.GetNPC('patrol-1'):Inspect().object == 0x8000)
        print('npc-reacquired')
        print('test:recovered')
    end
end)
Mod.OnLoad(function(reason) print('patrol-recovered', reason) end)
""")
            if game.wait(timeout=60):
                raise RuntimeError("Game exited with an error")
        finally:
            if game.poll() is None:
                game.kill()
                game.wait()
    output = log.read_text(errors="replace")
    if args.console:
        labels = [line.split(" = ", 1)[-1] for line in output.splitlines() if line.startswith("Lua UI: label")]
        if "Tous" in labels:
            raise RuntimeError("Unexpected aggregate tab")
        # Compare whole labels. The calculator result 42 also starts with 4.
        if "[Patrol] = 4" not in labels or "[Session Clock] = 3" not in labels:
            raise RuntimeError("Unexpected actor count in the mod tabs")
        for marker in ("[Patrol] = {}", "[Session Clock] = {ticks=", "console:1: <name>", "instruction limit",
                       "[Patrol] Reload failed: main.lua:2: Loop ends at offset (0, 3). Return to the start or use Move.sequence.",
                       "= 42", "! 1   F1", "! Patrol"):
            if not any(marker in line for line in labels):
                raise RuntimeError(f"Missing console output {marker!r}")
        if "! 1   F1" in output.split("patrol-recovered\treload")[-1]:
            raise RuntimeError("Alert still visible after recovery")
        output = "\n".join(line for line in output.splitlines() if not line.startswith("Lua UI: label"))
    expected = ["npc-reacquired", "patrol-load\tload", "main.lua:2: Loop ends at offset (0, 3)",
                "patrol-recovered\treload", "patrol-unload\treload"]
    rejected, error, rest = output.partition("Lua error |")
    alive, recovery, recovered = rest.partition("patrol-recovered\treload")
    assert error and recovery and "old-patrol-alive" in alive
    for phase in (alive, recovered):
        ticks = re.findall(r"^clock\t(\d+)\t(\d+)\t391$", phase, re.M)
        assert ticks and all(frame == count for frame, count in ticks), phase[-800:]
    for marker in expected:
        if output.count(marker) != 1:
            raise RuntimeError(f"Expected one occurrence of {marker!r}")
    if output.count("Lua error |") != 1 or not (temp / "final.bmp").stat().st_size:
        raise RuntimeError("Unexpected Lua errors or missing final capture")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--game", type=Path, default=ROOT / "build-play/run/host/eidos")
    parser.add_argument("--data", type=Path, required=True)
    parser.add_argument("--save", type=Path, required=True)
    parser.add_argument("--console", action="store_true", help="Exercise the interactive console in a window")
    parser.add_argument("--window", action="store_true")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="eidos-reload-") as directory:
        temp = Path(directory)
        try:
            run(args, temp)
        except Exception:
            if (temp / "game.log").exists():
                print((temp / "game.log").read_text(errors="replace")[-3000:])
            raise
    print("Hot reload OK: rejected loop, recovery, cleanup and independent clock in zone 391")


if __name__ == "__main__":
    main()
