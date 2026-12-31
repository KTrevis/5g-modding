if not Mod.Game.PoseDecoration then return end

local Q = require("mods.scenario-kit.quest")
local Patrol = require("mods.actors.patrol")
local plant = Q.map(511)
local pair, tick
local spin = {1, 3, 0, 2}

-- The straight aisle south of the central partition is clear at x=20..28.
-- Send two Voltorb towards each other, then let them ricochet apart.
plant:onEnter(function()
    pair, tick = nil, 0
end)

plant:onIdle(function()
    if not pair then
        pair = {}
        for i = 1, 2 do
            pair[i] = Patrol.SpawnNPC {
                zone=511, id="plant-voltorb-"..i, sprite=4197, decoration=true,
                x=i == 1 and 20 or 28, z=41, dir=i == 1 and 3 or 2,
            }
            if not pair[i] then
                if pair[1] then pair[1]:Despawn() end
                pair = {}
                return
            end
        end
    end
    if not pair[1] then return end

    local t = tick-74
    local u = math.max(0, 1-math.max(0, t, -t-4)/56)
    local travel = math.floor(924*u*u)
    local lift = 0
    if t >= 0 and t < 36 then
        local bounce = t < 24 and t or (t-24)*2
        lift = math.floor(bounce*(24-bounce)*(t < 24 and 1 or .32))
    end
    -- Rotate the two native sprites in opposite directions as they travel.
    for i, ball in ipairs(pair) do
        local sign = i == 1 and 1 or -1
        local dir = spin[(sign*(1+travel//112))%4+1]
        ball:Pose(dir, sign*travel, lift, 0)
    end
    tick = (tick+1)%144
end)
