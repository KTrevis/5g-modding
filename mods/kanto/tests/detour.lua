-- From the repository root, run lua mods/kanto/tests/detour.lua
package.path = "mods/kanto/?.lua;" .. package.path
package.loaded["data.trainer_looks"] = {} -- Fixed poses. Turning has its own test in trainer-kit.
local hooks, entries, actors, state, bag = {}, {}, {}, {}, {}
local zone, saved, pos = 521, "", {x = 0, z = 0}
local tick, interact, battle, asking, result, choice, answer = nil, nil, nil, nil, 0, 1, 1
local starts, whiteouts, trades = 0, 0, 0
local party, failure, count, badge = {}, nil, 0, 0
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    if failure then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function spawn(spec)
    assert(zone == spec.zone and not actors[spec.id])
    if spec.id == "route2-tree" then assert(spec.sprite == 108) end
    local other = 0
    for _, a in pairs(actors) do
        assert(a.x ~= spec.x or a.z ~= spec.z)
        other = other + 1
    end
    local actor = {object = 0x8000 + other, x = spec.x, z = spec.z}
    actors[spec.id] = actor
    function actor:Despawn() actors[spec.id] = nil return true end
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    return actor
end
local function member(species)
    local mon = {species = species, level = 14, personality = species + 100, IsValid = yes}
    function mon:Name() return "Test" end
    function mon:Trade(offer)
        assert(self.species == offer.wanted)
        if self.species == 63 then
            assert(offer.species == 122 and offer.nickname == "MARCEL")
        else
            assert(offer.species == 30 and offer.nickname == "TERRY" and offer.female)
        end
        if failure then return false end
        trades = trades + 1
        self.species = offer.species
        return true
    end
    return mon
end
local teams = {
    Hal = {18,60,116}, Len = {18,69,43}, Bo = {21,23}, Gus = {21,81}, Tim = {19,27,41},
    Oli = {18,100,81}, Vic = {18,58,37}, Kit = {17,19,19,20}, Dex = {18,81,81,82}, Jay = {18,32,33},
}
local text
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        Zone = function() return zone end, FieldReady = yes, HoldDirections = yes, ShowMessage = function(msg) text = msg return true end, ShowReward = yes,
        BadgeHas = function(id) assert(id == 1) return badge end,
        DexCaught = function(id)
            assert(id >= 1 and id <= 151)
            if count == -1 then return -1 end
            return id > 151 - count and 1 or 0
        end,
        GetInventory = function() return bag end,
        GetPlayer = function() return {position = {x = pos.x, z = pos.z}} end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        Ask = function() asking = true return 33 end,
        Choose = function() return 7 end,
        TakeChoice = function(ticket) assert(ticket == 7) return choice end,
        PartyCount = function() return #party end,
        StartFieldMoveCutIn = function(slot) assert(slot == 1) return true end,
        GetParty = function() return party end, GetPartyMember = function(i) return party[i] end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name)
            local team = teams[name]
            assert(row == ({26,33,34})[#team - 1])
            for i = 2, #team do
                local e = {trainer_id = row, index = i - 2}
                emit("battle.trainer_mon", e)
                assert(e.species == team[i] and e.level == team[1] and e.move1 and e.ability)
            end
            starts, battle = starts + 1, row
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {
    playerIdle = yes, position = function() return nil end,
})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = require("campaign.fields.detour_fields")}
require("zones.routes.detour")
Q.register()
local function finish()
    for _ = 1, 150 do
        tick()
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = result})
            battle = nil
        end
        if asking then emit("confirm.done", {ticket = 33, answer = answer}) asking = nil end
        if not Q.active() then return end
    end
    error("Unfinished scene " .. Q.active())
end
local function step(x, z)
    pos = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end
local function enter(id)
    zone, actors = id, {}
    emit("route.change", {zone = id})
    if entries[id] then assert(entries[id]() ~= false) end
    step(0, 0)
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter(zone)
end
local function talk(id)
    assert(interact({zone = zone, object_id = actors[id].object}))
    finish()
end

enter(440)
local tree = "route2-tree"
assert(actors[tree].x == 53 and actors[tree].z == 106)
party = {member(1)}
party[1].move1, party[1].isEgg = 15, 0
talk(tree)
assert(not state.clearedRoute2Door)
bag[420] = 1
talk(tree)
assert(not state.clearedRoute2Door)
badge, party[1].isEgg = 1, 1
talk(tree)
assert(not state.clearedRoute2Door)
party[1].isEgg, answer = 0, 2
talk(tree)
assert(not state.clearedRoute2Door)
answer = 1
talk(tree)
reload()
assert(state.clearedRoute2Door and not actors[tree])

for _, routeTree in ipairs({
    {"route2-south", 48, 149}, {"route2-grass", 48, 141}, {"route2-north", 46, 94},
}) do
    local id, x, z = table.unpack(routeTree)
    assert(actors[id].x == x and actors[id].z == z)
    badge = 0
    talk(id)
    assert(actors[id])
    badge = 1
    talk(id)
    reload()
    assert(not actors[id] and not actors[tree])
end

for id, item in pairs({route2HpUp = 45, route2MoonStone = 81}) do
    failure = true
    talk(id)
    assert(not state[id] and actors[id])
    failure = false
    talk(id)
    reload()
    assert(state[id] and not actors[id] and bag[item] == 1)
end

local function check(zoneID, flag, threshold, item, tradeFlag, offer, received)
    enter(zoneID)
    count = -1
    talk(flag)
    assert(not state[flag])
    count = threshold - 1
    talk(flag)
    assert(not state[flag] and not bag[item])
    count, answer = threshold, 2
    talk(flag)
    assert(not state[flag] and not bag[item])
    answer, failure = 1, true
    talk(flag)
    assert(not state[flag] and not bag[item])
    failure = false
    talk(flag)
    assert(state[flag] and bag[item] == 1)
    reload()
    talk(flag)
    assert(state[flag] and bag[item] == 1)
    talk(tradeFlag)
    assert(not state[tradeFlag])
    party, failure = {member(offer)}, true
    talk(tradeFlag)
    assert(not state[tradeFlag] and party[1].species == offer)
    failure = false
    talk(tradeFlag)
    reload()
    talk(tradeFlag)
    assert(state[tradeFlag] and party[1].species == received)
end
check(441, "gotFlash", 10, 397, "tradedMarcel", 63, 122)
assert(not state.gotItemfinder)
check(523, "gotItemfinder", 30, 471, "tradedTerry", 33, 30)
assert(state.gotFlash and trades == 2)
local binoculars = {zone = 523, x = 4, z = 2}
assert(interact(binoculars))
finish()
assert(text:find("Snorlax"))
state.clearedRoute12Snorlax = true
assert(interact(binoculars))
finish()
assert(text:find("anglers"))

enter(521)
local tile = {zone = 521, x = 226, z = 271}
failure = true
assert(interact(tile))
finish()
assert(not state.route11Rope)
failure = false
assert(interact(tile))
finish()
reload()
assert(state.route11Rope and bag[78] == 1 and not interact(tile))
result = 1
step(190, 267)
assert(starts == 0)
step(189, 267)
assert(whiteouts == 1 and not state.beatRoute11Trainer1)
result = 0
for i = 1, 10 do
    local flag = "beatRoute11Trainer" .. i
    talk(flag)
    assert(state[flag])
    reload()
    talk(flag)
end
step(189, 267)
assert(starts == 11)
print("OK - Detour, Cut, both aides, both trades, binoculars, hidden item, ten trainers and reload")
