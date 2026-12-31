-- Run with lua mods/kanto/tests/plant.lua from the repository root.
package.path = "mods/kanto/?.lua;" .. package.path
local caught = 0
local hooks, entries, actors, state, bag = {}, {}, {}, {}, {}
local zone, saved, pos = 511, "", {x = 0, z = 0}
local tick, interact, battle, asking, result, answer = nil, nil, nil, nil, 0, 1
local starts, serial, reveals = 0, 0, 0
local cries, shocks, focused, ramp = 0, 0, false, ""
local failure
local facing = {[0]={0,-1}, {0,1}, {-1,0}, {1,0}}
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
    for _, a in pairs(actors) do
        assert(a.x ~= spec.x or a.z ~= spec.z)
    end
    serial = serial + 1
    local actor = {object = 0x8000 + serial, x = spec.x, z = spec.z, sprite = spec.sprite, dir = spec.dir}
    actors[spec.id] = actor
    function actor:Despawn() actors[spec.id] = nil return true end
    function actor:Inspect() return self end
    function actor:Face(dir) self.dir = dir return true end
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
        DexCaught = function(id) assert(id == 145) return caught end,
        OUTCOME_WIN = 0, OUTCOME_FLED = 2, OUTCOME_CAUGHT = 3,
        FocusCamera = function(x, z)
            assert(math.abs(x-pos.x) + math.abs(z-pos.z) <= 1)
            focused = true
            return true
        end,
        FollowPlayer = function() focused = false end,
        PlaySound = function(id) if id == 1710 then shocks = shocks + 1 end end,
        PlayCry = function(id)
            if id == 145 then
                assert(focused and #ramp > 0)
                cries = cries + 1
            else
                local wild = assert(actors.plantReveal)
                assert(focused and #ramp > 0 and wild.sprite == 4097+id)
                local offset = facing[wild.dir]
                assert(wild.x+offset[1] == pos.x and wild.z+offset[2] == pos.z)
                reveals = reveals + 1
            end
        end,
        SetRadialLight = function(inner, outer, tint, data)
            assert((outer == 0 and data == "") or (inner < outer and #data == 257))
            ramp = data
        end,
        StartWildBattle = function(species, level, music)
            assert(not focused and ramp == "")
            if species == 145 then assert(music == 1143)
            else assert(actors.plantReveal.sprite == 4097+species and music == nil) end
            assert(({[100]=40, [101]=34, [145]=50})[species] == level)
            if result == nil then return false end
            starts, battle = starts + 1, species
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
Q.state {fields = require("campaign.fields.plant_fields")}
require("zones.plant.plant")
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
local function talk(id, dir)
    local offset = facing[dir or 2]
    pos = {x = actors[id].x+offset[1], z = actors[id].z+offset[2]}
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
assert(starts == 0 and cries == 0 and shocks == 0)
answer = 1
for _, outcome in ipairs({1, 4}) do
    result = outcome
    talk("plantZapdos")
    talk("plantBall1")
    assert(actors.plantBall1.sprite == 110 and not actors.plantReveal)
    reload()
    assert(actors.plantZapdos and actors.plantBall1 and not actors.plantHeal)
end
Q.data.plantZapdos = true
reload()
assert(actors.plantZapdos and not Q.data.plantZapdos)
for _, outcome in ipairs({2,0}) do
    result = outcome
    talk("plantZapdos")
    assert(actors.plantZapdos)
end
result, caught = 3, 1
talk("plantZapdos")
reload()
assert(not actors.plantZapdos)
assert(cries == 5 and shocks == 17)
result = nil
talk("plantBall1")
assert(actors.plantBall1.sprite == 110 and not actors.plantReveal)

for i = 1, 8 do
    result = i == 1 and 2 or i % 2 == 0 and 0 or 3
    talk("plantBall" .. i, i%4)
end
reload()
assert(starts == 15 and reveals == 11 and not next(actors))
print("Power Plant: bag, refusal, defeat, escape, draw, capture, KO and reload OK")
