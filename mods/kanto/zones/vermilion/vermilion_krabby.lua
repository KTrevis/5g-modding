if not Mod.Game.PoseDecoration then return end

local Q = require("mods.scenario-kit.quest")
local onVisit = require("systems.wildlife.ambient_visit")
local Patrol = require("mods.actors.patrol")
local city = Q.map(545)
local floor, sin, min, max = math.floor, math.sin, math.min, math.max
local pair, tick

local function spawn(id, sprite, x, dir)
    return Patrol.SpawnNPC {id=id, zone=545, sprite=sprite, x=x, z=271, dir=dir, decoration=true}
end

local function crab(i, x, delay, depth)
    local body = spawn("krabby-"..i, 4195, x, 3)
    if body then
        pair[#pair+1] = {body=body, x=x, delay=delay, depth=depth, id=i}
    end
end

onVisit(city, function()
    pair, tick = nil, nil
end, function()
    if pair and #pair == 0 then return end
    if not tick then
        local p = Q.player:position()
        if not p or p.x < 119 or p.x > 146 or p.z < 260 or p.z > 280 then return end
        if not pair then
            pair = {}
            crab(1, 132, 0, 40)
            crab(2, 134, 32, -45)
        end
        if #pair == 0 or p.x < 128 or p.x > 135 or p.z < 268 or p.z > 271 then return end
        tick = 0
        Mod.Game.PlayCry(98)
    end
    for i = #pair, 1, -1 do
        local b = pair[i]
        local t = tick-b.delay
        -- Scuttle sideways in two bursts along the sand in front of the Center.
        local run = min(32,max(0,t)) + min(36,max(0,t-44))
        local dive = max(0,t-80)
        if b.body then
            if dive >= 20 then
                b.body:Despawn()
                b.body = nil
            else
                local x = (129-b.x)*256*run/68 - dive*23
                local moving = (t >= 0 and t < 32) or (t >= 44 and t < 80)
                local y = dive > 0 and dive*(14-dive*2) or moving and 15*math.abs(sin(t*.45)) or 0
                b.body:Pose(3, floor(x), floor(y), b.depth, moving)
            end
        end
        if dive == 16 then b.spray = spawn("krabby-spray-"..b.id, 0x3702, 128, 0) end
        if dive >= 42 then
            if b.spray then b.spray:Despawn() end
            table.remove(pair, i)
        elseif b.spray then
            local pose = dive < 21 and 0 or dive < 27 and 1 or dive < 34 and 2 or 3
            b.spray:Pose(pose, -124, -42, b.depth)
        end
    end
    tick = tick+1
end)
