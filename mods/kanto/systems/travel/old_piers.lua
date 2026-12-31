-- The piers used to be separate maps. Nothing leads there any more, but an
-- older save may start on one. Take the player to the same pier in town. The
-- saved leg of Bill's voyage goes on from there.
local Q, World = require("mods.scenario-kit.quest"), require("mods.world-kit.world")
local piers = require("systems.travel.piers")

for i,zone in ipairs({804,819,820,821,822,823,824,825,826,827}) do
    local pier, done = piers[i], false
    local ashore = World.warp {zone=pier.zone, x=pier.x, z=pier.gangway-1, dir=0,
        retry=require("systems.field.scene_retry")(16)}
    local map = Q.map(zone)
    map:onEnter(function() done=false end)
    map:onIdle(function()
        if not done then Q.run("old-pier", function() done=ashore() end) end
    end)
end
