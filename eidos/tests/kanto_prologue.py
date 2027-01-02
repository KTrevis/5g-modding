"""Start a new game and hold north across the Pallet Town boundary."""
from pathlib import Path
import shutil
import subprocess
import tempfile

from lua_fixtures import MODS, game_env


PROBE = """
local G, stage = Mod.Game, "bedroom"
local met, escorted, lab, closest
local function approach(x, z, marker)
    assert(Q.run("approach-" .. marker, function()
        assert(Q.player:walkTo(x, z))
        print("test:" .. marker)
    end))
end
Mod.On("encounter.wild", function()
    print("unexpected wild encounter")
    return true
end)
Mod.OnFrame(function()
    local zone, scene = G.Zone(), Q.active()
    if stage == "route" then
        if zone == 429 then
            local p = G.GetPlayer().position
            if p then closest = math.min(closest or p.z, p.z) end
            if scene == "intro" then met = true end
        elseif zone == 428 and scene == "escort" then
            escorted = true
        elseif zone == 433 and scene == "starter" then
            lab = true
        end
        if Q.data.starterChoice1g then
            assert(met and escorted and lab and Q.data.metChen)
            assert(closest == 244, "expected Oak to stop the player at z=244, observed " .. tostring(closest))
            assert(zone == 433 and Q.data.starterChoice1g == 2 and G.PartyCount() == 1)
            local mon = assert(G.GetPartyMember(1))
            assert(mon.species == 4 and mon.level == 5 and mon.ability == 66 and mon.item == 0)
            assert(mon.move1 == 10 and mon.move2 == 45 and mon.move3 == 0 and mon.move4 == 0)
            mon:Release()
            stage = "done"
            print("test:starter-received")
        end
    elseif not scene and G.FieldReady() and Mod.Field.playerIdle() then
        if stage == "bedroom" and zone == 431 then
            local p = assert(G.GetPlayer().position)
            assert(p.x == 4 and p.z == 7, "unexpected bedroom spawn at " .. p.x .. "," .. p.z)
            assert(G.PartyCount() == 0 and not Q.data.metChen)
            stage = "house"
            assert(Q.run("cross-bedroom", function()
                assert(Q.player:walkTo(11, 7))
                assert(Q.player:walkTo(11, 3))
                print("test:stairs")
            end))
        elseif stage == "house" and zone == 430 then
            stage = "town"
            approach(5, 8, "door")
        elseif stage == "town" and zone == 428 then
            stage = "route"
            approach(LANE, 261, "north")
        end
    end
end)
"""

STEPS = """mash name_entry A 18
wait ready_name_length_0 1
type Red
wait name_length_3 1
pckey Return
mash field A 20
await stairs
key LEFT 12
await door
key DOWN 35
await north
key {north}
mash starter A 20
mash field A 20
await starter-received A
quit
"""


def main():
    with tempfile.TemporaryDirectory(prefix="kanto-prologue-") as folder:
        root = Path(folder)
        campaign = root / "kanto"
        shutil.copytree(MODS / "kanto", campaign)
        entry = campaign / "main.lua"
        original = entry.read_text()
        mods = ";".join(str(campaign if path.name == "kanto" else path)
                        for path in sorted(MODS.iterdir()) if path.is_dir())
        script = root / "steps"
        env = game_env(EIDOS_FAST_FORWARD="max", EIDOS_NO_AUDIO="1", EIDOS_UI_SCRIPT=str(script))
        env.pop("EIDOS_DEBUG_WARP", None)
        for lane, north in ((49, "UP+B 190"), (48, "UP 330")):
            profile = root / str(lane)
            profile.mkdir()
            entry.write_text(original + PROBE.replace("LANE", str(lane)))
            script.write_text(STEPS.format(north=north))
            cmd = ["./scripts/game/play-test", "--mods", mods, "--profile-dir", profile, "--resolution", "1"]
            run = subprocess.run(cmd, cwd=MODS.parent, env=env, text=True, errors="replace",
                                 stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=240)
            if (run.returncode or "Lua error" in run.stdout or "unexpected wild encounter" in run.stdout
                    or run.stdout.count("test:starter-received") != 1):
                raise RuntimeError(f"Expected starter in the lab via lane {lane}\n{run.stdout[-2800:]}")
            print(f"kanto-prologue-ok-{lane}", flush=True)


if __name__ == "__main__":
    main()
