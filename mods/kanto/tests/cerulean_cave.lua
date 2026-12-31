-- Run with lua mods/kanto/tests/cerulean_cave.lua from the repository root.
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, actors, state, bag = {}, {}, {}, {}, {}
local zone, saved, pos = 458, "", {x = 0, z = 0}
local tick, interact
local badge, faces = 0, {}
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
    local actor = {dir = spec.dir, object = 0x8000 + other, x = spec.x, z = spec.z}
    actors[spec.id] = actor
    function actor:Despawn() actors[spec.id] = nil return true end
    function actor:Face(d) self.dir = d table.insert(faces, d) return true end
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
        GetParty = function() return {} end,
        BadgeHas = function(i) assert(i == 4) return badge end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {
    playerIdle = yes, position = function() return nil end,
})
local Q = require("mods.scenario-kit.quest")
local fields = require("campaign.fields.cerulean_cave_fields")
fields.leagueChampion, fields.seviiNetwork = "boolean", "number"
Q.state {fields = fields}
require("zones.cerulean.cerulean_cave")
require("systems.field.field_moves")
Q.register()
local function finish()
    for _ = 1, 150 do
        tick()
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

local function tile(x, z)
    assert(interact {zone = zone, x = x, z = z})
    finish()
end
enter(458)
assert(actors.caveGuard.x == 145 and actors.caveGuard.z == 76)
step(146, 76)
talk("caveGuard")
assert(faces[1] == 3 and faces[2] == 1)
reload()
assert(actors.caveGuard)
Q.data.leagueChampion = true
reload()
assert(actors.caveGuard)
Q.data.seviiNetwork = 7
reload()
assert(not actors.caveGuard)

local function surf(known)
    local e = {slot = 0, site = 0, move = 57, known = known}
    emit("move.known", e)
    return e.known
end
for _, id in ipairs({468, 458, 763, 765}) do
    enter(id)
    local hm = require("data.items").hm03
    badge, bag[hm] = 0, 1
    assert(surf(1) == 0)
    badge, bag[hm] = 1, 0
    assert(surf(1) == 1)
    bag[hm] = 1
    assert(surf(0) == 0 and surf(1) == 1)
end

for i, item in ipairs({23, 41, 92, 51, 2, 23, 2, 29, 50, 2}) do
    local id = "caveItem"..i
    local before = bag:Count(item)
    enter(({763,763,763,764,764,764,765,765,763,765})[i])
    local function take()
        if i == 9 then tile(32, 17)
        elseif i == 10 then tile(48, 9)
        else talk(id) end
    end
    failure = true
    take()
    assert(not Q.data[id] and bag:Count(item) == before)
    failure = false
    take()
    assert(Q.data[id] and not actors[id] and bag:Count(item) == before + 1)
    reload()
    assert(Q.data[id] and not actors[id])
    if i >= 9 then assert(not interact {zone = zone, x = i == 9 and 32 or 48, z = i == 9 and 17 or 9}) end
end
enter(458)
assert(not actors.caveGuard)
print("Cerulean Cave OK")
