-- Run from the repository root with lua mods/kanto/tests/resident_lab.lua.
local enter, idle, live, blocked, attempts
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone)
        assert(zone == 731)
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
        assert(s.zone == 731 and s.sprite == 4234 and s.decoration)
        assert(s.id == "lab-porygon-"..attempts)
        if blocked == attempts or blocked == 3 then return nil, "full" end
        local actor = {poses={}}
        function actor:Pose(dir, dx, dy, dz, animate)
            assert(animate and dir >= 0 and dir <= 3)
            assert(math.type(dx) == "integer" and math.type(dz) == "integer")
            assert(math.type(dy) == "integer" and dy > 0)
            local x,z = s.x+dx/256, s.z+dz/256
            assert(x >= 4 and x <= 12 and z >= 3 and z < 6)
            assert(z < 4 or x < 5)
            self.poses[#self.poses+1] = table.concat({dir,dx,dy,dz},",")
        end
        live[attempts] = actor
        return actor
    end,
}
dofile("mods/kanto/zones/pallet/resident_lab.lua")
for _, unavailable in ipairs({0, 1, 2, 3, 0}) do
    live, blocked, attempts = {}, unavailable, 0
    enter()
    for _=1,640 do idle() end
    assert(attempts == 2)
    for i=1,2 do
        if i == unavailable or unavailable == 3 then
            assert(not live[i])
        else
            local poses = live[i].poses
            assert(#poses == 640 and poses[1] ~= poses[161])
            for t=1,320 do assert(poses[t] == poses[t+320]) end
        end
    end
end
print("Cinnabar Porygon patrols OK")
