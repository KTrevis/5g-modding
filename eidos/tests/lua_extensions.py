"""Desktop integration tests. Use the zone 391 demo save with an empty party."""
import argparse
from pathlib import Path
import shutil
import subprocess
import tempfile

from lua_fixtures import ACTORS, MODS, SCENARIO_KIT, game_env, make_mod


FIELD = """
local Patrol = require("mods.actors.patrol")
local G, Q = Mod.Game, require('mods.scenario-kit.quest')
local started
Mod.OnFrame(function(t)
    if started or t < 555 or G.Zone() ~= 391 or not G.FieldReady() then return end
    started = true
    assert(G.PartyCount() == 0)
"""
GAME_CLEAR = """
    local cleared, saving
    Mod.On("game.cleared", function(e) cleared = e.team_count == 1 end)
    Mod.On("save.begin", function() saving = cleared end)
    Mod.On("save.done", function(e)
        assert(saving and (e.ok == true or e.ok == 1))
        print("clear-ok")
    end)
""" + FIELD + """
    assert(not G.StartGameClear())
    assert(G.GivePokemon(25, 12))
    assert(G.StartGameClear() and not G.StartGameClear())
end)
"""
AUDIO = FIELD + """
    local old = assert(G.FieldMusic())
    assert(G.MusicBusy() == false and G.PlaySound(1351))
    assert(not G.PlaySound(0) and not G.ChangeMusic(1351))
    assert(G.ChangeMusic(1010) and G.MusicBusy())
    local start = t
    Mod.OnFrame(function(now)
        if now == start + 110 then
            assert(G.FieldMusic() == 1010 and not G.MusicBusy())
            assert(G.ChangeMusic(old))
        elseif now == start + 240 then
            assert(G.FieldMusic() == old and not G.MusicBusy())
            print("audio-ok")
        end
    end)
end)
"""
JOURNAL = """
local Q = require('mods.scenario-kit.quest')
for i=1,512 do
    Q.define{id="entry"..i, title="Survey "..i, description=string.rep("x",160),
        start={zone=1}, objectives={{id="find",kind="catchSpecies",text="Find",count=2}}}
end
Q.register()
Mod.On("menu.open",function()
    assert(#Q.journal() == 512 and Q.journal("entry512")[1].title == "Survey 512")
    print("journal-ok")
end)
"""
CAMERA = """
local G = Mod.Game
local start, base
Mod.OnFrame(function(t)
    if not start then
        if t < 555 or G.Zone() ~= 391 or not G.FieldReady() then return end
        start = t
        base = assert(G.GetCameraTarget())
        assert(not base.owned and G.FocusCamera(7, 3, 24))
    elseif t == start + 8 then
        local p = assert(G.GetCameraTarget())
        assert(p.owned and p.remaining > 0 and p.remaining < 24)
    elseif t == start + 60 then
        local p = assert(G.GetCameraTarget())
        assert(p.owned and p.remaining == 0 and p.x == 7 and p.z == 3)
        assert(G.FollowPlayer())
    elseif t == start + 74 then
        local p = assert(G.GetCameraTarget())
        assert(not p.owned and p.x == base.x and p.z == base.z)
        print('camera-ok')
    end
end)
"""
DAYCARE = FIELD + """
    assert(select(2, G.GetDaycare()) == "empty")
    assert(G.GivePokemon(25, 12) == "party")
    assert(G.GivePokemon(35, 1) == "party")
    local mon = G.GetPartyMember(2)
    assert(mon:Rename("Star"))
    local pid = mon.personality
    assert(G.DepositDaycare(2, pid))
    assert(G.PartyCount() == 1 and not mon:IsValid())
    local d = assert(G.GetDaycare())
    assert(d.personality == pid and d.species == 35 and d.level == 1 and d.gained == 0 and d.price == 100)
    assert(G.MoneySet(99) == 0 and select(2, G.WithdrawDaycare(pid, d.price)) == "funds")
    assert(G.MoneySet(1000) == 0)
    Mod.OnFrame(function(now)
        if now ~= 1550 then return end
        local grown = assert(G.GetDaycare())
        assert(grown.level == 2 and grown.gained == 1 and grown.price == 200)
        assert(select(2, G.WithdrawDaycare(pid, d.price)) == "stale")
        assert(G.WithdrawDaycare(pid, grown.price) == 2 and G.Money() == 800)
        local returned = G.GetPartyMember(2)
        assert(returned.personality == pid and returned:Name() == "Star" and returned.level == 2)
        assert(not G.GetDaycare())
        print("daycare-ok")
    end)
end)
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
STORAGE = FIELD + """
    assert(not G.OpenPC())
    assert(G.GivePokemon(25,12))
    assert(Q.run("storage", function()
        assert(Q.openPC() and G.FieldReady())
        assert(G.GetPartyMember(1).species == 25)
        print("pc-ok")
    end))
end)
"""
TRADE = FIELD + """
    for i=1,6 do assert(G.GivePokemon(24+i,12) == 'party') end
    local mon = G.GetPartyMember(1)
    assert(mon:Rename("Sparky") and mon:Name() == "Sparky")
    local offer = {wanted=26, species=4, nickname="Ember", trainer="Lee", trainerId=12345, female=true}
    assert(not mon:Trade(offer) and mon:IsValid() and mon:Name() == "Sparky")
    offer.wanted = 25
    assert(mon:Trade(offer))
    assert(not mon:IsValid() and not mon:Rename("Stale"))
    local received = G.GetPartyMember(1)
    assert(received.species == 4 and received.level == 12 and received.otId == 12345)
    assert(received:Name() == "Ember" and not received:Rename("Stolen"))
    assert(G.PartyCount() == 6 and G.DexCaught(4) == 1 and G.GetPartyMember(2).species == 26)
    print("trade-ok")
end)
"""
MART = """
local selected
Mod.On("shop.buy", function(e)
    assert(e.item == 4 and e.price == 200)
    selected = true
end)
""" + FIELD + """
    assert(G.MoneySet(2000) == 0 and G.ItemCount(4) == 0)
    assert(Q.run("mart", function()
        assert(Q.openShop())
        assert(selected and G.FieldReady() and G.ItemCount(4) == 1 and G.Money() == 1800)
        assert(Q.openShop("sell"))
        assert(G.FieldReady() and G.ItemCount(4) == 0 and G.Money() == 1900)
        print("mart-ok")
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
local Patrol = require("mods.actors.patrol")
local G, Q = Mod.Game, require('mods.scenario-kit.quest')
local hit = false
Q.define{id="gym", title="Badge", start={zone=391},
    objectives={{id="badge", kind="obtainBadge", badge=0, text="Earn a badge"}}}
Q.register()
Q.map(391):onInteract(5,4,function() hit = true end)
Mod.OnFrame(function(t)
    if t == 930 then
        assert(hit and Q.status("gym") == "ACTIVE" and G.BadgeHas(0) == 0)
        assert(G.BadgeSet(0) == 0)
        local guide = assert(Patrol.ControlNPC("guide",0))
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
        (GAME_CLEAR, 'clear-ok', 4700, [f'A@{n}:4' for n in range(1100, 4500, 45)]),
        (AUDIO, 'audio-ok', 1180, []),
        (JOURNAL, 'journal-ok', 1250, ['X@960:4', 'B@1095:4']),
        (CAMERA, 'camera-ok', 1100, []),
        (DAYCARE, 'daycare-ok', 1600,
         [f'{direction}@{900+i*80}:20' for i, direction in enumerate(['DOWN', 'UP'] * 4)]),
        (MENU, 'menu-ok', 1390, ['A@1010:5', 'B@1190:5']),
        (STORAGE, 'pc-ok', 2050, [f'B@{n}:4' for n in range(1100, 1741, 80)]),
        (TRADE, 'trade-ok', 1150, []),
        (MART, 'mart-ok', 2350,
         [f'A@{n}:4' for n in range(940, 1220, 55)] +
         [f'B@{n}:4' for n in range(1290, 1420, 60)] +
         [f'A@{n}:4' for n in range(1710, 2000, 55)] +
         [f'B@{n}:4' for n in range(2070, 2270, 60)]),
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
            mod = make_mod(root, source=source, dependencies=["actors", "battle-kit", "scenario-kit"])
            cmd = [args.game.resolve(), '--profile-dir', profile, '--data-root', args.data.resolve(),
                   '--window', '--windowed', '--layout', 'one',
                   '--mod', f"{ACTORS};{MODS / 'battle-kit'};{SCENARIO_KIT};{mod}", '--volume', '0', '--frames', str(frames)]
            for key in [f'A@{n}:4' for n in range(40, 531, 35)] + keys:
                cmd.extend(['--press', key])
            run = subprocess.run(cmd, cwd=root, env=game_env(), stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                 text=True, errors='replace', timeout=120)
            if run.returncode or 'Lua error |' in run.stdout or run.stdout.count(marker) != 1:
                raise RuntimeError(f'{marker} failed\n{run.stdout[-3000:]}')
            print(marker, flush=True)


if __name__ == '__main__':
    main()
