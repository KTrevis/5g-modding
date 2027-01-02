"""One private adventure across two Eidos processes. Never edit the user's save."""
import argparse
from pathlib import Path
import subprocess
import tempfile

from kanto_window import fly_steps, prepare, window
from kanto_card import case_pixels, check_portraits

# Use the native Hall of Fame save to exercise the asynchronous completion
# callback. Only the first launch seeds a team, story flags and Fly visits.
PLAY = """
local registry = require("mods.regions.registry")
local G, s = Mod.Game, Q.data
local region = require("campaign.region")
local stage = 0
Mod.OnFrame(function(t)
    if stage==4 or Q.active() or not G.FieldReady() then return end
    if stage==0 then
        s.metChen, s.starterChoice1g, s.blueBattleCompleted = true, 1, true
        s.chenParcel, s.flyTowns, s.moonRoute3_6 = "delivered", 1025, true
        assert(G.GivePokemon(150,90))
        G.GetPartyMember(1).move1 = 85
        G.GetPartyMember(1).move2 = 19
        assert(G.GetInventory():Add(421) and G.GivePokedex())
        assert(G.Warp(428,46,270,1))
        stage=1
    elseif stage==1 and G.Zone()==428 then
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
        print("test:journey-saved")
        stage=5
    end
end)
"""

RESUME = """
local registry = require("mods.regions.registry")
local G, s = Mod.Game, Q.data
local stage = 0
Mod.OnFrame(function(t)
    if Q.active() or not G.FieldReady() then return end
    if stage==0 then
        assert(Mod.Storage.InStep() and s.moonRoute3_6 and s.kantoBadges==4)
        assert(s.flyTowns & 1025 == 1025 and G.GetPartyMember(1).move2==19)
        assert(G.Warp(428,46,270,1))
        stage=1
    elseif stage==1 and G.Zone()==428 then
        assert(G.BadgeHas(2)==1 and registry.GetRegion()=="kanto" and not registry.GetRegionForZone(389))
        print("test:journey-restored")
        stage=2
    elseif stage==2 and G.Zone()==754 then
        local pos=G.GetPlayer().position
        assert(pos.x==16 and pos.z==12 and G.BadgeHas(2)==1)
        print("test:journey-arrived")
        stage=3
    end
end)
"""


def check_menu_labels(frame):
    # Sample the text of each Kosmos button, excluding its icon and border.
    rgb = subprocess.check_output([
        'ffmpeg', '-v', 'error', '-i', frame, '-vf', 'scale=640:360',
        '-pix_fmt', 'rgb24', '-f', 'rawvideo', '-',
    ])
    for row, name in enumerate(('party', 'dex', 'bag', 'trainer', 'save', 'options')):
        top = 50 + 44 * row
        offsets = (3 * (640*y + x) for y in range(top, top+22) for x in range(505, 616))
        ink = sum(min(rgb[p:p+3]) >= 175 for p in offsets)
        if ink < 8:
            raise AssertionError(f'Expected a visible {name} label, found {ink} light text pixels')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('game', 'save', 'data'):
        parser.add_argument('--' + name, type=Path, required=True)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix='kanto-journey-') as name:
        work = Path(name)
        entry = prepare(args, work) / 'main.lua'
        (work / 'profile/settings.ini').write_text('[layout]\nui_theme = kosmos\n[extras]\nbattle_models = 2\n')
        original = entry.read_text()

        def run(script, steps, marker):
            entry.write_text(original + script)
            cmd, env = window(args, work, steps=steps, reuse_profile=True)
            cmd.extend(['--screenshot-dir', work])
            result = subprocess.run(cmd, cwd=work, env=env, stdout=subprocess.PIPE,
                                    stderr=subprocess.STDOUT, text=True, errors='replace', timeout=480)
            if result.returncode or 'Lua error' in result.stdout or result.stdout.count(marker) != 1:
                raise RuntimeError(result.stdout[-3200:])
            print(marker, flush=True)

        run(PLAY, 'await journey-saved A\nquit', 'journey-saved')
        run(RESUME, 'await journey-restored\n' + fly_steps("R", 62, 83) + """await journey-arrived
key X
wait ready_field-menu 1
key DOWN
key DOWN
key DOWN
wait ready_field-menu 1
shot menu
key A
wait ready_card 1
shot before
key R
wait ready_card 1
shot after
key B
wait ready_field-menu 1
quit""", 'journey-arrived')

        check_menu_labels(work / 'menu.bmp')
        before, after = [case_pixels(work / f'{name}.bmp') for name in ('before', 'after')]
        check_portraits(before, 4)
        assert before == after, 'R should keep the restored Kanto badge case'
        print('journey-menu-ok journey-card-ok')


if __name__ == '__main__':
    main()
