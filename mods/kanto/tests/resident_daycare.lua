local enter, idle, live, boarders, capacity
local route = {
    onEnter=function(_, f) enter=f end,
    onIdle=function(_, f) idle=f end,
}
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone) assert(zone == 471) return route end,
}
Mod = {Game={
    PoseDecoration=function() end,
    GetDaycare=function(pair, i)
        assert(pair and (i == 1 or i == 2))
        if boarders[i] then return {species=boarders[i]} end
    end,
}}
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(s)
        assert(s.zone == 471 and s.decoration and s.z == 124)
        if #live == capacity then return nil, "full" end
        local pet = {sprite=s.sprite, poses=0}
        function pet:Pose(dir, dx, dy, dz, animate)
            local x,z = s.x+dx/256, s.z+dz/256
            assert(dir >= 0 and dir < 4 and type(animate) == "boolean")
            assert(x >= 172 and x <= 178 and x ~= 175 and z >= 121 and z <= 124)
            if z < 124 then assert(x == 172 or x == 178) end
            if dy > 0 then
                assert((x == 174 or x == 176) and z == 124 and not animate)
                self.jumped = true
            end
            self.poses = self.poses+1
        end
        live[#live+1] = pet
        return pet
    end,
}
dofile("mods/kanto/zones/cerulean/resident_daycare.lua")
local function visit(slots, limit)
    boarders, live, capacity = slots, {}, limit
    enter()
    for _ = 1,600 do idle() end
    assert(#live == limit)
    for _, pet in ipairs(live) do assert(pet.poses == 600 and pet.jumped) end
end
visit({}, 2)
assert(live[1].sprite == 4126 and live[2].sprite == 4129)
visit({25}, 2)
assert(live[1].sprite == 0x3819 and live[2].sprite == 4129)
visit({1,649}, 2)
assert(live[1].sprite == 0x3801 and live[2].sprite == 0x3A89)
visit({}, 1)
visit({}, 0)
