if not Mod.Game.PoseDecoration then return end

local Q = require("mods.scenario-kit.quest")
local Patrol = require("mods.actors.patrol")
local lab = Q.map(731)
local floor, sin, pi = math.floor, math.sin, math.pi
local pair, tick

local function porygon(i, x, z)
    return Patrol.SpawnNPC {
        zone=731, id="lab-porygon-"..i, sprite=4234,
        x=x, z=z, dir=0, decoration=true,
    }
end

lab:onEnter(function()
    pair, tick = nil, 0
end)

lab:onIdle(function()
    if not pair then pair = {porygon(1,5,3), porygon(2,4,5)} end
    -- Shuttle between the laptop and the servers. Stop and face each screen.
    local t = tick % 160
    local u = math.min(t/112, 1)
    local progress = u*u*(3-2*u)
    local x = tick < 160 and progress or 1-progress
    local bob = floor(20*sin(tick*pi/32))
    if pair[1] then
        local dir = t >= 112 and 0 or tick < 160 and 3 or 2
        pair[1]:Pose(dir, floor(1728*x)-96, 62+bob, 64, true)
    end
    -- The second Porygon inspects the tank and returns to the laptop.
    if pair[2] then
        local dir = t < 112 and (tick < 160 and 0 or 1) or (tick < 160 and 0 or 2)
        pair[2]:Pose(dir, 32, 54-bob, floor(48-384*x), true)
    end
    tick = (tick+1)%320
end)
