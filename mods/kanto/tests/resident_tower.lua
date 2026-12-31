-- Run from the repository root with lua mods/kanto/tests/resident_tower.lua.
local enter, idle, actors, attempts, skip
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone)
        assert(zone == 504)
        return {
            onEnter=function(_, f) enter=f end,
            onIdle=function(_, f) idle=f end,
        }
    end,
}
Mod = {Game={PoseDecoration=function() end}}
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(s)
        attempts = attempts+1
        assert(s.id == "tower-cubone-"..attempts)
        assert(s.zone == 504 and s.sprite == 4201 and s.decoration and s.z == 14)
        if skip == attempts or skip == 3 then return nil, "full" end
        local actor = {x=s.x}
        function actor:Pose(dir, dx, dy, dz, walk)
            assert(dz == 0 and dy <= 0 and dy >= -36)
            assert(math.type(dy) == "integer" and math.type(dx) == "integer")
            local x = s.x+dx/256
            assert(x >= 13 and x <= 15 and math.abs(x-self.x) < 0.03)
            self.dir, self.x, self.dy = dir, x, dy
            self.walked = self.walked or walk
            self.bowed = self.bowed or dy < 0
        end
        actors[attempts] = actor
        return actor
    end,
}
dofile("mods/kanto/zones/lavender/resident_tower.lua")
for _, unavailable in ipairs({0, 1, 2, 3, 0}) do
    skip, attempts, actors = unavailable, 0, {}
    enter()
    for t = 0, 288 do
        idle()
        local a, b = actors[1], actors[2]
        if a and b then
            assert(a.x == 13 and b.x >= 14)
            if t == 90 then assert(a.dir == 3 and b.dir == 2 and b.x == 14) end
            if t == 165 then assert(a.dy < 0 and b.dy < 0) end
        end
    end
    assert(attempts == 2)
    for i, a in pairs(actors) do
        assert(a.x == 11+2*i and a.dir == 0 and a.bowed and a.dy == 0)
        assert(a.walked == (i == 2 and skip == 0))
    end
end
print("Tower Cubone paths, gestures, re-entry and capacity OK")
