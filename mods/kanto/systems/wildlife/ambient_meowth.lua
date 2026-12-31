if not Mod.Game.PoseDecoration then return end

local Q = require("mods.scenario-kit.quest")
local onVisit = require("systems.wildlife.ambient_visit")
local Patrol = require("mods.actors.patrol")
local town = Q.map(428)
local rat, cat, tick

local function runner(id, sprite)
    return Patrol.SpawnNPC {
        zone=428, id=id, sprite=sprite, decoration=true, x=48, z=262, dir=1,
    }
end

-- Round the west house, cross its front path, then dart between the houses.
-- Both runners follow the same corners, with Meowth gaining on the straight.
local function chase(actor, distance, stride)
    local x, z, dir
    if distance < 0 then
        x, z, dir = -7*256, distance, 1
    elseif distance < 7*256 then
        x, z, dir = distance-7*256, 0, 3
    elseif distance < 12*256 then
        x, z, dir = 0, 7*256-distance, 0
    else
        x, z, dir = distance-12*256, -5*256, 3
    end
    actor:Pose(dir, x, math.floor(42*math.sin(math.pi*(tick%stride)/stride)), z, true)
end

onVisit(town, function()
    rat, cat, tick = nil, nil, nil
end, function()
    if not tick then
        local p = Q.player:position()
        if not p or p.x < 47 or p.x > 49 or p.z < 264 or p.z > 265 then return end
        tick = 0
        rat = runner("pallet-rattata", 4115)
        if not rat then return end
        cat = runner("pallet-meowth", 4149)
        if not cat then rat:Despawn() rat = nil return end
    end
    if not cat then return end
    if tick == 48 then Mod.Game.PlayCry(52) end
    local lead = tick*30-5*256
    local gap = 640-math.min(288, math.max(0, lead//6))
    if rat then
        if lead >= 15*256 then
            rat:Despawn()
            rat = nil
        else
            chase(rat, lead, 10)
        end
    end
    if lead-gap >= 15*256 then
        cat:Despawn()
        cat = nil
    else
        chase(cat, lead-gap, 13)
    end
    tick = tick+1
end)
