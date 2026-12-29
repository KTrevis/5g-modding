if not Mod.Game.PoseDecoration then return end

local Q = require("mods.scenario-kit.quest")
local Patrol = require("mods.actors.patrol")
local plant = Q.map(511)
local floor, sin, cos = math.floor, math.sin, math.cos
local patrols, tick

-- Anchor each flight one tile in front of the cabinets. Offsets use 1/256 tile.
local function orbit(a, center)
    local side, front = cos(a), sin(a)
    return center+380*side, 326-192*front+22*sin(5*a), -96+164*front,
        math.abs(front) < .38 and (side > 0 and 1 or 0) or (front > 0 and 2 or 3)
end

local function sweep(a)
    -- Turn at the ends of the aisle and pass the panels at two heights.
    local side, front = cos(a), sin(a)
    return 410*side, 230+94*front+18*sin(4*a), 62*front, front > 0 and 2 or 3
end

local function inspect(a, center)
    -- Hover up close to the controls, then back away in a figure eight.
    return center+166*sin(2*a), 255+112*cos(a), -30-80*cos(a), cos(a) > 0 and 0 or 1
end

local routes = {
    -- x, z, period, initial angle, path, horizontal offset
    {12, 37, 240, 0, orbit, 128},
    {12, 37, 240, math.pi, orbit, 128},
    {11, 32, 212, 1, sweep},
    {25, 37, 178, 2, inspect, 128},
    {25, 47, 206, 0, orbit, -128},
    {33, 47, 224, 3, inspect, 128},
    {49, 47, 264, 4, inspect, 128},
    {34, 27, 194, 2, sweep},
}

plant:onEnter(function()
    patrols, tick = nil, 0
end)

plant:onIdle(function()
    if not patrols then
        patrols = {}
        for i, route in ipairs(routes) do
            patrols[i] = Patrol.SpawnNPC {
                zone=511, id="plant-magnemite-"..i, sprite=4178,
                x=route[1], z=route[2], dir=1, decoration=true,
            }
        end
    end
    for i, actor in pairs(patrols) do
        local route = routes[i]
        local angle = (tick%route[3])*2*math.pi/route[3]+route[4]
        local dx, dy, dz, dir = route[5](angle, route[6])
        actor:Pose(dir, floor(dx), floor(dy), floor(dz), true)
    end
    tick = tick+1
end)
