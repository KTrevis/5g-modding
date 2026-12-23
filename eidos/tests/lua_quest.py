"""Opt-in Kanto duel and delivery at 2x on a disposable empty-party demo save."""
import argparse
from pathlib import Path
import shutil
import signal
import subprocess
import tempfile
import time

from lua_fixtures import game_env, kanto_mods

ROOT = Path(__file__).resolve().parents[2]

# Drive the actual mod. The appended observer uses no private SDK hooks.
SCENARIO = """
local G, player = Mod.Game, Q.player
local lab = Q.map(433)
local blue, oak = lab:npc(1), lab:npc(0)
local phase, outcome = "boot", nil
Mod.On("battle.end", function(e) outcome = e.outcome end)
Mod.OnFrame(function()
    if not G.FieldReady() or Q.active() then return end
    local zone = G.Zone()
    if phase == "boot" and zone == 391 then
        assert(G.PartyCount() == 0 and G.AddPartyMember(4, 5))
        local mon = assert(G.GetPartyMember(1))
        mon.level = 50
        assert(mon:Recalculate())
        mon:Release()
        Q.data.starterChoice1g, Q.data.metChen = 2, true
        phase = "lab"
        tp(433)
    elseif phase == "lab" and zone == 433 then
        assert(blue:position() and oak:position() and not outcome)
        phase = "exit"
        Q.run("approach exit", function() assert(player:walkTo(7, 9)) end)
    elseif phase == "exit" and not outcome then
        G.HoldDirections(1)
    elseif phase == "exit" and Q.data.blueBattleCompleted then
        assert(outcome == G.OUTCOME_WIN or outcome == G.OUTCOME_LOSS)
        print("quest-outcome", outcome)
        assert(not blue:position() and oak:position().z == 3)
        assert(Q.status("parcel") == "AVAILABLE")
        print("quest-duel-ok")
        phase = "pickup"
        tp(439)
    elseif phase == "pickup" and zone == 439 and Q.data.chenParcel == "carrying" then
        local pos = assert(player:position())
        assert(pos.x == 9 and pos.z == 16 and G.GetInventory():Count(627) == 1)
        local entry = Q.journal()[4]
        assert(entry.status == "COMPLETED" and entry.objectives[1].current == 1)
        print("quest-pickup-ok")
        phase = "return"
        tp(433)
    elseif phase == "return" and zone == 433 then
        local _, why = blue:position()
        assert(why == "absent")
        phase = "talk"
        Q.run("approach Oak", function() assert(player:walkTo(oak)) end)
    elseif phase == "talk" and Q.data.chenParcel == "delivered" then
        assert(not player:hasItem(627) and G.NationalDex() == 0 and not blue:position())
        assert(Q.journal()[4].status == "REWARDED")
        print("quest-delivered-ok")
        phase = "done"
    end
end)
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "save", "data"):
        parser.add_argument("--" + name, type=Path, required=True)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="eidos-quest-") as directory:
        root = Path(directory)
        profile = root / "profile"
        (profile / "saves").mkdir(parents=True)
        shutil.copyfile(args.save, profile / "saves/pokeblack.sav")
        (profile / "settings.ini").write_text("[layout]\nui_theme = kosmos\n[extras]\nbattle_models = 2\n")
        mod = root / "kanto"
        shutil.copytree(ROOT / "mods/kanto", mod)
        with (mod / "main.lua").open("a") as entry:
            entry.write(SCENARIO)
        cmd = [args.game.resolve(), "--profile-dir", profile, "--data-root", args.data.resolve(),
               "--mod", kanto_mods(mod), "--volume", "0", "--window", "--windowed", "--layout", "one",
               "--frames", "13800"]
        for frame in [*range(40, 531, 35), *range(1120, 13800, 30)]:
            cmd.extend(["--press", f"A@{frame}:3"])
        env = game_env(EIDOS_FAST_FORWARD="1", EIDOS_MOD_MESSAGE_LOG="1")
        env.pop("EIDOS_DEBUG_WARP", None)
        markers = ("quest-duel-ok", "quest-pickup-ok", "quest-delivered-ok")
        # --press is an absolute timeline. Once the final dialogue closes,
        # another A would start Oak's native event and slide the HUD away.
        log = root / "game.log"
        deadline = time.monotonic() + 240
        with log.open("wb") as output, subprocess.Popen(
            cmd, env=env, cwd=root, stdout=output, stderr=subprocess.STDOUT
        ) as game:
            try:
                with log.open(errors="replace") as stream:
                    while game.poll() is None and time.monotonic() < deadline:
                        chunk = stream.read()
                        if markers[-1] in chunk.splitlines() or "Lua error |" in chunk:
                            break
                        time.sleep(0.03)
            finally:
                if game.poll() is None:
                    game.terminate()
                    try:
                        game.wait(timeout=5)
                    except subprocess.TimeoutExpired:
                        game.kill()
        trace = log.read_text(errors="replace")
        if (game.returncode not in (0, -signal.SIGTERM) or "Lua error |" in trace
                or any(trace.splitlines().count(m) != 1 for m in markers)):
            raise RuntimeError(trace[-3500:])
        print(*(line for line in trace.splitlines() if line.startswith("quest-")))


if __name__ == "__main__":
    main()
