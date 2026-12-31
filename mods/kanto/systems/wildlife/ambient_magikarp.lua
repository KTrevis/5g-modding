local Q = require("mods.scenario-kit.quest")
local onVisit = require("systems.wildlife.ambient_visit")
local Patrol = require("mods.actors.patrol")
local inset, duration = 152, 48

return function(zone, start, z, finish, left, top, right, bottom)
    local town = Q.map(zone)
    local tick, fish, spray
    local sign = finish > start and 1 or -1
    local dir = sign == 1 and 3 or 2
    local low, high = math.min(start, finish), math.max(start, finish)

    local function actor(id, sprite, x, dir)
        return Patrol.SpawnNPC {id=id, zone=zone, sprite=sprite, x=x, z=z, dir=dir, decoration=true}
    end

    onVisit(town, function()
        tick, fish, spray = nil, nil, nil
    end, function()
        if not tick then
            local p = Q.player:position()
            if not p or p.x < left or p.x > right or p.z < top or p.z > bottom then return end
            if top < z and bottom >= z and p.z >= z-2 and p.x >= low and p.x <= high then return end
            tick = 0
        end
        if tick >= duration+29 then return end

        -- Each facing of the splash sheet is one stage from spray to ripples.
        if tick == 0 or tick == duration then
            spray = actor("pond-spray", 0x3702, tick == 0 and start or finish, 0)
        end
        if spray then
            local age = tick % duration
            if age >= 28 then
                spray:Despawn()
                spray = nil
            else
                local pose = age < 5 and 0 or age < 11 and 1 or age < 18 and 2 or 3
                spray:Pose(pose, tick < duration and sign*inset or -sign*inset, -42, 0)
            end
        end

        if tick == 4 then
            fish = actor("pond-magikarp", 4226, start, dir)
            if fish then Mod.Game.PlayCry(129) end
        end
        if fish then
            local u = (tick-4)/duration
            if u >= 1 then
                fish:Despawn()
                fish = nil
            else
                local x = sign*(inset + math.floor(u*((high-low)*256-2*inset)))
                local height = math.floor(4*u*(1-u)*880)-400
                fish:Pose(dir, x, height, 0, true)
            end
        end
        tick = tick+1
    end)
end
