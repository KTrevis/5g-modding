local Q = require("mods.scenario-kit.quest")
local onVisit = require("systems.wildlife.ambient_visit")
local Patrol = require("mods.actors.patrol")
local beats = {1, 1, 2, 3, 3, 2}

return function(zone, x, z, count)
    local route = Q.map(zone)
    local flock, tick

    local function part(id, sprite, x, z, dir)
        return Patrol.SpawnNPC {id=id, zone=zone, sprite=sprite, x=x, z=z, dir=dir, decoration=true}
    end

    local function bird(i, x, z, dir, drift, delay, offset)
        local body = part("pidgey-"..i, 4112, x, z, dir)
        if not body then return end
        local wings = part("wings-"..i, 0x3700, x, z, 0)
        if not wings then body:Despawn() return end
        if offset ~= 0 then body:Pose(dir, offset, 0, 0) end
        flock[#flock+1] = {body=body, wings=wings, x=x, z=z, id=i, drift=drift, delay=delay, offset=offset}
    end

    local function spawn()
        flock = {}
        bird(1, x, z-1, 1, -3, 0, 0)
        bird(2, x+1, z, 2, 15, 5, 0)
        -- Leave room for the last bubble without putting the bird under Route 1's trees.
        if count == 3 then bird(3, x, z+1, 3, -15, 9, -152) end
    end

    onVisit(route, function()
        flock, tick = nil, nil
    end, function()
        if flock and #flock == 0 then return end
        if not tick then
            local p = Q.player:position()
            if not p or math.abs(p.z-z) > 10 or math.abs(p.x-x) > 14 then return end
            if not flock then spawn() end
            if #flock == 0 or math.abs(p.x-x-.5) > 4 or math.abs(p.z-z) > 4 then return end
            tick = -18
            Mod.Game.PlayCry(16)
        end
        for i = #flock, 1, -1 do
            local b = flock[i]
            local t = tick - b.delay
            if t == -18 then b.mark = part("pidgey-alert-"..b.id, 0x3703, b.x, b.z, 0) end
            if b.mark then
                if t < 0 then
                    b.mark:Pose(t < -10 and 0 or 1, b.offset, 248 + math.max(0, 36-(t+12)*(t+12)), 0)
                else
                    b.mark:Despawn()
                    b.mark = nil
                end
            end
            if t >= 44 then
                b.body:Despawn()
                b.wings:Despawn()
                table.remove(flock, i)
            elseif t >= 0 then
                -- Climb above the tree line before spreading out.
                local dx = b.offset + math.floor(b.drift*t*math.min(1, t/28))
                -- Clear the screen before Oak stops a running player at z=244.
                local climb = math.max(0, t-20)
                local height = math.floor(26*t + 1.65*climb*climb + 13*math.sin(t*math.pi/6))
                local dz = -14*t
                b.body:Pose(0, dx, height, dz)
                b.wings:Pose(beats[(t//2)%6+1], dx, height, dz+3)
            end
        end
        tick = tick + 1
    end)
end
