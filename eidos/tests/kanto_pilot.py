"""Check Kanto NPCs and Bide on a temporary copy of the zone 391 demo save."""
import argparse
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]

# Append to a disposable copy so we can inspect the mod's own actor handles.
SCENARIO = """
local G = Mod.Game
local stops = {
    {429, 43, 235, 2, "sample", "ledges"},
    {434, 48, 188, 0, "sleepy", "granddaughter"},
    {442, 34, 72, 0, "forest-friends", "forest-balls", "forestAntidote", "forestBall",
        "forestPotion", "beatBugCatcher1", "beatBugCatcher2", "beatBugCatcher3"},
    {443, 44, 57, 0, "pewter-guide"},
    {446, 8, 14, 0, "gym-guide"},
}
local at, nextTick, potions = 0, 555
Mod.OnFrame(function(t)
    if t < nextTick or at > #stops or not G.FieldReady() then return end
    local bag = G.GetInventory()
    if at == 0 then
        assert(G.Zone() == 391)
        Q.data.metChen, Q.data.starterChoice1g, Q.data.blueBattleCompleted = true, 2, true
        potions = bag:Count(17)
        for id = 628, 643 do
            assert(bag:Add(id) and bag:Count(id) == 1, "Kanto item " .. id)
        end
        for _, move in ipairs({5, 18, 61, 55, 69, 86, 100, 72, 68, 157, 161}) do
            assert(G.SpeciesLearns(151, 0, move, 5) & 2 == 2, "Mew TM " .. move)
            assert(G.SpeciesLearns(129, 0, move, 5) & 2 == 0, "Magikarp TM " .. move)
        end
        assert(G.SpeciesLearns(1, 0, 117, 5) & 2 == 2)
        assert(G.SpeciesLearns(129, 0, 117, 5) & 2 == 0)
    else
        local stop = stops[at]
        assert(G.Zone() == stop[1] and not Q.active())
        assert(Q.data.route1Potion and bag:Count(17) == potions + 1)
        for i = 5, #stop do
            local actor = assert(G.GetNPC(stop[i]), stop[i])
            assert(actor:Inspect().object >= 0x8000)
        end
    end
    at = at + 1
    local dst = stops[at]
    if not dst then print("kanto-pilot-ok") return end
    assert(G.Warp(dst[1], dst[2], dst[3], dst[4]))
    nextTick = t + (at == 1 and 1100 or 320)
end)
"""


# Walk across the real zone boundary. A respawn at the same coordinates
# would pass a position-only check but lose the actor and its animation.
ESCORT = """
local G = Mod.Game
local guide, previous, crossed, faced, entered, finished
Mod.OnFrame(function(t)
    if t == 780 then assert(G.Warp(429, LANE, 246, 0)) end
    if t < 1100 or finished then return end
    local actor = G.GetNPC("guide")
    if actor then
        guide = guide or actor
        assert(guide == actor)
        local pos = actor:Inspect()
        if not pos then return end
        if previous then
            assert(math.abs(pos.x - previous.x) + math.abs(pos.z - previous.z) <= 1)
        end
        previous = pos
        if pos.zone == 428 then crossed = true end
        if pos.x == 54 and pos.z == 269 and pos.dir == 0 then faced = true end
        if pos.x == 54 and pos.z == 268 then
            assert(crossed and faced and pos.dir == 0)
            entered = true
        end
    elseif guide then
        assert(entered)
        if G.Zone() == 433 and Q.active() == "starter" then
            finished = true
            print("kanto-escort-ok-LANE")
        end
    end
end)
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('game', 'save', 'data'):
        parser.add_argument('--' + name, type=Path, required=True)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix='eidos-kanto-') as folder:
        root = Path(folder)
        profile = root / 'profile'
        (profile / 'saves').mkdir(parents=True)
        shutil.copyfile(args.save, profile / 'saves/pokeblack.sav')
        mod = root / 'kanto'
        shutil.copytree(ROOT / 'mods/kanto', mod)
        entry = mod / 'main.lua'
        original = entry.read_text(encoding='utf-8')

        def run_scene(scene, frames, inputs, marker):
            entry.write_text(original + scene, encoding='utf-8')
            cmd = [args.game.resolve(), '--profile-dir', profile, '--data-root', args.data.resolve(),
                   '--mod', mod, '--volume', '0', '--frames', str(frames)]
            for key in [*(f'A@{t}:4' for t in range(40, 531, 35)), *inputs]:
                cmd.extend(['--press', key])
            run = subprocess.run(cmd, cwd=root, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                 text=True, errors='replace', timeout=120)
            if run.returncode or 'Lua error |' in run.stdout or run.stdout.count(marker) != 1:
                raise RuntimeError(run.stdout[-3000:])
            print(marker)

        run_scene(SCENARIO, 3500, [f'A@{t}:4' for t in range(985, 1790, 25)], 'kanto-pilot-ok')
        for lane in (48, 49):
            inputs = ['UP@1040:25', *(f'A@{t}:4' for t in range(1120, 2300, 35))]
            run_scene(ESCORT.replace('LANE', str(lane)), 2300, inputs, f'kanto-escort-ok-{lane}')


if __name__ == '__main__':
    main()
