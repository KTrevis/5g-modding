if not Mod.Game.PoseDecoration then return end

local Q = require("mods.scenario-kit.quest")
local onVisit = require("systems.wildlife.ambient_visit")
local Patrol = require("mods.actors.patrol")
local tunnel = Q.map(641)
local abs, floor, min = math.abs, math.floor, math.min
local trail, group, steps, elapsed, pace, retreat, bonus

local function spawn(id, sprite, tile)
    return Patrol.SpawnNPC {id=id, zone=641, sprite=sprite, decoration=true, x=tile.x, z=tile.z, dir=1}
end

local function emerge(i, tile)
    local trio = i == 3 and bonus
    local body = spawn("burrow-"..i, trio and 4148 or 4147, tile)
    if not body then return end
    group[i] = {body=body, dust=spawn("soil-"..i, 0x3701, tile), anchor=tile, age=0}
    if i == 1 or trio then Mod.Game.PlayCry(trio and 51 or 50) end
end

local function remove(b)
    b.body:Despawn()
    if b.dust then b.dust:Despawn() end
end

-- Keep the formation inside the walls at the sides of the tunnel.
local function sideways(x, offset)
    if (x >= 94 and offset > 0) or (x <= 91 and offset < 0) then return 0 end
    return offset
end

local function draw(i, b)
    -- Follow past steps one tile apart. Blend the lateral offsets on bends
    -- so the line turns gradually and stays clear of the party leader.
    local from, to, ahead = trail[i+3], trail[i+2], trail[i+1]
    local dx, dz = to.x-from.x, to.z-from.z
    local dir = dx < 0 and 2 or dx > 0 and 3 or dz < 0 and 0 or 1
    local u = min(1, elapsed/pace)
    local sway = (i%2 == 1 and 1 or -1)*(i == 1 and 165 or 110) + 14*math.sin(b.age*.19)
    local sideX = sideways(from.x, dz*sway)*(1-u) + sideways(to.x, (ahead.z-to.z)*sway)*u
    local sideZ = (dx*(1-u) + (ahead.x-to.x)*u)*sway
    local x = floor((from.x-b.anchor.x + dx*u)*256 + sideX)
    local z = floor((from.z-b.anchor.z + dz*u)*256 - sideZ)
    local down = retreat and math.max(0, retreat-(i-1)*5) or 0
    local depth = math.max(0, 1-b.age/11, down/10)
    b.body:Pose(dir, x, floor(-500*depth*depth), z, true)
    if b.dust then
        local pose = (b.age < 10 or down > 0) and 2 or (b.age//5)%2
        b.dust:Pose(pose, x-dx*100, 0, z-dz*100)
    end
    b.age = b.age+1
end

onVisit(tunnel, function()
    trail, group, steps, elapsed, pace, retreat = {}, {}, 0, 0, 16, nil
end, function()
    if not trail then return end
    local p = Q.player:position()
    if not p then return end
    local last = trail[1]
    if not last then
        if p.x < 89 or p.x > 95 or p.z < 63 or p.z > 75 then return end
        trail[1] = {x=p.x, z=p.z}
        bonus = math.random(3) == 1
        return
    end
    elapsed = elapsed+1
    if not retreat and (p.x ~= last.x or p.z ~= last.z) then
        local back = trail[2]
        if abs(p.x-last.x)+abs(p.z-last.z) ~= 1 or (back and back.x == p.x and back.z == p.z) then
            retreat = 0
        else
            table.insert(trail, 1, {x=p.x, z=p.z})
            trail[7] = nil
            steps, pace, elapsed = steps+1, min(16, elapsed), 0
            if steps >= 3 and steps <= 5 then emerge(steps-2, trail[steps+1]) end
            if steps >= 13 then retreat = 0 end
        end
    end
    if steps >= 3 and elapsed >= 42 and not retreat then retreat = 0 end
    for i,b in pairs(group) do
        if retreat and retreat >= 10+(i-1)*5 then
            remove(b)
            group[i] = nil
        else
            draw(i, b)
        end
    end
    if retreat then
        retreat = retreat+1
        if not next(group) then trail = nil end
    end
end)
