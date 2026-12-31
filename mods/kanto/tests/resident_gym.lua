-- Run from the repository root with lua mods/kanto/tests/resident_gym.lua.
local enter, idle, actors, attempts, capacity
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone)
        assert(zone == 464)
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
        assert(s.zone == 464 and s.sprite == 4217 and s.decoration)
        if attempts > capacity then return nil, "full" end
        local a = {directions={}}
        function a:Pose(dir, dx, dy, dz, animate)
            assert(animate and dy < 0 and math.type(dx) == "integer" and math.type(dz) == "integer")
            local x, z = s.x + dx/256, s.z + dz/256
            -- Both lanes stay clear of the swimmer and the statues.
            if s.x == 6 then
                assert(x > 5 and x < 8 and z > 11 and z < 12)
            else
                assert(x > 11 and x < 15 and z > 10.5 and z < 14.5)
            end
            if self.z then assert(math.abs(z-self.z) < 0.06 and math.abs(x-self.x) < 0.06) end
            self.x, self.z = x, z
            self.directions[dir] = true
            self.first = self.first or {x, z}
        end
        actors[s.id] = a
        return a
    end,
}
dofile("mods/kanto/zones/cerulean/resident_gym.lua")
for _, slots in ipairs({2, 0, 1, 2}) do
    actors, attempts, capacity = {}, 0, slots
    enter()
    for _ = 1, 265 do idle() end
    assert(attempts == 2)
    for i = 1, slots do
        local a = actors["gym-staryu-"..i]
        assert(a.x == a.first[1] and a.z == a.first[2])
        assert(a.directions[0] and a.directions[1] and a.directions[2] and a.directions[3])
    end
end
print("Cerulean Staryu paths, loop, re-entry and capacity OK")
