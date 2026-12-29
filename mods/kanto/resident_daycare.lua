if not Mod.Game.PoseDecoration then return end

local Q = require("mods.scenario-kit.quest")
local Patrol = require("mods.actors.patrol")
local route = Q.map(471)
local pets, tick

-- The two Nidoran lend their places to the player's boarders.
local function pet(i, x, fallback)
    local boarder = Mod.Game.GetDaycare(true, i)
    local sprite = boarder and 0x3800 + boarder.species or fallback
    local actor = Patrol.SpawnNPC {
        zone=471, id="daycare-pet-"..i, sprite=sprite, x=x, z=124, dir=1, decoration=true,
    }
    return actor
end

-- Walk around the corners of the house, leaving the door at x=175 clear.
local function stroll(actor, i)
    local side = i == 1 and 1 or -1
    local inward, outward = i == 1 and 3 or 2, i == 1 and 2 or 3
    local t = (tick + (i == 1 and 0 or -12)) % 300
    local x, y, z, dir, moving = 0, 0, -768, 1, false
    if t < 72 then
        z, moving = z + t*768//72, true
    elseif t < 112 then
        x, z, dir, moving = (t-72)*512//40, 0, inward, true
    elseif t < 180 then
        local jump = math.max(0, 10-math.abs(t-142))
        x, y, z, dir = 512, jump*(20-jump), 0, inward
    elseif t < 220 then
        x, z, dir, moving = (220-t)*512//40, 0, outward, true
    elseif t < 292 then
        z, dir, moving = -(t-220)*768//72, 0, true
    end
    actor:Pose(dir, side*x, y, z, moving)
end

route:onEnter(function()
    pets, tick = nil, 0
end)

route:onIdle(function()
    if not pets then pets = {pet(1,172,4126), pet(2,178,4129)} end
    for i, actor in pairs(pets) do stroll(actor, i) end
    tick = tick+1
end)
