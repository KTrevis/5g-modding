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
local prepared, walking, seen, done
Mod.On("battle.start", function(e)
    assert(e.wild == 0 and e.format == 1)
    started = started + 1
end)
Mod.On("battle.end", function(e)
    assert(e.outcome == G.OUTCOME_WIN)
    ended = ended + 1
end)
Mod.OnFrame(function(t)
    if started == 0 and not prepared and G.FieldReady() then
        prepared = true
        assert(G.Zone() == 391 and G.PartyCount() == 0)
        assert(G.GivePokemon(150,90) and G.GivePokemon(25,75))
        G.GetPartyMember(1).move1 = 85
        G.GetPartyMember(2).move1 = 85
        assert(G.Warp(391,5,3,1))
    elseif not walking and G.FieldReady() and G.GetPlayer().position.z == 3 then
        walking = true
        print("test:school-ready")
    elseif not seen and Q.active() == "school.won" then
        seen = true
        assert(Q.active() == "school.won" and G.GetPlayer().position.z == 4)
    elseif ended > 0 and G.FieldReady() and not Q.active() and not done then
        assert(seen)
        if G.GetPlayer().position.x >= 5 then G.HoldDirections(2) return end
        done = true
        assert(started == 1 and ended == 1 and G.FieldReady() and not Q.active())
        assert(Q.data["school.won"] and Q.data["school.claimed"] and Q.data["school.rewards"] == 1)
        assert(G.GetPlayer().position.x < 5)
        print("test:training-campaign-ok")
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
        script.write_text("mash field A 35\nawait school-ready\nkey DOWN+B 65\nawait training-campaign-ok A\nquit\n")
        env = dict(os.environ, EIDOS_FAST_FORWARD="max", EIDOS_NO_AUDIO="1",
                   EIDOS_UI_SCRIPT=str(script), EIDOS_UI_THEME="bw")
        env.pop("EIDOS_DEBUG_WARP", None)
        cmd = ["./scripts/game/play-test", "--mods", mod,
               "--resolution", "1"]
        run = subprocess.run(cmd, cwd=ROOT, env=env, stdout=subprocess.PIPE,
                             stderr=subprocess.STDOUT, text=True, timeout=240)
        if run.returncode or "Lua error" in run.stdout or "training-campaign-ok" not in run.stdout:
            raise RuntimeError(run.stdout)
        print("Double battle, single reward and return to field passed")


if __name__ == "__main__":
    main()
