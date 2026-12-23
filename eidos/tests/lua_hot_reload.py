"""Run an opt-in Pokemon Black smoke test on a copy of a zone 391 save and temporary Lua probes."""
import argparse
import os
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
Mod.OnFrame(function(t)
    if t == 850 then assert(Patrol.ControlNPC('guide', 0)) end
    if t == 1000 then
        assert(Patrol.GetNPC('guide') and Patrol.GetNPC('patrol-1'))
        print('old-patrol-alive')
    end
end)
Mod.OnLoad(function(reason) print('patrol-load', reason) end)
Mod.OnUnload(function(reason) print('patrol-unload', reason) end)
""")
    replace(clock, probe(clock.read_text(),
                         "if t == 1000 or t == 1200 then print('clock', t, Mod.Session.ticks, Mod.Game.Zone()) end"))
    cmd = [args.game.resolve(), "--profile-dir", profile, "--data-root", args.data.resolve(),
           "--mod", f"{ACTORS};{temp / 'session-clock'};{temp / 'patrol'}", "--volume", "0",
           "--frames", "1320", "--screenshot", "910,1060,1250", "--screenshot-dir", temp]
    env = os.environ.copy()
    if args.console:
        script = temp / "console.txt"
        script.write_text("""wait field 10
frames 225
pckey F1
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
frames 130
pckey F1
shot rejected
pckey Escape
play
""")
        env.update(EIDOS_UI_SCRIPT=str(script), EIDOS_LUA_TRACE="1",
                   BAD_SYNTAX="local =", LOOP="while true do end")
    if args.window or args.console:
        cmd.extend(["--window", "--windowed", "--layout", "one"])
    for frame in range(40, 531, 35):
        cmd.extend(["--press", f"A@{frame}:4"])
    log = temp / "game.log"
    with log.open("wb") as stream:
        game = subprocess.Popen(cmd, env=env, cwd=temp, stdout=stream, stderr=subprocess.STDOUT)
        try:
            def checkpoint(frame):
                deadline = time.monotonic() + 60
                while not (temp / f"eidos_boot_frame{frame}.png").exists():
                    if game.poll() is not None or time.monotonic() > deadline:
                        raise RuntimeError(f"Missed frame {frame}")
                    time.sleep(0.005)

            checkpoint(910)
            replace(patrol, "local M = require('mods.actors.patrol').Move\nM.loop({M.down(3)})")
            checkpoint(1060)
            replace(patrol, original + """
Mod.OnFrame(function(t)
    if t == 1200 then
        assert(Patrol.ControlNPC('guide', 0):Stop())
        assert(Patrol.GetNPC('patrol-1'):Inspect().object == 0x8000)
        print('npc-reacquired')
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
    expected = ["npc-reacquired", "patrol-load\tload", "main.lua:2: Loop ends at offset (0, 3)", "old-patrol-alive", "clock\t1000\t1000\t391",
                "patrol-recovered\treload", "patrol-unload\treload", "clock\t1200\t1200\t391"]
    for marker in expected:
        if output.count(marker) != 1:
            raise RuntimeError(f"Expected one occurrence of {marker!r}")
    if output.count("Lua error |") != 1 or not (temp / "eidos_boot_frame1250.png").stat().st_size:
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
