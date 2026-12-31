if not Mod.Game.PoseDecoration then return end

local Q = require("mods.scenario-kit.quest")
local onVisit = require("systems.wildlife.ambient_visit")
local Patrol = require("mods.actors.patrol")
local north = Q.map(682)
local floor, sin = math.floor, math.sin
local herd, tick

local function spawn(id, sprite, z)
    return Patrol.SpawnNPC {
        zone=682, id=id, sprite=sprite, decoration=true, x=88, z=z, dir=2,
    }
end

local function clear()
    for _, runner in ipairs(herd) do
        runner.body:Despawn()
        if runner.dust then runner.dust:Despawn() end
    end
    herd = {}
end

onVisit(north, function()
    herd, tick = nil, 0
end, function()
    if not herd then
        local p = Q.player:position()
        if not p or p.x < 72 or p.x > 75 or p.z < 38 or p.z > 41 then return end
        -- The open strip behind the rest house runs west above the hedges.
        herd = {}
        for i, z in ipairs({35, 34, 36}) do
            local body = spawn("tauros-"..i, 4225, z)
            if not body then clear() return end
            herd[i] = {body=body, z=z}
        end
        for i, runner in ipairs(herd) do
            runner.dust = spawn("tauros-dust-"..i, 0x3701, runner.z)
        end
    end
    if #herd == 0 then return end
    if tick == 44 then Mod.Game.PlayCry(128) end
    if tick >= 230 then clear() return end

    for i, runner in ipairs(herd) do
        local x = (i-1)*590 - 44*tick
        local z = floor(36*sin(tick*.055+i))
        local stride = (tick+4*i)%13
        local lift = floor(38*sin(stride*math.pi/13))
        runner.body:Pose(2, x, lift, z, true)
        -- Leave each puff at the hoofprint until the next stride.
        if runner.dust then runner.dust:Pose(stride*4//13, x+140+44*stride, 0, z) end
    end
    tick = tick+1
end)
