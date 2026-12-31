if not Mod.Game.PoseDecoration then return end

local Q = require("mods.scenario-kit.quest")
local onVisit = require("systems.wildlife.ambient_visit")
local Patrol = require("mods.actors.patrol")
local town = Q.map(496)
local sin, cos, floor = math.sin, math.cos, math.floor
local ghosts, tick

local function haunt(id, x, z, speed, phase)
    local actor = Patrol.SpawnNPC {
        zone=496, id="lavender-gastly-"..id, sprite=4189, x=x, z=z, dir=1, decoration=true,
    }
    if actor then
        ghosts[#ghosts+1] = {actor=actor, speed=speed, phase=phase}
    end
end

onVisit(town, function()
    ghosts, tick = nil, 0
end, function()
    -- Match Lavender's night lighting, including a change of hour in town.
    local hour = Mod.Game.ClockHour() or 12
    if hour >= 5 and hour < 20 then
        if ghosts then
            for _, g in ipairs(ghosts) do g.actor:Despawn() end
            ghosts = nil
        end
        return
    end
    if not ghosts then
        ghosts = {}
        haunt(1, 269, 174, .017, -1.2)
        haunt(2, 273, 175, .014, 2.4)
    end

    -- Drift in separate loops across the tower forecourt.
    for _, g in ipairs(ghosts) do
        local a = tick*g.speed + g.phase
        local along, across = sin(a), cos(a)
        local dir = across > .35 and 3 or across < -.35 and 2 or along > 0 and 1 or 0
        local height = 98 + 44*sin(a*4) + 18*sin(a*7)
        g.actor:Pose(dir, floor(310*along), floor(height), floor(120*along - 168*across), true)
    end
    tick = tick+1
end)
