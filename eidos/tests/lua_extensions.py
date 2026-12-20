"""Desktop integration tests. Use the zone 391 demo save with an empty party."""
import argparse
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]

FIELD = """
local G, Q = Mod.Game, Mod.Quest()
local started
Mod.OnFrame(function(t)
    if started or t < 555 or G.Zone() ~= 391 or not G.FieldReady() then return end
    started = true
    assert(G.PartyCount() == 0)
"""
MENU = FIELD + """
    for i=1,7 do
        assert(G.GivePokemon(24+i,12) == (i <= 6 and 'party' or 'box'))
        assert(G.DexCaught(24+i) == 1)
    end
    assert(G.GetBoxMember(1,1).species == 31)
    assert(Q.run('menu',function()
        assert(Q.choose('Where?', {'Hall','Roof','Shop'}, 2) == 2)
        assert(Q.choose('Continue?', {'Yes','No'}) == nil)
        print('menu-ok')
    end))
end)
"""
SHOP = FIELD + """
    assert(G.GivePokemon(25,12))
    assert(G.MoneySet(1000) == 0)
    local before = G.ItemCount(17)
    assert(Q.run('store',function()
        assert(Q.shop('Buy?', {{item=17,label='Potion',price=100,count=2}}) == 1)
        assert(G.ItemCount(17) == before + 2 and G.Money() == 900)
        local mon, slot = Q.choosePokemon('Pick',function() return 'Party' end)
        assert(slot == 1 and mon.species == 25)
        print('shop-ok')
    end))
end)
"""
INPUT = FIELD + """
    assert(Q.run('input',function()
        assert(Q.textInput('Name?',1) == 'A')
        print('input-ok')
    end))
end)
"""
BATTLE = FIELD + """
    assert(G.GivePokemon(4,5))
    assert(Q.run('wild',function()
        assert(Q.wildBattle(19,1) == G.OUTCOME_WIN)
        assert(G.FieldReady())
        print('wild-ok')
    end))
end)
"""
TERRAIN = """
local G, Q = Mod.Game, Mod.Quest()
local hit = false
Q.define{id="gym", title="Badge", start={zone=391},
    objectives={{id="badge", kind="obtainBadge", badge=0, text="Earn a badge"}}}
Q.register()
Q.map(391):onInteract(5,4,function() hit = true end)
Mod.OnFrame(function(t)
    if t == 930 then
        assert(hit and Q.status("gym") == "ACTIVE" and G.BadgeHas(0) == 0)
        assert(G.BadgeSet(0) == 0)
        local guide = assert(G.ControlNPC("guide",0))
        assert(guide:Teleport(5,3))
        local npc = Q.map(391):npc(0)
        assert(npc:sightDistance(4,1) == 2)
        assert(G.SetTileBlocked(5,4,true))
        assert(not npc:sightDistance(4,1))
        assert(G.SetTileBlocked(5,4,false))
        assert(npc:sightDistance(4,1) == 2)
        assert(G.SetTileBlocked(5,6,true))
    elseif t == 1020 then
        assert(Q.status("gym") == "REWARDED")
        assert(G.GetPlayer().position.z == 5)
        assert(G.SetTileBlocked(5,6,false))
    elseif t == 1190 then
        assert(G.GetPlayer().position.z > 5)
        print('terrain-ok')
    end
end)
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('game', 'save', 'data'):
        parser.add_argument('--' + name, type=Path, required=True)
    args = parser.parse_args()
    for source, marker, frames, keys in (
        (MENU, 'menu-ok', 1390, ['A@1010:5', 'B@1190:5']),
        (SHOP, 'shop-ok', 1450, ['A@1000:4', 'A@1210:4']),
        (INPUT, 'input-ok', 1650, ['A@1000:4', 'START@1100:4', 'A@1150:4', 'A@1240:4', 'A@1360:4']),
        (TERRAIN, 'terrain-ok', 1220, ['A@870:4', 'DOWN@945:18', 'DOWN@1100:18']),
        (BATTLE, 'wild-ok', 5050, [f'A@{n}:4' for n in range(1020, 4900, 35)]),
    ):
        with tempfile.TemporaryDirectory(prefix='eidos-lua-') as folder:
            root = Path(folder)
            profile = root / 'profile'
            (profile / 'saves').mkdir(parents=True)
            shutil.copyfile(args.save, profile / 'saves/pokeblack.sav')
            (profile / 'settings.ini').write_text('[layout]\nui_theme = kosmos\n[extras]\nbattle_models = 2\n')
            mod = root / 'npc-v2'
            shutil.copytree(ROOT / 'mods/npc-v2', mod)
            (mod / 'main.lua').write_text(source)
            cmd = [args.game.resolve(), '--profile-dir', profile, '--data-root', args.data.resolve(),
                   '--mod', mod, '--volume', '0', '--frames', str(frames)]
            for key in [f'A@{n}:4' for n in range(40, 531, 35)] + keys:
                cmd.extend(['--press', key])
            run = subprocess.run(cmd, cwd=root, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                 text=True, errors='replace', timeout=120)
            if run.returncode or 'Lua error |' in run.stdout or run.stdout.count(marker) != 1:
                raise RuntimeError(f'{marker} failed\n{run.stdout[-3000:]}')
            print(marker, flush=True)


if __name__ == '__main__':
    main()
