"""Desktop integration tests. Use the zone 391 demo save with an empty party."""
import argparse
from pathlib import Path
import shutil
import subprocess
import tempfile

from lua_fixtures import ACTORS, MODS, SCENARIO_KIT, game_command, game_env, make_mod


SERVICES = """
local services = require("mods.scenario-kit.services")
services.patrol = require("mods.actors.patrol")
services.combat = require("mods.battle-kit.orchestrate")
services.shop = require("mods.shop-kit.shop")
local Patrol = services.patrol
local G, Q = Mod.Game, require('mods.scenario-kit.quest')
"""
FIELD = SERVICES + """
local started
Mod.OnFrame(function(t)
    if started or G.Zone() ~= 391 or not G.FieldReady() then return end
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
    local stage = 1
    Mod.OnFrame(function()
        if G.MusicBusy() then return end
        if stage == 1 then
            stage = 2
            assert(G.FieldMusic() == 1010 and not G.MusicBusy())
            assert(G.ChangeMusic(old))
        elseif stage == 2 then
            stage = 3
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
local base, phase
Mod.OnFrame(function()
    if not phase then
        if G.Zone() ~= 391 or not G.FieldReady() then return end
        base = assert(G.GetCameraTarget())
        assert(not base.owned and G.FocusCamera(7, 3, 24))
        phase = "start"
    elseif phase == "start" then
        local p = assert(G.GetCameraTarget())
        assert(p.owned and p.remaining > 0, "camera stopped before the pan was observed")
        if p.remaining < 24 then phase = "panning" end
    elseif phase == "panning" and G.GetCameraTarget().remaining == 0 then
        phase = "follow"
        local p = assert(G.GetCameraTarget())
        assert(p.owned and p.remaining == 0 and p.x == 7 and p.z == 3)
        assert(G.FollowPlayer())
    elseif phase == "follow" and not G.GetCameraTarget().owned
        and G.GetCameraTarget().x == base.x and G.GetCameraTarget().z == base.z then
        phase = "done"
        local p = assert(G.GetCameraTarget())
        assert(not p.owned and p.x == base.x and p.z == base.z)
        print('camera-ok')
    end
end)
"""
FOLLOWERS = """
local G, phase = Mod.Game, "start"
Mod.OnFrame(function()
    if not G.FieldReady() then return end
    local pos = G.GetPlayer().position
    if phase == "start" then
        assert(G.Zone() == 391 and G.GivePokemon(25, 12) == "party")
        assert(G.Warp(391, 2, 5, 3))
        phase = "warp"
    elseif phase == "warp" and pos.x == 2 then
        phase = "walk"
    elseif phase == "walk" then
        if pos.x < 5 then G.HoldDirections(3) return end
        phase = "done"
        print("followers-ok")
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
    local direction = 1
    Mod.OnFrame(function()
        if not direction or not G.FieldReady() then return end
        if G.GetDaycare().gained == 0 then
            local z = G.GetPlayer().position.z
            if z >= 6 then direction = 0 elseif z <= 5 then direction = 1 end
            G.HoldDirections(direction)
            return
        end
        direction = nil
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
REPEL = FIELD + """
    local bag = G.GetInventory()
    local before = G.ItemCount(79)
    assert(G.RepelSteps() == 0 and bag:Add(79, 2))
    assert(G.UseRepel(79), "Repel did not start")
    assert(G.RepelSteps() == 100 and G.ItemCount(79) == before + 1)
    assert(not G.UseRepel(79), "A second Repel replaced the active one")
    assert(G.RepelSteps() == 100 and G.ItemCount(79) == before + 1)
    print("repel-ok")
end)
"""
TRADE = FIELD + """
    for i=1,6 do assert(G.GivePokemon(24+i,12) == 'party') end
    local mon = G.GetPartyMember(1)
    assert(mon:Rename("Sparky") and mon:Name() == "Sparky")
    local offer = {wanted=26, species=4, nickname="Ember", trainer="Lee", trainerId=12345, female=true}
    assert(not mon:Trade(offer) and mon:IsValid() and mon:Name() == "Sparky")
    offer.wanted = 25
    -- The trade scene yields until the game has replaced the party slot.
    assert(Q.run("trade", function()
        assert(mon:Trade(offer))
        assert(not mon:IsValid() and not mon:Rename("Stale"))
        local received = G.GetPartyMember(1)
        assert(received.species == 4 and received.level == 12 and received.otId == 12345)
        assert(received:Name() == "Ember" and not received:Rename("Stolen"))
        assert(G.PartyCount() == 6 and G.DexCaught(4) == 1 and G.GetPartyMember(2).species == 26)
        print("trade-ok")
    end))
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
TERRAIN = SERVICES + """
local hit, phase, held = false, "start", 0
Q.define{id="gym", title="Badge", start={zone=391},
    objectives={{id="badge", kind="obtainBadge", badge=0, text="Earn a badge"}}}
Q.register()
Q.map(391):onInteract(5,4,function() hit = true end)
Mod.OnFrame(function(t)
    if not G.FieldReady() then return end
    if phase == "start" then
        phase = "talk"
        print("test:interact")
    elseif phase == "talk" and hit then
        phase = "blocked"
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
    elseif phase == "blocked" then
        if held < 18 then
            G.HoldDirections(1)
            held = held + 1
            return
        end
        phase = "open"
        assert(Q.status("gym") == "REWARDED")
        assert(G.GetPlayer().position.z == 5)
        assert(G.SetTileBlocked(5,6,false))
    elseif phase == "open" then
        if G.GetPlayer().position.z == 5 then G.HoldDirections(1); return end
        phase = "done"
        assert(G.GetPlayer().position.z > 5)
        print('terrain-ok')
    end
end)
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('game', 'save', 'data'):
        parser.add_argument('--' + name, type=Path, required=True)
    parser.add_argument("--case", action="append", help="Run the named probe, e.g. audio-ok")
    args = parser.parse_args()
    probes = (
        (GAME_CLEAR, 'clear-ok', 'await clear-ok A'),
        (AUDIO, 'audio-ok', ''),
        (JOURNAL, 'journal-ok', 'wait ready_field 1\nkey X\nwait ready_field-menu 1\nkey B'),
        (CAMERA, 'camera-ok', ''),
        (FOLLOWERS, 'followers-ok', ''),
        (DAYCARE, 'daycare-ok', ''),
        (MENU, 'menu-ok', 'wait question 1\nkey A\nwait question 1\nkey B'),
        (STORAGE, 'pc-ok', 'wait pc 1\nmash field B 8'),
        (REPEL, 'repel-ok', ''),
        (TRADE, 'trade-ok', 'await trade-ok A'),
        (MART, 'mart-ok', 'wait shop_list 1\nkey A\nwait shop_qty 1\nkey A\n'
              'wait shop_confirm 1\nkey A\n' + 'wait shop_message 1\nkey A\n' * 2 +
              'wait shop_list 1\nkey B\n'
              'wait ready_bag_list 1\nkey A\nwait bag_confirm 1\nkey A\nmash field B 8'),
        (SHOP, 'shop-ok', 'wait question 1\nkey A\nwait ready_party_pick 1\nkey A'),
        (INPUT, 'input-ok', 'wait ready_name_length_0 1\nkey A\nwait name_length_1 1\nkey START\nmash field A 15'),
        (TERRAIN, 'terrain-ok', 'await interact\nkey A'),
        (BATTLE, 'wild-ok', 'await wild-ok A'),
    )
    unknown = set(args.case or ()) - {marker for _, marker, _ in probes}
    if unknown:
        parser.error(f"Unknown probes: {sorted(unknown)}")
    for source, marker, steps in probes:
        if args.case and marker not in args.case:
            continue
        with tempfile.TemporaryDirectory(prefix='eidos-lua-') as folder:
            root = Path(folder)
            profile = root / 'profile'
            (profile / 'saves').mkdir(parents=True)
            shutil.copyfile(args.save, profile / 'saves/pokeblack.sav')
            (profile / 'settings.ini').write_text('[layout]\nui_theme = kosmos\n[extras]\nbattle_models = 2\n')
            script = root / 'steps'
            if not steps.startswith('await ' + marker):
                steps += f'\nawait {marker}'
            script.write_text(f'mash field A 35\n{steps}\nquit\n')
            source = source.replace(marker, 'test:' + marker)
            mod = make_mod(root, source=source, dependencies=["actors", "battle-kit", "scenario-kit", "shop-kit"])
            env = game_env(EIDOS_UI_SCRIPT=str(script))
            if marker == "followers-ok":
                table = mod / "eidos/tables/followers.txt"
                table.parent.mkdir(parents=True)
                table.write_text("following = on\n25 = 0x101A\n")
                env["EIDOS_FOLLOW_LOG"] = "1"
            mods = f"{ACTORS};{MODS / 'battle-kit'};{MODS / 'shop-kit'};{SCENARIO_KIT};{mod}"
            cmd = game_command(args, profile, mods, env)
            run = subprocess.run(cmd, cwd=root, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                 text=True, errors='replace', timeout=120)
            if run.returncode or 'Lua error |' in run.stdout or run.stdout.count(marker) != 1:
                raise RuntimeError(f'{marker} failed\n{run.stdout[-3000:]}')
            if marker == "followers-ok":
                for event in ("picture 4122 0", "made 1 391", "walks 4 5"):
                    if f"eidos: following: {event}" not in run.stdout:
                        raise RuntimeError(f"Expected follower event {event}\n{run.stdout[-1500:]}")
            print(marker, flush=True)


if __name__ == '__main__':
    main()
