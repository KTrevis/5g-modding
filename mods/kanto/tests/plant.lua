-- Run with lua mods/kanto/tests/plant.lua from the repository root.
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, actors, state, bag = {}, {}, {}, {}, {}
local zone, saved, pos = 511, "", {x = 0, z = 0}
local tick, interact, battle, asking, result, answer = nil, nil, nil, nil, 0, 1
local starts = 0
local failure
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
    local other = 0
    for _, a in pairs(actors) do
        assert(a.x ~= spec.x or a.z ~= spec.z)
        other = other + 1
    end
    local actor = {object = 0x8000 + other, x = spec.x, z = spec.z}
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
        Zone = function() return zone end, FieldReady = yes, ShowMessage = yes, ShowReward = yes, HoldDirections = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {position = {x = pos.x, z = pos.z}} end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        Ask = function() asking = true return 33 end,
        OUTCOME_WIN = 0, OUTCOME_FLED = 2, OUTCOME_CAUGHT = 3,
        StartWildBattle = function(species, level)
            assert(({[100]=40, [101]=43, [145]=50})[species] == level)
            starts, battle = starts + 1, species
            return true
        end,
    },
}
Mod.Quest = assert(loadfile("eidos/sdk/lua/quest.lua"))(function(_, talk, update)
    interact, tick = talk, update
end, {
    playerIdle = yes, position = function() return nil end,
})
local Q = Mod.Quest()
Q.state {fields = require("plant_fields")}
require("plant")
Q.register()
local function finish()
    for _ = 1, 150 do
        tick()
        if battle then
            emit("battle.end", {wild = 1, outcome = result})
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

enter(511)
failure = true
talk("plantHeal")
assert(actors.plantHeal and not bag[23])
failure = false
for name, id in pairs({Heal=23, Stone=83, Candy=50, Elixir=40, Rope=78}) do
    talk("plant" .. name)
    assert(bag[id] == 1)
end
answer = 0
talk("plantZapdos")
assert(starts == 0)
answer = 1
for _, outcome in ipairs({1, 4}) do
    result = outcome
    talk("plantZapdos")
    talk("plantBall1")
    reload()
    assert(actors.plantZapdos and actors.plantBall1 and not actors.plantHeal)
end
result = 3
talk("plantZapdos")
reload()
assert(not actors.plantZapdos)
Mod.Quest().data.plantZapdos = nil
enter(511)
result = 2
talk("plantZapdos")
for i = 1, 8 do
    result = i % 2 == 0 and 0 or 3
    talk("plantBall" .. i)
end
reload()
assert(starts == 14 and not next(actors))
print("Centrale: bag, refusal, defeat, escape, draw, capture, KO and reload OK")
