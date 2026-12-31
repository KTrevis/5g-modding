-- From the repository root, run lua mods/kanto/tests/celadon.lua
package.path = "mods/kanto/?.lua;" .. package.path
local items = require("data.items")
local presented, party, object = {}, {}, 0
local function member(species, moves)
    local mon = {species=species, isEgg=0, Name=function() return "Partner" end, IsValid=function() return true end}
    for i = 1, 4 do
        mon["move"..i], mon["pp"..i] = moves[i] or 0, 0
    end
    party = {mon}
    return mon
end
local hooks, entries, actors, state, bag = {}, {}, {}, {}, {}
local zone, saved, tick, interact, asking, answer = 597, "", nil, nil, false, 1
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
local function spawn(spec)
    assert(zone == spec.zone and not actors[spec.id])
    object = object + 1
    local actor = {object = object}
    actors[spec.id] = actor
    function actor:Despawn() actors[spec.id] = nil return true end
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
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
                assert(id.species == 133 and state.gotEevee and caption == "Lv. 25" and jingle == 1304)
                table.insert(presented, title)
            end
            return true
        end,
        GetInventory = function() return bag end,
        GetParty = function() return party end,
        GetMove = function(move) assert(move == 135) return {pp=10} end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        Ask = function() asking = true return 33 end,
        Choose = function() return 1 end, TakeChoice = function() return answer end,
        Money = function() return money end, MoneySet = function(n) money = n return 0 end,
        GivePokemon = function(id, level)
            assert(id == 133 and level == 25)
            attempts = attempts + 1
            return destination
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {playerIdle = yes, position = function() return nil end})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = require("campaign.fields.celadon_fields")}
require("zones.celadon.celadon")
Q.register()
local function enter(id)
    zone, actors, object = id, {}, 0x7fff
    emit("route.change", {zone = id})
    if entries[id] then assert(entries[id]() ~= false) end
    tick()
end
local function talk(x)
    local e = {zone = zone}
    if type(x) == "string" then e.object_id = actors["celadon-" .. x].object
    elseif x then e.x, e.z = x, 5
    else e.object_id = zone == 597 and 0 or 0x8000 end
    assert(interact(e))
    for _ = 1, 60 do
        tick()
        if asking then emit("confirm.done", {ticket = 33, answer = answer}) asking = false end
        if not Q.active() then return end
    end
    error("Unfinished interaction")
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter(zone)
end
for _, gift in ipairs({{597,items.coinCase,"gotCoinCase"}, {580,items.tm18,"gotTM18"}}) do
    enter(gift[1])
    blocked = gift[2]
    talk()
    assert(not state[gift[3]])
    blocked = nil
    talk()
    reload()
    talk()
    assert(state[gift[3]] and bag[gift[2]] == 1)
end
enter(591)
answer = 2
talk()
assert(attempts == 0)
answer = 1
talk()
assert(not state.gotEevee and actors["celadon-eevee"])
destination = "box"
talk()
reload()
assert(state.gotEevee and not actors["celadon-eevee"] and actors["celadon-hiker"] and attempts == 2)
enter(577)
talk(9)
assert(not bag[30] and money == 0)
money, blocked = 1000, 30
talk(10)
assert(not bag[30] and money == 1000)
answer, blocked = 0, nil
talk(10)
assert(not bag[30] and money == 1000)
for x = 9, 14 do
    talk(x)
    assert(not bag[30] and not bag[31] and not bag[32] and money == 1000)
end
answer = 1
for i, tm in ipairs({items.tm13, items.tm48, items.tm49}) do
    talk(7 + 2*i)
    blocked = tm
    talk()
    assert(bag[29+i] == 1 and not bag[tm])
    blocked = nil
    talk()
    reload()
    assert(bag[29+i] == 0 and bag[tm] == 1)
end
bag:Add(30)
talk()
assert(bag[30] == 1 and bag[items.tm13] == 1 and money == 150)
assert(table.concat(presented, ",") == "Eevee")
for _, clerk in ipairs({
    {581, "supplies", 3, 600}, {581, "machines", items.tm32, 1000},
    {579, "gifts", items.pokeDoll, 1000}, {578, "battle", 60, 950}, {578, "vitamins", 45, 9800},
}) do
    local id, price = clerk[3], clerk[4]
    enter(clerk[1])
    money, blocked = price, id
    talk(clerk[2])
    assert(money == price and not bag[id])
    blocked = nil
    talk(clerk[2])
    assert(money == 0 and bag[id] == 1)
end

enter(575)
assert(actors["celadon-grunt-east"] and actors["celadon-grunt-south"] and actors["celadon-scientist"])
state.beatHideoutBoss = true
enter(575)
assert(not actors["celadon-grunt-east"] and not actors["celadon-grunt-south"] and not actors["celadon-scientist"])
assert(actors["celadon-tea"])
state.beatHideoutBoss = nil
talk("softboiled")
member(25, {84})
talk("softboiled")
member(113, {135})
talk("softboiled")
local old = member(113, {1, 45, 37, 20})
talk("softboiled")
assert(old.move1 == 1 and not state.taughtSoftboiled)
local mew = member(151, {15, 20, 33, 40})
mew.ppUp1 = 2
talk("softboiled")
assert(mew.ppUp1 == 2 and mew.move1 == 15 and not state.taughtSoftboiled)
mew.move1 = 1
talk("softboiled")
assert(mew.move1 == 135 and mew.ppUp1 == 0 and mew.pp1 == 10 and state.taughtSoftboiled)
reload()
local chansey = member(113, {1, 45})
talk("softboiled")
assert(chansey.move3 == 0 and state.taughtSoftboiled)
state.taughtSoftboiled = nil
talk("softboiled")
assert(chansey.move3 == 135 and chansey.pp3 == 10 and state.taughtSoftboiled)
print("Celadon gifts, PC, stores, refunds, trades, tutor and reload OK")
