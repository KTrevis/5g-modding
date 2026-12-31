-- From the repository root, run lua mods/kanto/tests/cycling.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, actors, state, bag = {}, {}, {}, {}, {}
local zone, saved, pos = 536, "", {x = 0, z = 0}
local tick, interact, battle, asking, result, answer = nil, nil, nil, nil, 0, 1
local starts, whiteouts, badge = 0, 0, 0
local party, failure = {}, nil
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
local turns = {}
local function spawn(spec)
    assert(zone == spec.zone and not actors[spec.id])
    if spec.id:match("^cutRoute16") then assert(spec.sprite == 108) end
    local other = 0
    for _, a in pairs(actors) do
        assert(a.x ~= spec.x or a.z ~= spec.z)
        other = other + 1
    end
    local actor = {object = 0x8000 + other, x = spec.x, z = spec.z, dir = spec.dir}
    function actor:Face(d) self.dir = d table.insert(turns, d) return true end
    actors[spec.id] = actor
    function actor:Despawn() actors[spec.id] = nil return true end
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    return actor
end
local teams = {
    Kip = {29,88,109}, Finn = {28,66,56,66}, Dale = {29,56,66}, Rudy = {33,110},
    Gene = {29,56,66}, Walt = {28,110,109,110}, Leon = {29,56,57}, Glen = {29,66,68},
    Clay = {28,110,109,110}, Lyle = {33,89}, Oren = {29,100,100}, Hank = {33,67},
    Bert = {26,56,56,68,66}, Cody = {29,57,67}, Joel = {29,110,89}, Rex = {25,109,110,109,109,110},
    Noel = {29,21,22}, Evan = {34,85}, Ivo = {26,21,21,22,21},
}
local tiles, choice = {}, 1
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        Zone = function() return zone end, FieldReady = yes, ShowMessage = yes, ShowReward = yes, HoldDirections = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {position = {x = pos.x, z = pos.z}} end,
        BadgeHas = function(i) assert(i == 1 or i == 2) return badge end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        SetTileBlocked = function(x, z, value) assert(x == 5) tiles[z] = value return true end,
        Choose = function() return 7 end,
        TakeChoice = function(ticket) assert(ticket == 7) return choice end,
        Ask = function() asking = true return 33 end,
        PartyCount = function() return #party end,
        StartFieldMoveCutIn = function(slot) assert(slot == 1) return true end,
        GetParty = function() return party end, GetPartyMember = function(i) return party[i] end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name)
            local team = teams[name]
            assert(row == ({26,33,34,42,575})[#team - 1])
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
Q.state {fields = require("campaign.fields.cycling_fields")}
require("zones.routes.cycling")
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
local function enter(id, x)
    pos.x, tiles = x or 12, {}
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

local items = require("data.items")
enter(536)
local function blocked()
    talk("cutRoute16")
    assert(actors.cutRoute16 and not state.cutRoute16)
end
blocked()
bag[items.hm01] = 1
blocked()
badge = 1
blocked()
party[1] = {isEgg = 1, move4 = 15, Name = function() return "Bud" end}
blocked()
party[1].isEgg, answer = 0, 0
blocked()
answer = 1
talk("cutRoute16")
reload()
assert(state.cutRoute16 and not actors.cutRoute16)

enter(537)
step(4,5)
failure = "full"
talk("fly-pilot")
assert(not state.gotHM02 and not bag[items.hm02])
assert(turns[1] == 2 and turns[2] == 3)
failure, badge = nil, 0
talk("fly-pilot")
reload()
badge = 1
talk("fly-pilot")
assert(state.gotHM02 and bag[items.hm02] == 1 and not bag[items.bicycle])
for _, gate in ipairs({{538,9,13}, {543,4,11}}) do
    local id, start, last = table.unpack(gate)
    enter(id)
    assert(not tiles[start-1] and not tiles[last+1])
    for z = start,last do
        assert(tiles[z])
        step(6,z)
        assert(interact {zone = id, x = 5, z = z})
        finish()
    end
    enter(id, 3)
    assert(tiles[start] == false)
    step(6,start)
    assert(tiles[start])
    bag[items.bicycle] = 1
    enter(id)
    for z = start,last do
        assert(tiles[z] == false and not interact {zone = id, x = 5, z = z})
    end
    bag[items.bicycle] = nil
end
-- Only the stand is interactive, even under a three-tile window.
for id, stands in pairs({[718] = {4, 8}, [720] = {6, 11}}) do
    enter(id)
    for _, x in ipairs(stands) do
        assert(not interact {zone = id, x = x - 1, z = 3})
        assert(not interact {zone = id, x = x + 1, z = 3})
        assert(interact {zone = id, x = x, z = 3})
        finish()
    end
end
enter(720)
party[1].IsValid, party[1].level = yes, 35
party[1].Trade = function(mon, trade)
    assert((mon.species == 80 or mon.species == 55) and trade.wanted == mon.species and trade.species == 108)
    if failure then return false end
    mon.species = trade.species
    return true
end
choice = 0
talk("cycling-trader")
choice = 1
talk("cycling-trader")
assert(not state.tradedMarc)
party[1].species, failure = 80, "held"
talk("cycling-trader")
assert(not state.tradedMarc)
failure = nil
talk("cycling-trader")
reload()
talk("cycling-trader")
assert(state.tradedMarc and party[1].species == 108)
state.tradedMarc, party[1].species = nil, 55
talk("cycling-trader")
assert(state.tradedMarc and party[1].species == 108)
for _, target in ipairs({{37,14,50},{27,45,23},{42,72,51},{25,91,29},{30,121,41}}) do
    local x,z,item = table.unpack(target)
    enter(539)
    local tile = {zone = zone, x = x, z = z + 224}
    failure = "full"
    assert(interact(tile))
    finish()
    assert(not bag[item])
    failure = nil
    assert(interact(tile))
    finish()
    reload()
    assert(bag[item] == 1 and not interact(tile))
end
enter(536)
step(35,202)
step(38,203)
assert(starts == 0)
for _, outcome in ipairs({1,4}) do
    result = outcome
    step(38,202)
    step(38,203)
    assert(not state.beatCyclist1)
end
assert(whiteouts == 2)
result = 0
local targets = {{38,202},{37,204},{33,202},{30,202},{29,201},{26,203},
    {32,243},{33,240},{30,241},{26,256},{40,258},{40,282},{25,292},{40,322},{26,322},{32,344},
    {43,375},{45,378},{47,376}}
for i, target in ipairs(targets) do
    enter(i <= 6 and 536 or i <= 16 and 539 or 542)
    local flag, before = "beatCyclist" .. i, starts
    step(table.unpack(target))
    assert(state[flag] and starts == before + 1, flag)
    reload()
    step(table.unpack(target))
    talk(flag)
    assert(starts == before + 1)
end
assert(starts == 21)
local heard
Mod.Game.PlayCry = function(species) heard = species end
enter(537)
step(10,4)
talk("fly-fearow")
assert(heard == 22)
print("Cycling Road: Cut, Fly, both gates, trade, five hidden items and 19 trainers OK")
