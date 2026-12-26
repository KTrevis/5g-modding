-- Walk to the end of a harbor pier and step aboard. All the harbors share
-- the same pier, with the gangway at (16,14). The sailors stand at z=10,
-- so step around them on the open planks to the north.
local Q, World = require("mods.scenario-kit.quest"), require("mods.world-kit.world")
local retry = require("scene_retry")(16)

return function(cabinX)
    local fallback = World.warp {zone=828, x=cabinX, z=4, dir=1, retry=retry}
    return function()
        local p = Q.player:position()
        if p and p.x ~= 16 and p.z >= 9 and p.z <= 11 then Q.player:walkTo(p.x, 9) end
        if p then Q.player:walkTo(16, p.x == 16 and p.z or 9) end
        -- The native gangway takes over on arrival and ends this scene.
        Q.player:walkTo(16, 14)
        return fallback()
    end
end
