local enter, idle, p, live, crate, capacity = nil, nil, {x=169,z=304}, {}, 167.5, 2
local map = {
    onEnter=function(_, f) enter=f end,
    onIdle=function(_, f) idle=f end,
}
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone) assert(zone == 650) return map end,
    player={position=function() return p end},
}
Mod = {Game={
    PoseDecoration=function() end,
    MoveProp=function(x,z,target,row)
        assert(z == 302.5 and row == z and target >= 167.5 and target <= 173.5)
        if x ~= crate then return false end
        crate = target
        return true
    end,
}}
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(s)
        assert(s.zone == 650 and s.sprite == 4164 and s.decoration and s.z == 302)
        assert(not live[s.id])
        if capacity == 0 then return nil, "full" end
        capacity = capacity-1
        local actor = {}
        function actor:Pose(dir, dx, dy, dz, moving)
            assert(dir == s.dir and dy <= 0 and math.abs(dz) < 128)
            local side = dir == 3 and -1 or 1
            assert(s.x+.5+dx/256 == crate+side*.75)
            self.moving = moving
        end
        function actor:Despawn()
            live[s.id] = nil
            capacity = capacity+1
        end
        live[s.id] = actor
        return actor
    end,
}
dofile("mods/kanto/zones/vermilion/resident_port.lua")
enter()
capacity = 1
idle()
assert(not next(live) and crate == 167.5)
capacity = 2
for i=0,287 do
    idle()
    assert(live["port-machoke-1"].moving == (i%144 < 112))
    if i == 112 then assert(crate == 173.5) end
end
assert(crate == 168.5)
for _=1,60 do idle() end
assert(crate > 168.5)
-- Re-enter with the chunk still loaded, then with the original scenery.
for _, reload in ipairs({false,true}) do
    live, capacity = {}, 2
    if reload then crate = 167.5 end
    enter()
    idle()
    assert(crate == 168.5)
    for _=1,60 do idle() end
    assert(crate > 168.5)
end
p.x = 138
idle()
assert(not next(live) and crate == 167.5)
print("Vermilion dock cargo OK")
