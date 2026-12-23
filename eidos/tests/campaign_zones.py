"""Measure field availability in game ticks on a disposable Kanto campaign."""
from pathlib import Path
import os
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
PROBE = """
local G, actors = Mod.Game, require("mods.actors.patrol")
local places = {{473,28,40}, {481,11,13}, {512,26,16}, {513,17,16},
                {442,42,72}, {745,12,13}, {746,13,13}}
local i, earliest, sent = 1, 780, nil
Mod.OnFrame(function(t)
    local p = places[i]
    if not p or t < earliest or Q.active() or not G.FieldReady() then return end
    if not sent then
        assert(G.Warp(p[1],p[2],p[3],0))
        sent = t
    elseif G.Zone() == p[1] then
        print("zone-ready", p[1], t-sent, #actors.ListNPCs())
        i, earliest, sent = i+1, t+60, nil
        if not places[i] then print("zones-ok") end
    end
end)
"""


def main():
    with tempfile.TemporaryDirectory() as folder:
        root = Path(folder)
        campaign = root / "kanto"
        shutil.copytree(ROOT / "mods/kanto", campaign)
        with (campaign / "main.lua").open("a") as entry:
            entry.write(PROBE)
        script = root / "steps"
        script.write_text("mash field A 35\nwait field 10\nframes 2450\nquit\n")
        env = dict(os.environ, EIDOS_FAST_FORWARD="max", EIDOS_NO_AUDIO="1",
                   EIDOS_UI_SCRIPT=str(script), EIDOS_UI_THEME="bw")
        env.pop("EIDOS_DEBUG_WARP", None)
        run = subprocess.run(["./play-test", "--mods", campaign, "--resolution", "1", "--frames", "3200"],
                             cwd=ROOT, env=env, text=True, stdout=subprocess.PIPE,
                             stderr=subprocess.STDOUT, timeout=180)
        rows = re.findall(r"zone-ready\s+(\d+)\s+(\d+)\s+(\d+)", run.stdout)
        if run.returncode or "Lua error" in run.stdout or "zones-ok" not in run.stdout or len(rows) != 7:
            raise RuntimeError(run.stdout)
        for zone, ticks, actors in rows:
            print(f"Zone {zone}  {ticks} ticks  {actors} NPCs")


if __name__ == "__main__":
    main()
