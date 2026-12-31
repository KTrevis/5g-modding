-- Walk to the end of a harbor pier and step aboard. The sailor stands on the
-- quay, one or two lanes away from the gangway. A player on the far side
-- steps around on the row to the north.
local Q, World = require("mods.scenario-kit.quest"), require("mods.world-kit.world")
local piers = require("systems.travel.piers")
local retry = require("systems.field.scene_retry")(16)

-- `stop` is the ferry stop and `side` the sailor's offset from the gangway.
return function(stop, side)
    local pier = piers[stop]
    local sailor = {x=pier.x+side, z=math.min(pier.quay+2, pier.gangway-1)}
    local fallback = World.warp {zone=828, x=1+2*stop, z=4, dir=1, retry=retry}
    local function board()
        local p = Q.player:position()
        if p and p.x ~= pier.x then
            local far = p.z == sailor.z and (p.x-sailor.x)*side > 0
            local z = far and p.z-1 or p.z
            if far then Q.player:walkTo(p.x, z) end
            Q.player:walkTo(pier.x, z)
        end
        -- The native gangway takes over on arrival and ends this scene.
        Q.player:walkTo(pier.x, pier.gangway)
        return fallback()
    end
    return board, pier.zone, sailor.x, sailor.z
end
