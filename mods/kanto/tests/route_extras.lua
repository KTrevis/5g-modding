-- Run from the repository root with lua mods/kanto/tests/route_extras.lua.
package.path = "mods/kanto/?.lua;" .. package.path
package.loaded.trainer_looks = {} -- Fixed poses. Turning has its own test in trainer-kit.
local specs, state, party, bag = {}, {}, {}, {}
local count, full, yes, outcome, line, intro, battleCount, definitions, whiteouts = 0, false, 1, 0, "", "", 0, 0, 0
local G = {
    OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
    GetParty = function() return party end, PartyCount = function() return #party end,
    DexCaught = function(id) if count then return id <= count and 1 or 0 end end,
    Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
    DefineTrainer = function(name, class, members, text, ai, rate, double)
        assert(name and class and text and ai and rate and #members >= 2)
        assert(double == (name:find("&") and true or nil))
        definitions = definitions + 1
        return definitions
    end,
}
Mod = {Game=G, On=function() end}
local npc = {}
function npc:battle(row)
    assert(row <= definitions)
    intro, battleCount = line, battleCount + 1
    return outcome
end
local steps = {}
local map = {npc=function() return npc end, onStep=function(_, step) steps[#steps + 1] = step end}
local running
local Q = {
    data=state, map=function() return map end, active=function() return running end,
    run=function(id, callback) running = id callback() running = nil end,
    say=function(message) line = message end, ask=function() return yes end,
    player={receiveItem=function(_, id)
        if full then return false end
        bag[id] = (bag[id] or 0) + 1
        return true
    end},
    reward=function(id) assert(bag[id] == 1) end,
}
package.loaded["mods.scenario-kit.quest"] = Q
package.loaded["mods.actors.patrol"] = G
package.loaded.actors = {place=function(spec)
    assert(not specs[spec.id])
    specs[spec.id] = spec
end}
package.loaded.encounter_music = function() end
local fields = require("route_extras_fields")
package.loaded["mods.cutscene-kit.cutscene"]={wait=function() end}
require("route_extras")
local actor = {Inspect=function() return {object=7} end}
local function talk(id)
    assert(specs[id], id).talk(actor)
end
for _, data in ipairs({
    {"tunnel-aide", "gotEverstone", 20, 229},
    {"cycling-aide", "gotAmuletCoin", 40, 223},
}) do
    local id, flag, threshold, item = table.unpack(data)
    for _, n in ipairs({false, 0, threshold-1}) do
        count = n
        talk(id)
        assert(not state[flag] and not bag[item])
    end
    count, yes = threshold, 0
    talk(id)
    yes, full = 1, true
    talk(id)
    assert(not state[flag] and not bag[item])
    full = false
    talk(id)
    talk(id)
    assert(state[flag] and bag[item] == 1)
end
for _, id in ipairs({"forest-evolution", "moon-boxes", "tunnel-rumor", "gate-name", "gate-detour", "cape-stroller"}) do
    line = nil
    talk(id)
    assert(line)
end
local solos, pairsTested = 0, 0
party[1] = {hp=12, isEgg=0}
for id, kind in pairs(fields) do
    assert(kind == "boolean")
    if specs[id] then
        local partner = id .. "-partner"
        local before = battleCount
        if id:match("^pair") then
            pairsTested = pairsTested + 1
            assert(specs[partner].zone == specs[id].zone)
            party[2] = {hp=12, isEgg=1}
            talk(id)
            party[2] = {hp=0, isEgg=0}
            talk(partner)
            assert(battleCount == before and not state[id] and line:find("two Pokémon"))
            party[2].hp = 12
            outcome = 1
            talk(partner)
            assert(not state[id] and battleCount == before + 1)
            local otherIntro = intro
            outcome = 0
            talk(id)
            assert(state[id] and intro ~= otherIntro)
            talk(partner)
            assert(battleCount == before + 2)
        else
            solos = solos + 1
            talk(id)
            talk(id)
            assert(state[id] and battleCount == before + 1)
        end
    end
end
assert(solos == 5 and pairsTested == 8 and definitions == 13 and whiteouts == 8)
-- Either lane starts the same encounter. Once won, only a deliberate
-- conversation with a charged VS Seeker can start it again.
local pendingUse, idle
G.Zone=function() return 495 end
Q.player.position=function() return {x=209,z=183} end
Q.onReady=function() end
map.onIdle=function(_,f) idle=f end
map.onEnter=function() end
map.onStep=function() end
Mod.OnFieldItem=function(f) pendingUse=f end
G.PlaySound=function() end
require("rematches").register()
function actor:Inspect() return {object=7,x=209,z=182,dir=1} end
function actor:Alert() end
function actor:Face() end
math.random=function() return 100 end
G.GetNPC = function(id) if specs[id] then return actor end end
for _, id in ipairs({"pair8", "pair8-partner"}) do
    local other = id == "pair8" and "pair8-partner" or "pair8"
    local function stepInFront(target)
        local spec = specs[target]
        for _, step in ipairs(steps) do step({x=spec.x, z=spec.z+1}) end
    end
    local before = battleCount
    state.pair8, state.vsSeeker, state.seekerSteps = nil, true, 0
    stepInFront(id)
    stepInFront(other)
    assert(state.pair8 and battleCount == before + 1)
    talk(other)
    assert(battleCount == before + 1 and pendingUse({item=674}))
    idle()
    talk(other)
    talk(id)
    assert(state.seekerSteps == 100 and battleCount == before + 2)
end
assert(state.returnWins == 2)
print("Route encounters: 5 singles, 8 shared doubles, 2 aide rewards and 6 residents OK")
