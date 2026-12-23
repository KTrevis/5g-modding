"""Opt-in battle smoke test. Run with the empty-party zone 391 demo save via play-test."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from lua_fixtures import kanto_mods

ROOT = Path(__file__).resolve().parents[2]
PROBE = """
local G, profiles = Mod.Game, require("battles")
local case, started, resolved = "@case", false, false
Mod.OnFrame(function(t)
    if started or t < 780 or Q.active() or not G.FieldReady() then return end
    started = true
    assert(G.Zone() == 391 and G.PartyCount() == 0 and G.GivePokemon(150, 90))
    assert(Q.run("battle probe", function()
        local profile, species, level, expected = profiles[case], 92, 20, G.OUTCOME_FLED
        if case == "lesson" then
            species, level, expected = 13, 5, true
        elseif case == "revealed" then
            species, level, expected = 105, 30, G.OUTCOME_WIN
        elseif case == "safari" then
            species, level = 25, 10
            -- Force an unsuccessful first throw and an opponent escape.
            profile = profiles.safari(2, function(choice, stock)
                assert(choice == 1 and stock == 2 and not resolved)
                resolved = true
                return {caught=false, shakes=0, escape=2, stock=1}
            end)
        end
        assert(Q.wildBattle(species, level, profile) == expected)
        assert(G.FieldReady() and (case ~= "safari" or resolved))
        print("battle-profile-ok-" .. case)
    end))
end)
"""


def main():
    with tempfile.TemporaryDirectory(prefix="kanto-battles-") as directory:
        work = Path(directory)
        mod = work / "kanto"
        shutil.copytree(ROOT / "mods/kanto", mod)
        entry = mod / "main.lua"
        source = entry.read_text()
        script = work / "steps"
        script.write_text("mash field A 35\nwait field 10\nframes 2300\nquit\n")
        env = dict(os.environ, EIDOS_FAST_FORWARD="max", EIDOS_NO_AUDIO="1",
                   EIDOS_UI_SCRIPT=str(script), EIDOS_UI_THEME="bw")
        env.pop("EIDOS_DEBUG_WARP", None)
        for case in ("lesson", "masked", "revealed", "safari"):
            entry.write_text(source + PROBE.replace("@case", case))
            cmd = ["./play-test", "--mods", kanto_mods(mod), "--resolution", "1", "--frames", "3100"]
            if case == "masked":
                # Tap Run on the native touch panel once the menu is available.
                touch = work / "touch"
                touch.write_text("".join(f"{t} touch 128 171 4\n" for t in range(1410, 2240, 65)))
                cmd += ["--input", str(touch)]
            for t in range(940, 2530, 41):
                if case != "masked" or not 1380 < t < 2210:
                    cmd += ["--press", f"A@{t}:4"]
            run = subprocess.run(cmd, cwd=ROOT, env=env, stdout=subprocess.PIPE,
                                 stderr=subprocess.STDOUT, text=True)
            if run.returncode or "Lua error" in run.stdout or f"battle-profile-ok-{case}" not in run.stdout:
                raise RuntimeError(f"{case} failed\n{run.stdout}")
            print(f"{case} passed", flush=True)


if __name__ == "__main__":
    main()
