if not Mod.Game.PoseDecoration then return end

local Q = require("mods.scenario-kit.quest")
local onVisit = require("systems.wildlife.ambient_visit")
local Patrol = require("mods.actors.patrol")
local forest = Q.map(442)
local sin, floor = math.sin, math.floor
local swarm, clock, start

local function butterfly(i, x, z, side, delay)
    local actor = Patrol.SpawnNPC {
        zone=442, id="butterfree-"..i, sprite=4108, x=x, z=z, dir=1, decoration=true,
    }
    if actor then
        swarm[#swarm+1] = {actor=actor, side=side, delay=delay, phase=i*2.1}
    end
end

onVisit(forest, function()
    swarm, clock, start = nil, 0, nil
end, function()
    if swarm and #swarm == 0 then return end
    if not start then
        local p = Q.player:position()
        if not p or p.z < 60 or math.abs(p.x-34) > 16 then return end
        if not swarm then
            swarm = {}
            butterfly(1, 31, 70, -1, 12)
            butterfly(2, 39, 69, 1, 0)
            butterfly(3, 37, 71, 1, 26)
        end
        if #swarm > 0 and math.abs(p.x-34) <= 5 and math.abs(p.z-71) <= 2 then
            start = clock
            Mod.Game.PlayCry(12)
        end
    end

    for i = #swarm, 1, -1 do
        local b = swarm[i]
        local t = start and math.max(0, clock-start-b.delay) or 0
        if t >= 184 then
            b.actor:Despawn()
            table.remove(swarm, i)
        else
            -- Hover over the grass, drift along the clearing, then rise above the canopy.
            local a = clock*.052 + b.phase
            local glide = t*t/(t+32)
            local climb = math.max(0, t-92)
            local x = 150*sin(a) + b.side*glide*11
            local y = 116 + 42*sin(a*1.6) + 15*sin(clock*.32+b.phase) + glide*1.7 + climb*climb*.29
            local z = 78*sin(a*1.3) - glide*1.5
            local dir = t > 116 and 0 or t > 10 and (b.side < 0 and 2 or 3) or 1
            b.actor:Pose(dir, floor(x), floor(y), floor(z), true)
        end
    end
    clock = clock+1
end)
