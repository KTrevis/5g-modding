if not Mod.Game.PoseDecoration then return end

local Q = require("mods.scenario-kit.quest")
local Patrol = require("mods.actors.patrol")
local floor, sin, pi = math.floor, math.sin, math.pi
local third = Q.map(504)
local left, right, tick

local function cubone(id, x)
    return Patrol.SpawnNPC {
        zone=504, id="tower-cubone-"..id, sprite=4201,
        x=x, z=14, dir=0, decoration=true,
    }
end

local function bow(t)
    if t < 0 or t > 48 then return 0 end
    return -floor(36*sin(pi*t/48)^2)
end

third:onEnter(function()
    left, right, tick = nil, nil, nil
end)

third:onIdle(function()
    if not tick then
        left, right, tick = cubone(1, 13), cubone(2, 15), 0
    end
    -- The second Cubone comes closer. They glance at each other,
    -- then bow together in front of the central graves.
    if left then
        local glance = right and tick >= 80 and tick < 122
        left:Pose(glance and 3 or 0, 0, bow(tick)+bow(tick-148), 0, false)
    end
    if right then
        local dx, dir, walk = 0, 0, false
        if left and tick >= 40 and tick < 254 then
            dx = -256
            if tick < 80 then
                dx, dir, walk = -(tick-40)*256//40, 2, true
            elseif tick < 114 then
                dir = 2
            elseif tick >= 214 then
                dx, dir, walk = (tick-254)*256//40, 3, true
            end
        end
        right:Pose(dir, dx, bow(tick-141), 0, walk)
    end
    tick = (tick+1)%288
end)
