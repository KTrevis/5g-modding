local Q = require("mods.scenario-kit.quest")
local onVisit = require("systems.wildlife.ambient_visit")
local Patrol = require("mods.actors.patrol")
local abs, floor, sin = math.abs, math.floor, math.sin

local function facing(dx, dz)
    if abs(dx) > abs(dz) then return dx < 0 and 2 or 3 end
    return dz < 0 and 0 or 1
end

return function(zone, x, z, coverX, coverZ)
    local route = Q.map(zone)
    local dx, dz = coverX-x, coverZ-z
    local run = math.ceil(math.sqrt(dx*dx+dz*dz)*9)
    local away = facing(dx, dz)
    local rat, tick, toward, mark

    onVisit(route, function()
        rat, tick, mark = nil, nil, nil
    end, function()
        if not tick then
            local p = Q.player:position()
            if not p then return end
            local px, pz = p.x-x, p.z-z
            if abs(px) > 14 or abs(pz) > 10 then return end
            if not rat then
                rat = Patrol.SpawnNPC {
                    zone=zone, id="shy-rattata", sprite=4115, x=x, z=z, dir=away ~ 1, decoration=true,
                }
                if not rat then tick = 0 return end
            end
            if px*px+pz*pz > 9 then return end
            toward, tick = facing(px, pz), 0
            mark = Patrol.SpawnNPC {
                zone=zone, id="rattata-alert", sprite=0x3703, x=x, z=z, dir=0, decoration=true,
            }
            Mod.Game.PlayCry(19)
        end
        if not rat then return end

        -- Flinch toward the player, sprint in short bounds, then duck under the grass.
        if tick < 20 then
            local lift = math.max(0, tick*(12-tick)*3)
            rat:Pose(toward, 0, lift, 0)
            if mark then mark:Pose(tick < 8 and 0 or 1, 0, 248+lift, 0) end
        elseif tick < 20+run then
            if mark then mark:Despawn() mark = nil end
            local t = tick-20
            local u = t/run
            local height = 32*sin(math.pi*(t%8)/8)-math.max(0, t-run+9)^2*4
            rat:Pose(away, floor(256*dx*u), floor(height), floor(256*dz*u), true)
        else
            rat:Despawn()
            rat = nil
        end
        tick = tick+1
    end)
end
