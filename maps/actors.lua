-- Build-time only, for the trusted repository checkout. Kenon reads data only.
-- Run through maps/actors.py at repository root.
package.path = "mods/kanto/?.lua;" .. package.path
local function noop() end
local function stub(t)
    return setmetatable(t or {}, {__index = function() return noop end})
end
local Q = stub{
    data = {}, player = stub(),
    completed = function() return noop end,
    map = function(zone) return stub{zone = zone, npc = function() return stub() end} end,
}
Mod = stub{GetString = require("mods.kanto.tests.support.strings"), Game = stub{Move = stub(), DisableSeasons = function() return true end}}
dofile("mods/kanto/tests/support/tables.lua")
package.loaded["mods.scenario-kit.quest"] = Q
package.loaded["mods.scenario-kit.scene"] = stub()
package.loaded["mods.actors.patrol"] = Mod.Game
local function collect(s)
    if s.id == "verm-marshal" then return noop end -- assigned on entry
    assert(s.zone and s.x and s.z, "Missing scripted position for " .. s.id)
    print("position", s.zone, s.x, s.z, s.id, s.talk and 1 or 0, s.sprite, s.dir or 1)
    return noop
end
package.loaded["campaign.save"], package.loaded["systems.field.field_services"] = {}, {}
package.loaded["characters.actors"] = stub{place = collect}
require("systems.trainers.trainer").watch = function(map, id, x, z, dir, range)
    if range > 0 then print("sight", map.zone, x, z, id, dir, range) end
end
require("main")
for _, town in ipairs(require("geography").towns) do
    print("fly", town.zone, town.x, town.z, "Fly " .. town.name)
end
