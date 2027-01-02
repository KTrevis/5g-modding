"""Check Kanto NPCs, machines and travel on a copy of the zone 391 demo save."""
import argparse
import hashlib
from pathlib import Path
import struct
import subprocess
import sys
import tempfile

from kanto_window import ROOT, fly_steps, prepare, window

sys.path.insert(0, str(ROOT / 'eidos/tools'))
from battle_spots import narc


def check_trainer_text(data):
    # Rebuild the profiles from the unmodified ROM. Pin the pre-migration
    # records, parties and all 63 speech triggers and strings without shipping them.
    trainers = sorted([26, 33, 34, 42, 575, 434, 11, 12, 21, 22, 23, 24, 25, 131,
                       228, 229, 230, 231, 13, 1, 53, 90, 91, 591])
    records, parties = (narc(data / f'a/0/9/{i}') for i in (2, 3))
    pairs = list(struct.iter_unpack('<HH', narc(data / 'a/0/9/0')[0]))
    result = subprocess.run(['lua', '-', *map(str, trainers)], input="""
        Mod = {Game = {CopyTrainer = function(name, source, slots, lines, intro, seed)
            print(seed, source, table.concat(slots, ","), intro or 0)
            for _, kind in ipairs({17,19,20,1}) do
                if lines[kind] then print(kind, lines[kind]) end
            end
            return 616
        end}}
        package.path = "mods/kanto/?.lua;" .. package.path
        local copy = require("data.trainer_rows")
        for _, key in ipairs(arg) do assert(copy(tonumber(key), "Test") == 616) end
    """, text=True, capture_output=True, check=True, cwd=ROOT)
    rows = iter(result.stdout.splitlines())
    digest = hashlib.sha256()
    for key in trainers:
        seed, source, slots, intro = next(rows).split()
        assert int(seed) == key
        record = bytearray(records[int(source)])
        party = parties[int(source)]
        width = (8, 16, 10, 18)[record[0]]
        slots = list(map(int, slots.split(',')))
        assert all(1 <= i <= record[3] for i in slots)
        record[1], record[3] = int(intro) or record[1], len(slots)
        digest.update(record)
        for i in slots:
            digest.update(party[(i-1)*width:i*width])
        for trainer, kind in pairs:
            if trainer == key and kind in (17, 19, 20, 1):
                actual, text = next(rows).split('\t')
                assert int(actual) == kind and text
                digest.update(bytes([kind]) + text.encode() + b'\0')
    assert not list(rows)
    assert digest.hexdigest() == "29f9925e2f1e4492ba2a48a452277f4bc068841cd92966aa6b899b58c7f5113c"
    print("kanto-trainer-text-ok (24 profiles, 63 messages)")


# Append to a disposable copy so we can inspect the mod's own actor handles.
SCENARIO = """
local G = Mod.Game
local stops = {
    {429, 43, 235, 2, "sample", "ledges"},
    {434, 48, 188, 0, "sleepy", "granddaughter"},
    {442, 34, 72, 0, "kenon_forest_friends", "kenon_forest_balls", "forestAntidote", "forestBall",
        "forestPotion", "kenon_bug_catcher_1", "kenon_bug_catcher_2", "kenon_bug_catcher_3"},
    {443, 44, 57, 0, "pewter-guide"},
    {446, 8, 14, 0, "gym-guide"},
}
local at, sample, potions = 0
Mod.OnFrame(function(t)
    if Q.active() or at > #stops or not G.FieldReady() then return end
    local bag = G.GetInventory()
    if at == 0 then
        assert(G.Zone() == 391)
        local name = G.GetPlayer().name
        assert(name and name ~= "", "Missing trainer name in offline dialogue")
        Q.data.metChen, Q.data.starterChoice1g, Q.data.blueBattleCompleted = true, 2, true
        potions = bag:Count(17)
        for id = 628, 643 do
            assert(bag:Add(id) and bag:Count(id) == 1, "Kanto item " .. id)
        end
        -- TM96 to TM122. Mew has all 27 compatibility bits and Magikarp has none.
        local moves = {317, 5, 18, 352, 55, 69, 86, 100, 202, 68, 157, 161, 120, 347,
                       102, 36, 14, 6, 99, 129, 121, 130, 118, 90, 143, 66, 25}
        for i, move in ipairs(moves) do
            assert(G.SpeciesLearns(151, 0, move, 5) & 2 == 2, "Mew missing TM" .. (95+i))
            assert(G.SpeciesLearns(129, 0, move, 5) & 2 == 0, "Magikarp accepted TM" .. (95+i))
        end
        assert(G.SpeciesLearns(1, 0, 202, 5) & 2 == 2, "Bulbasaur missing TM104")
        assert(G.SpeciesLearns(1, 0, 352, 5) & 2 == 0, "Bulbasaur accepted TM99")
    else
        local stop = stops[at]
        if G.Zone() ~= stop[1] then return end
        if at == 1 and not Q.data.route1Potion then
            if not sample then print("test:sample") sample = true end
            return
        end
        assert(G.Zone() == stop[1] and not Q.active())
        assert(Q.data.route1Potion and bag:Count(17) == potions + 1)
        for i = 5, #stop do
            local actor = assert(Mod.Loaded["mods.actors.patrol"].GetNPC(stop[i]), stop[i])
            assert(actor:Inspect().object >= 0x8000)
        end
    end
    at = at + 1
    local dst = stops[at]
    if not dst then print("kanto-pilot-ok") return end
    assert(G.Warp(dst[1], dst[2], dst[3], dst[4]))
end)
"""


# Bypass the story trigger to check the engine's independent protection.
# Refuse any wild event before battle and report it as a failure.
EMPTY_PARTY = """
local G, stage, attempts = Mod.Game, 0, 0
Mod.On("encounter.wild", function() attempts = attempts + 1 return true end)
Mod.OnFrame(function()
    if not G.FieldReady() or Q.active() then return end
    if stage == 0 then
        assert(G.Zone() == 391 and G.PartyCount() == 0)
        stage = 1
        assert(G.Warp(429, 48, 242, 0))
    elseif stage == 1 and G.Zone() == 429 then
        stage = 2
        assert(Q.run("walk-grass", function()
            local path = {{49,242}, {49,241}, {48,241}, {48,242}}
            for lap = 1, 24 do
                for _, cell in ipairs(path) do
                    assert(G.Zone() == 429 and G.PartyCount() == 0)
                    assert(Q.player:walkTo(cell[1], cell[2]))
                end
            end
            assert(attempts == 0, "expected no wild encounters, observed " .. attempts)
            print("kanto-empty-party-ok")
        end))
    end
end)
"""


# Walk across the real zone boundary. A respawn at the same coordinates
# would pass a position-only check but lose the actor and its animation.
ESCORT = """
local G = Mod.Game
local guide, previous, crossed, faced, entered, finished, heardOak, heardTown
local escortStarted, escortReady, closest
Mod.On("encounter.wild", function() return true end)
Mod.OnFrame(function(t)
    if finished then return end
    if not escortStarted then
        if not G.FieldReady() then return end
        escortStarted = true
        assert(G.Warp(429, LANE, 246, 0))
        return
    elseif not escortReady then
        if G.Zone() ~= 429 or not G.FieldReady() then return end
        escortReady = true
        print("test:escort-ready")
    end
    if G.Zone() == 429 then
        local p = G.GetPlayer().position
        if p then closest = math.min(closest or p.z, p.z) end
    end
    local actor = Mod.Loaded["mods.actors.patrol"].GetNPC("guide")
    if actor then
        guide = guide or actor
        assert(guide == actor)
        local pos = actor:Inspect()
        if not pos then return end
        if previous then
            assert(math.abs(pos.x - previous.x) + math.abs(pos.z - previous.z) <= 1)
        end
        previous = pos
        local track = G.FieldMusic()
        if pos.zone == 429 and track == 2093 then heardOak = true end
        if pos.zone == 428 then
            crossed = true
            if track == 2120 then heardTown = true end
        end
        if pos.x == 54 and pos.z == 269 and pos.dir == 0 then faced = true end
        if pos.x == 54 and pos.z == 268 then
            assert(crossed and faced and pos.dir == 0)
            entered = true
        end
    elseif guide then
        assert(entered and heardOak and heardTown)
        if G.Zone() == 433 and Q.active() == "starter" then
            assert(closest == 244, "expected Oak to stop at z=244, observed " .. tostring(closest))
            finished = true
            print("kanto-escort-ok-LANE")
        end
    end
end)
"""


# First two ordinary fights share the same party size. Neither should inherit
# the donor row's AI, dialogue, money, or the other trainer's team.
TRAINERS = """
local G = Mod.Game
local phase, first, second, funds = 0
Mod.On("battle.trainer_mon", function(e)
    assert(e.index == 0 and e.level == 14 and e.trainer_id >= 616)
    if phase == 1 then
        assert(e.species == 21 and e.ability == 51 and e.move1 == 64)
        first = e.trainer_id
    else
        assert(phase == 2 and e.species == 39 and e.ability == 56 and e.move1 == 47)
        second = e.trainer_id
    end
end)
Mod.OnFrame(function(t)
    if phase == 3 or Q.active() or not G.FieldReady() then return end
    if phase == 0 then
        local state = Q.data
        state.metChen, state.starterChoice1g, state.blueBattleCompleted = true, 1, true
        state.chenParcel = "delivered"
        assert(G.GivePokemon(150,90))
        G.GetPartyMember(1).move1 = 85
        funds = G.GetPlayer().money
        assert(G.Warp(451,98,47,0))
        phase = 1
    elseif phase == 1 and G.Zone() == 451 and not Q.data.moonRoute3_6 then
        G.HoldDirections(0)
    elseif phase == 2 and G.GetPlayer().position.x == 114 and not Q.data.moonRoute3_8 then
        G.HoldDirections(1)
    elseif phase == 1 and Q.data.moonRoute3_6 then
        assert(first and G.GetPlayer().money == funds + 224)
        assert(G.Warp(451,114,44,1))
        phase = 2
    elseif phase == 2 and Q.data.moonRoute3_8 then
        assert(second and first ~= second and G.GetPlayer().money == funds + 448)
        phase = 3
        print("kanto-trainers-ok")
    end
end)
"""


# The field heap in Vermilion has little contiguous space for the menu background.
ROAMERS = """
local G, state = Mod.Game, Q.data
local phase = 0
Mod.OnFrame(function()
    if Q.active() or not G.FieldReady() then return end
    if phase == 0 then
        state.metChen, state.starterChoice1g, state.blueBattleCompleted = true, 1, true
        state.chenParcel, state.leagueChampion = "delivered", true
        state.eonIntro, state.seviiNetwork = true, 7
        assert(G.GivePokemon(18,65))
        G.GetPartyMember(1).move1 = 19
        assert(G.GetInventory():Add(421))
        assert(G.GivePokedex())
        assert(G.Warp(545,134,278,1))
        phase = 1
    elseif phase == 1 and G.Zone() == 545 then
        if G.BadgeHas(2) == 0 then G.BadgeSet(2) end
        -- Starter 1 puts Suicune in slot 2. Only Entei and Raikou roam.
        assert(state.roamerRoute and not state.roamer2Route and state.roamer3Route and state.latiasRoute)
        phase = 2
        print("test:roamers-ready")
    elseif phase == 3 then
        phase = 4
        print("kanto-roamers-ok")
    end
end)
Mod.On("menu.build", function() if phase == 2 then phase = 3 end end)
"""


FLY = """
local G, state = Mod.Game, Q.data
local started, allowed, denied, arrived
local taught, flyChecks = TAUGHT, 0
Mod.On("move.known", function(e)
    if e.site ~= 2 or e.slot ~= 0 then return end
    if e.move == 19 then
        allowed = e.known == 1
        flyChecks = flyChecks + 1
    end
    if e.move == 57 then denied = e.known == 0 end
end)
Mod.OnFrame(function(t)
    if arrived or Q.active() or not G.FieldReady() then return end
    if not started then
        started = true
        state.metChen, state.starterChoice1g, state.blueBattleCompleted = true, 1, true
        state.chenParcel, state.flyTowns = "delivered", 2047
        assert(G.GivePokemon(18,43))
        local mon = G.GetPartyMember(1)
        mon.move1, mon.move2, mon.move3, mon.move4 = taught and 19 or 33, 57, 0, 0
        assert(G.GetInventory():Add(421))
        assert(G.GivePokedex())
        assert(G.Warp(428,46,270,1))
    elseif G.Zone() == 428 and G.BadgeHas(2) == 0 then
        assert(G.BadgeSet(2) == 0 and G.BadgeHas(2) == 1)
        print("test:fly-ready")
    elseif G.Zone() == 754 then
        local pos = G.GetPlayer().position
        assert(allowed and denied, "Expected Fly to be available and Surf to be locked")
        if not taught then
            assert(flyChecks == 1, "Expected one Fly command, checked " .. flyChecks .. " times")
        end
        assert(pos.x == 16 and pos.z == 12, ("Expected Indigo Plateau (16,12), got (%d,%d)"):format(pos.x, pos.z))
        arrived = true
        print("FLY_OK")
    end
end)
"""

# Exercise the engine independently of the campaign. Only this temporary
# test mod registers a second region. The shipped campaign remains Kanto-only.
ROUND_TRIP = """
local registry = require("mods.regions.registry")
local G, state = Mod.Game, Q.data
local stage, tested = 0, false
local function testMaps()
    assert(registry.SetRegions({
        {id="kanto", name="Kanto", zones={428}, badges="kantoBadges", travel=true, visited=1, towns={{zone=428,x=44,z=261}}},
        {id="unova", name="Unova", native=true, zones={389}, badges="testBadges", travel=true, visited=1, towns={{zone=389}}},
    }, state))
end
Mod.OnFrame(function(t)
    if stage == 4 or Q.active() or not G.FieldReady() then return end
    if stage == 0 then
        state.metChen, state.starterChoice1g, state.blueBattleCompleted = true, 1, true
        state.chenParcel = "delivered"
        assert(G.GivePokemon(18,43))
        G.GetPartyMember(1).move1 = 19
        assert(G.GetInventory():Add(421))
        assert(G.GivePokedex())
        assert(G.Warp(428,46,270,1))
        stage = 1
    elseif stage == 1 and G.Zone() == 428 then
        assert(G.Zone() == 428)
        testMaps()
        assert(registry.GetRegion()=="kanto" and G.BadgeHas(2)==0)
        G.BadgeSet(2)
        G.BadgeSet(6)
        registry.SyncRegionBadges(state)
        assert(state.kantoBadges==68 and state.testBadges==0)
        assert(G.Warp(389,782,750,1))
        stage = 2
    elseif stage == 2 and G.Zone() == 389 and not tested then
        assert(registry.GetRegion()=="unova" and G.BadgeHas(2)==0 and G.BadgeHas(6)==0)
        G.BadgeSet(2)
        registry.SyncRegionBadges(state)
        assert(state.kantoBadges==68 and state.testBadges==4)
        tested=true
        print("test:fly-ready")
    elseif stage == 2 and G.Zone() == 428 and tested then
        local pos = G.GetPlayer().position
        assert(pos.x == 44 and pos.z == 261, ("Expected Kanto (44,261), got (%d,%d)"):format(pos.x, pos.z))
        testMaps()
        assert(G.BadgeHas(6)==1 and G.BadgeHas(2)==1)
        stage = 3
        print("test:return-ready")
    elseif stage == 3 and G.Zone() == 389 then
        local pos = G.GetPlayer().position
        assert(pos.x == 782 and pos.z == 750, ("Expected Unova (782,750), got (%d,%d)"):format(pos.x, pos.z))
        assert(G.BadgeHas(6)==0 and G.BadgeHas(2)==1)
        stage = 4
        print("kanto-round-trip-ok")
    end
end)
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('game', 'save', 'data'):
        parser.add_argument('--' + name, type=Path, required=True)
    parser.add_argument('--case', action='append', choices=(
        'pilot', 'trainers', 'escort-48', 'escort-49', 'empty-party',
        'fly', 'fly-hm', 'round-trip', 'restart', 'roamers'))
    args = parser.parse_args()
    check_trainer_text(args.data)
    with tempfile.TemporaryDirectory(prefix='eidos-kanto-') as folder:
        root = Path(folder)
        mod = prepare(args, root)
        entry = mod / 'main.lua'
        original = entry.read_text(encoding='utf-8')

        def run_scene(scene, marker, steps="", button="A"):
            case = marker.removeprefix('kanto-').replace('-ok', '')
            if args.case and case not in args.case:
                return
            entry.write_text(original + scene.replace(marker, "test:" + marker), encoding='utf-8')
            cmd, env = window(args, root, steps=steps + f"await {marker} {button}\nquit")
            env["EIDOS_NO_AUDIO"] = "1"
            run = subprocess.run(cmd, cwd=root, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                 text=True, errors='replace', timeout=420)
            if run.returncode or 'Lua error' in run.stdout or run.stdout.count(marker) != 1:
                raise RuntimeError(run.stdout[-3000:])
            print(marker)

        # A soft reset must replace the Lua instance. Two live instances
        # would both start Blue's duel on the same step out of the lab.
        run_scene("""
local beforeReset, resumed, opened
print("test:vm-loaded")
Q.map(391):onInteract(5,4,function()
    beforeReset = true
    assert(Mod.Game.ShowReward({species=4}, "Charmander", nil, 0))
    print("test:reward-open")
end)
Mod.On("menu.open",function()
    assert(not beforeReset, "Kanto survived the soft reset")
    resumed = true
end)
Mod.OnFrame(function()
    if resumed and not opened and Mod.Game.FieldReady() then
        assert(Mod.Game.Zone() == 391, "Save did not resume")
        assert(Mod.Game.AddPartyMember(21, 5))
        assert(Mod.Game.OpenPC())
        opened = true
        print("kanto-restart-ok")
    end
end)
""", 'kanto-restart-ok', """await vm-loaded
wait ready_field 1
key A
await reward-open
key L+R+START+SELECT 8
await vm-loaded
wait ready_field 1
key X
wait ready_field-menu 1
key B
wait pc 1
""")
        run_scene(SCENARIO, 'kanto-pilot-ok', 'await sample\nkey A\n', 'B')
        run_scene(TRAINERS, 'kanto-trainers-ok')
        run_scene(EMPTY_PARTY, 'kanto-empty-party-ok', button='')
        for lane in (48, 49):
            # Keep pressing north after the trigger, as a player would.
            north = 'UP' if lane == 48 else 'UP+B'
            run_scene(ESCORT.replace('LANE', str(lane)), f'kanto-escort-ok-{lane}',
                      f'await escort-ready\nkey {north} 60\n')
        run_scene(ROAMERS, 'kanto-roamers-ok', """await roamers-ready
wait ready_field 1
key X
wait ready_field-menu 1
key A
wait ready_party_pick 1
key A
wait ready_party_menu 1
key DOWN
key A
wait ready_townmap 1
key B
wait ready_party_pick 1
key B
wait ready_field-menu 1
key B
wait ready_field 1
""", 'B')
        for case, taught in (('fly', 'true'), ('fly-hm', 'false')):
            marker = f'kanto-{case}-ok'
            run_scene(FLY.replace('TAUGHT', taught).replace('FLY_OK', marker), marker,
                      'await fly-ready\n' + fly_steps("R", 62, 83))
        run_scene(ROUND_TRIP, 'kanto-round-trip-ok',
                  'await fly-ready\n' + fly_steps("R", 105, 113)
                  + 'await return-ready\n' + fly_steps("L", 232, 158, confirm=True))


if __name__ == '__main__':
    main()
