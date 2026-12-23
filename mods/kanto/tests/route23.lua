-- lua mods/kanto/tests/route23.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, badges, barriers, actors = {}, {}, {}, {}
local pos, enter, tick, saved, hm, messages = {}, nil, nil, "", false, 0
local function yes() return true end
local function emit(kind, event)
    for _, fn in ipairs(hooks[kind] or {}) do fn(event) end
end
Mod = {
    Session = {}, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(kind, fn)
        hooks[kind] = hooks[kind] or {}
        table.insert(hooks[kind], fn)
    end,
    Game = {
        Zone = function() return 750 end, FieldReady = yes,
        ShowMessage = function() messages = messages + 1 return true end,
        GetPlayer = function() return {position = pos} end,
        GetInventory = function()
            return {Count = function(_, id) return hm and id == 422 and 1 or 0 end}
        end,
        HoldDirections = function(dir)
            if dir then assert(dir == 1) pos.z = pos.z + 1 end
        end,
        BadgeHas = function(i) return badges[i] and 1 or 0 end,
        SetTileBlocked = function(x, z, closed)
            assert(x == 16)
            barriers[z] = closed
            return true
        end,
        OnZoneEnter = function(zone, fn) assert(zone == 750) enter = fn end,
        GetNPC = function(id) return actors[id] end,
        SpawnNPC = function(spec)
            local actor = {object = 0x8000 + spec.z, Inspect = function(self) return self end}
            actors[spec.id] = actor
            return actor
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, _, update)
    tick = update
end, {playerIdle = yes})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = require("route23_fields")}
require("route23")
require("field_moves")
Q.register()
local function step(z)
    pos = {x = 16, z = z}
    emit("player.step", {zone = 750, x = 16, z = z})
    for _ = 1, 100 do
        tick()
        if not Q.active() then return end
    end
    error("Unfinished inspection")
end
local function arrive()
    actors, barriers = {}, {}
    emit("route.change", {zone = 750})
    assert(enter())
    step(122)
end
local function surf(known)
    local e = {move = 57, known = known}
    emit("move.known", e)
    return e.known
end
arrive()
hm = true
assert(surf(1) == 0)
for i, z in ipairs({117, 109, 101, 93, 76, 68, 60}) do
    local key = "route23Pass" .. i
    assert(actors["route23-" .. i].object == 0x8000 + z)
    assert(barriers[z - 1])
    step(z + 1)
    step(z)
    assert(pos.z == z + 1 and not Q.data[key] and barriers[z - 1])
    badges[i] = true
    step(z + 1)
    step(z)
    assert(Q.data[key] and not barriers[z - 1])
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    arrive()
    assert(Q.data[key] and not barriers[z - 1])
    local before = messages
    step(z - 1)
    step(z)
    assert(messages == before and pos.z == z)
end
assert(surf(1) == 1 and surf(0) == 0)
hm = false
assert(surf(1) == 1)
Q.data.route23Pass1 = nil
arrive()
local setGate = Mod.Game.SetTileBlocked
Mod.Game.SetTileBlocked = function() return false end
step(117)
assert(not Q.data.route23Pass1 and barriers[116])
local attempts = 0
Mod.Game.SetTileBlocked = function(...)
    attempts = attempts + 1
    if attempts == 1 then return false end
    return setGate(...)
end
step(118)
step(117)
assert(Q.data.route23Pass1 and not barriers[116])
print("Route 23 OK")
