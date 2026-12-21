local Q, G = Mod.Quest(), Mod.Game
local vectors = {[0] = {0,-1}, {0,1}, {-1,0}, {1,0}}

-- The lane is a cheap filter. Eidos checks the actual actor, height and
-- obstacles again at the start of the scene and before each step.
return function(map, id, x, z, dir, range, challenge, retired)
    if range == 0 then return end
    local dx, dz = table.unpack(vectors[dir])
    map:onStep(function(e)
        if Q.active() or Q.data[id] or (retired and retired()) then return end
        local distance = (e.x - x) * dx + (e.z - z) * dz
        if distance < 1 or distance > range or x + dx * distance ~= e.x or z + dz * distance ~= e.z then return end
        local actor = G.GetNPC(id)
        if not actor or not actor:SightDistance(range, dir) then return end
        Q.run(id, function()
            if actor:ApproachPlayer(range, dir) then challenge(actor) end
        end)
    end)
end
