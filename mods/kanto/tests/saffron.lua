-- From the repository root, run lua mods/kanto/tests/saffron.lua
package.path = "mods/kanto/?.lua;" .. package.path
local items = require("data.items")
local presented = {}
local hooks, entries, actors, state, bag = {}, {}, {}, {}, {}
local zone, saved, tick, interact, asking, answer = 473, "", nil, nil, false, 1
local money, blocked, destination, attempts = 0, nil, nil, 0
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    if id == blocked then return false end
    self[id] = self:Count(id) + 1
    return true
end
function bag:Remove(id)
    if self:Count(id) == 0 then return false end
    self[id] = self[id] - 1
    return true
end
local tiles, pos, battle, result, whiteouts, count = {}, {}, nil, 0, 0, 0
local expected = {
    Aaron = {36,57}, Mike = {31,56,56,57}, Hideki = {32,66,67},
    Hitoshi = {31,66,56,57}, Koichi = {37,106,107},
}
local function spawn(spec)
    assert(spec.zone == zone and not actors[spec.id])
    local slot = 0x8000
    for _, v in pairs(actors) do
        assert(v.x ~= spec.x or v.z ~= spec.z)
        slot = slot + 1
    end
    local actor = {object = slot, x = spec.x, z = spec.z, dir = spec.dir, sprite = spec.sprite}
    actors[spec.id] = actor
    function actor:Despawn() actors[spec.id] = nil return true end
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Face(d) self.dir = d return true end
    return actor
end
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        Zone = function() return zone end, FieldReady = yes, ShowMessage = yes, HoldDirections = yes,
        ShowReward = function(id, title, caption, jingle)
            if type(id) == "table" then
                assert(id.species == state.dojoGift and caption == "Lv. 25" and jingle == 1304)
                table.insert(presented, title)
            end
            return true
        end,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash", position = pos} end,
        SetTileBlocked = function(x, z, closed) tiles[x .. "," .. z] = closed return true end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        Ask = function() asking = true return 33 end,
        Choose = function() return 1 end, TakeChoice = function() return answer end,
        Money = function() return money end, MoneySet = function(n) money = n return 0 end,
        PartyCount = function() return 1 end,
        GivePokemon = function(id, level)
            assert((id == 106 or id == 107) and level == 25)
            attempts = attempts + 1
            return destination
        end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        StartTrainerDuel = function(row, name, class)
            local party = expected[name]
            assert(class == 51 and party and row == ({26,33,34})[#party-1])
            for i = 2, #party do
                local e = {trainer_id = row, index = i-2}
                emit("battle.trainer_mon", e)
                assert(e.species == party[i] and e.level == party[1] and e.move1 and e.ability)
            end
            battle, count = row, count + 1
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {playerIdle = yes, position = function() return nil end})
local Q = require("mods.scenario-kit.quest")
local fields = require("campaign.fields.saffron_fields")
fields.beatSilphBoss, fields.leagueChampion = "boolean", "boolean"
for k,v in pairs(require("campaign.fields.exploration_fields")) do fields[k] = v end
Q.state {fields = fields}
require("zones.saffron.saffron")
require = nil -- The engine only allows it at load time.
Q.register()
local function finish()
    for _ = 1, 120 do
        tick()
        if battle then emit("battle.end", {trainer_id = {battle}, outcome = result}) battle = nil end
        if asking then emit("confirm.done", {ticket = 33, answer = answer}) asking = false end
        if not Q.active() then return end
    end
    error("Unfinished interaction")
end
local function step(x, z)
    pos = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end
local function enter(id)
    zone, actors, tiles = id, {}, {}
    emit("route.change", {zone = id})
    if entries[id] then assert(entries[id]() ~= false) end
    step(0, 0)
end
local function talk(id)
    local object = type(id) == "number" and id or actors[id].object
    assert(interact {zone = zone, object_id = object})
    finish()
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter(zone)
end
enter(473)
assert(tiles["48,12"] and tiles["17,26"] and tiles["38,26"])
assert(actors["saffron-gym"].sprite == 12550 and not actors["saffron-fan"])
state.beatSilphBoss = true
reload()
assert(not tiles["48,12"] and not tiles["17,26"] and not tiles["38,26"])
assert(not actors["saffron-gym"] and actors["saffron-fan"])
enter(476)
talk("dojo-Hitmonlee")
assert(attempts == 0)
result = 1
step(6,12)
assert(not state.beatDojo4 and whiteouts == 1)
result = 0
reload()
for i, z in ipairs({12,11,9,8}) do
    step(6,z)
    assert(state["beatDojo" .. ({4,2,3,1})[i]])
    reload()
end
assert(count == 5)
result = 1
step(5,5)
assert(not state.beatKarateMaster and whiteouts == 2)
result = 0
step(6,6)
assert(state.beatKarateMaster and count == 7)
reload()
answer = 2
talk("dojo-Hitmonlee")
assert(attempts == 0)
answer = 1
talk("dojo-Hitmonchan")
assert(attempts == 1 and not state.dojoGift)
destination = "box"
talk("dojo-Hitmonchan")
assert(state.dojoGift == 107 and not actors["dojo-Hitmonchan"])
reload()
talk("dojo-Hitmonlee")
assert(attempts == 2 and state.dojoGift == 107 and not actors["dojo-Hitmonchan"])
state.dojoGift, destination = nil, "party"
enter(476)
talk("dojo-Hitmonlee")
assert(attempts == 3 and state.dojoGift == 106 and not actors["dojo-Hitmonlee"])
enter(493)
blocked = items.tm29
talk(0)
assert(not state.gotTM29)
blocked = nil
talk(0)
reload()
talk(0)
assert(bag[items.tm29] == 1 and state.gotTM29)
enter(475)
talk(0)
assert(not state.gotTM31)
enter(492)
money = 999
talk("saffron-toys")
assert(not bag[items.pokeDoll] and money == 999)
money, blocked = 1000, items.pokeDoll
talk("saffron-toys")
assert(not bag[items.pokeDoll] and money == 1000)
blocked = nil
talk("saffron-toys")
assert(bag[items.pokeDoll] == 1 and money == 0)
enter(475)
answer = 2
talk(0)
assert(bag[items.pokeDoll] == 1 and not state.gotTM31)
answer, blocked = 1, items.tm31
talk(0)
assert(bag[items.pokeDoll] == 1 and not state.gotTM31)
blocked = nil
talk(0)
reload()
talk(0)
assert(bag[items.pokeDoll] == 0 and state.gotTM31 and bag[items.tm31] == 1)
assert(table.concat(presented, ",") == "Hitmonchan,Hitmonlee")
enter(981)
talk("station-attendant")
talk("station-worker")
talk("station-passenger")
enter(982)
talk("platform-worker")
reload()
talk("platform-worker")
enter(478)
talk(0)
assert(not state.clubMeet)
state.leagueChampion = true
talk(0)
talk(1)
assert(state.clubMeet and state.clubSupport == 1)
state.returnWins = 7
for _, id in ipairs({1,"club-sabrina","club-brock","club-gentleman","club-rocker","club-beauty","club-dojo"}) do talk(id) end
reload()
talk(0)
assert(state.clubSupport == 255 and state.returnWins == 7)
print("Saffron occupation, Dojo battles, unique gift, PC, doll exchange, TM29 and reloads OK")
