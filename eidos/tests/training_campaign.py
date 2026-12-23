"""Opt-in Trainer Kit smoke test with the empty-party zone 391 demo save."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
PROBE = """
local G = Mod.Game
local started, ended = 0, 0
Mod.On("battle.start", function(e)
    assert(e.wild == 0 and e.format == 1)
    started = started + 1
end)
Mod.On("battle.end", function(e)
    assert(e.outcome == G.OUTCOME_WIN)
    ended = ended + 1
end)
Mod.OnFrame(function(t)
    if t == 780 then
        assert(G.Zone() == 391 and G.PartyCount() == 0)
        assert(G.GivePokemon(150,90) and G.GivePokemon(25,75))
        G.GetPartyMember(1).move1 = 85
        G.GetPartyMember(2).move1 = 85
        assert(G.Warp(391,5,3,1))
    elseif t == 1100 then
        assert(Q.active() == "school.won" and G.GetPlayer().position.z == 4)
    elseif t == 5440 then
        assert(started == 1 and ended == 1 and G.FieldReady() and not Q.active())
        assert(Q.data["school.won"] and Q.data["school.claimed"] and Q.data["school.rewards"] == 1)
        assert(G.GetPlayer().position.x < 5)
        print("training-campaign-ok")
    end
end)
"""


def main():
    with tempfile.TemporaryDirectory(prefix="training-") as directory:
        work = Path(directory)
        mod = work / "training"
        shutil.copytree(Path(__file__).parent / "fixtures/training", mod)
        with (mod / "main.lua").open("a") as entry:
            entry.write(PROBE)
        script = work / "steps"
        script.write_text("mash field A 35\nwait field 10\nframes 5000\nquit\n")
        env = dict(os.environ, EIDOS_FAST_FORWARD="max", EIDOS_NO_AUDIO="1",
                   EIDOS_UI_SCRIPT=str(script), EIDOS_UI_THEME="bw")
        env.pop("EIDOS_DEBUG_WARP", None)
        cmd = ["./play-test", "--mods", mod,
               "--resolution", "1", "--frames", "5700",
               "--press", "DOWN@1050:65", "--press", "B@1040:80", "--press", "LEFT@5260:20"]
        for t in range(1300, 4950, 35):
            cmd += ["--press", f"A@{t}:4"]
        for t in range(5000, 5200, 35):
            cmd += ["--press", f"B@{t}:4"]
        run = subprocess.run(cmd, cwd=ROOT, env=env, stdout=subprocess.PIPE,
                             stderr=subprocess.STDOUT, text=True, timeout=240)
        if run.returncode or "Lua error" in run.stdout or "training-campaign-ok" not in run.stdout:
            raise RuntimeError(run.stdout)
        print("Double battle, single reward and return to field passed")


if __name__ == "__main__":
    main()
