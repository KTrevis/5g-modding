local Q = require("mods.scenario-kit.quest")
local World = require("mods.world-kit.world")
local actors = require("characters.actors")

-- The mat spans (6..8,12). Close both ends while a scene is pending
-- so the player must approach through the row above the mat.
local function closed()
    return not Q.data.blueBattleCompleted or Q.data.navdexPending == true
end
local sides = World.barrier({{5,12}, {9,12}}, closed)
local applied
local function refresh()
    applied = nil
    if not sides() then return false end
    applied = closed()
    return true
end
actors.onEnter(433, refresh)
Q.map(433):onIdle(function()
    if applied ~= closed() then refresh() end
end)

-- Ignore arrivals from outside. Both lateral approaches count.
return function(e)
    return e.z == 11 and e.x >= 6 and e.x <= 8 and e.dir ~= 0
end
