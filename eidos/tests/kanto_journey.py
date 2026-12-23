"""One private adventure across two Eidos processes. Never edit the user's save."""
import argparse
from pathlib import Path
import subprocess
import tempfile

from kanto_window import prepare, window
from kanto_card import case_pixels, check_portraits

# Use the native Hall of Fame save to exercise the asynchronous completion
# callback. Only the first launch seeds a team, story flags and Fly visits.
PLAY = """
local registry = require("mods.regions.registry")
local G, s = Mod.Game, Q.data
local region = require("region")
local stage = 0
Mod.OnFrame(function(t)
    if t<780 or stage==4 or Q.active() or not G.FieldReady() then return end
    if stage==0 then
        s.metChen, s.starterChoice1g, s.blueBattleCompleted = true, 1, true
        s.chenParcel, s.flyTowns = "delivered", 1025
        assert(G.GivePokemon(150,90))
        G.GetPartyMember(1).move1 = 85
        G.GetPartyMember(1).move2 = 19
        assert(G.GetInventory():Add(421) and G.GivePokedex())
        assert(G.Warp(451,98,47,0))
        stage=1
    elseif stage==1 and s.moonRoute3_6 then
        stage=2
        Q.run("journey-badge", function()
            local ok, fresh = registry.receiveBadge(region,2)
            assert(ok and fresh)
            stage=3
        end)
    elseif stage==3 then
        assert(G.BadgeHas(2)==1 and s.kantoBadges==4)
        assert(G.StartGameClear())
        stage=4
    end
end)
Mod.On("save.done",function(e)
    if stage==4 and (e.ok==true or e.ok==1) then
        print("journey-saved")
        stage=5
    end
end)
"""

RESUME = """
local registry = require("mods.regions.registry")
local G, s = Mod.Game, Q.data
local stage = 0
Mod.OnFrame(function(t)
    if t<780 or Q.active() or not G.FieldReady() then return end
    if stage==0 then
        assert(Mod.Storage.InStep() and s.moonRoute3_6 and s.kantoBadges==4)
        assert(s.flyTowns & 1025 == 1025 and G.GetPartyMember(1).move2==19)
        assert(G.Warp(428,46,270,1))
        stage=1
    elseif stage==1 and G.Zone()==428 then
        assert(G.BadgeHas(2)==1 and registry.GetRegion()=="kanto" and not registry.GetRegionForZone(389))
        print("journey-restored",t)
        stage=2
    elseif stage==2 and G.Zone()==754 then
        local pos=G.GetPlayer().position
        assert(pos.x==16 and pos.z==12 and G.BadgeHas(2)==1)
        print("journey-arrived")
        stage=3
    end
end)
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('game', 'save', 'data'):
        parser.add_argument('--' + name, type=Path, required=True)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix='kanto-journey-') as name:
        work = Path(name)
        entry = prepare(args, work) / 'main.lua'
        original = entry.read_text()

        def run(script, frames, keys, marker, touches=None):
            entry.write_text(original + script)
            cmd, env = window(args, work, frames)
            if touches:
                cmd.extend(['--screenshot-dir', work, '--screenshot', '5430,5650'])
                path = work / 'touch.txt'
                path.write_text(touches)
                cmd.extend(['--input', path])
            for key in [*(f'A@{t}:4' for t in range(40, 531, 35)), *keys]:
                cmd.extend(['--press', key])
            result = subprocess.run(cmd, cwd=work, env=env, stdout=subprocess.PIPE,
                                    stderr=subprocess.STDOUT, text=True, errors='replace', timeout=480)
            if result.returncode or 'Lua error' in result.stdout or result.stdout.count(marker) != 1:
                raise RuntimeError(result.stdout[-3200:])
            print(marker, flush=True)

        run(PLAY, 8900, ['UP@1050:18', *(f'A@{t}:4' for t in range(1120, 8550, 40))],
            'journey-saved')
        run(RESUME, 5900, ['X@2400:5', 'A@2480:5', 'A@2670:6', 'DOWN@2800:5', 'A@2910:5',
                           'R@3160:5', 'X@4680:5', 'DOWN@4910:6', 'DOWN@4960:6', 'DOWN@5010:6', 'A@5090:6',
                            'R@5510:6', 'B@5710:6'], 'journey-arrived', '3390 touch 62 83 4\n3580 touch 62 83 4\n')

        before, after = [case_pixels(work / f'eidos_boot_frame{t}_window.bmp')
                         for t in (5430, 5650)]
        check_portraits(before, 4)
        assert before == after, 'R should keep the restored Kanto badge case'
        print('journey-card-ok')


if __name__ == '__main__':
    main()
