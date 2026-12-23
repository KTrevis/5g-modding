-- From the repository root, run lua mods/kanto/tests/celadon.lua
package.path = "mods/kanto/?.lua;" .. package.path
local items = require("items")
local presented = {}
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
    assert(zone == spec.zone and not next(actors))
    local actor = {object = 0x8000}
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
Q.state {fields = require("celadon_fields")}
require("celadon")
Q.register()
local function enter(id)
    zone, actors = id, {}
    emit("route.change", {zone = id})
    if entries[id] then assert(entries[id]() ~= false) end
    tick()
end
local function talk(x)
    local e = {zone = zone}
    if x then e.x, e.z = x, 5 else e.object_id = zone == 597 and 0 or 0x8000 end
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
assert(state.gotEevee and not next(actors) and attempts == 2)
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
print("Celadon gifts, PC, vending machines, refunds, trades and reload OK")
