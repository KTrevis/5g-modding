package.path = "mods/kanto/?.lua;"..package.path
math.random = function(n) assert(n == 2) return 1 end
-- Run from the repository root with lua mods/kanto/tests/ambient_meowth.lua.
local enter, idle, slots, cries = nil, nil, 2, 0
local live, p = {}, {x=48,z=269}
local town = {
    onEnter=function(_, f) enter=f end,
    onIdle=function(_, f) idle=f end,
}
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone) assert(zone == 428) return town end,
    player={position=function() return p end},
}
Mod = {Game={PoseDecoration=function() end, PlayCry=function(id)
    assert(id == 52)
    cries = cries+1
end}}
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(s)
        assert(s.zone == 428 and s.decoration and s.x == 48 and s.z == 262)
        assert(not live[s.sprite])
        if slots == 0 then return nil end
        slots = slots-1
        local actor = {turns=""}
        function actor:Pose(dir, x, y, z, animate)
            assert(animate and y >= 0 and y <= 42 and z <= 0)
            if dir ~= self.dir then self.turns = self.turns..dir end
            self.dir = dir
            self.distance = ({[1]=z, [3]=x+7*256, [0]=7*256-z})[dir]
            if dir == 3 and z < 0 then self.distance = x+12*256 end
        end
        function actor:Despawn()
            assert(live[s.sprite] == self)
            live[s.sprite] = nil
            slots = slots+1
        end
        live[s.sprite] = actor
        return actor
    end,
}
dofile("mods/kanto/systems/wildlife/ambient_meowth.lua")
enter()
idle()
assert(not next(live))
p.z = 265
idle()
local rat, cat = live[4115], live[4149]
assert(rat and cat)
local gap = rat.distance-cat.distance
for i = 1, 240 do
    idle()
    if not next(live) then break end
    assert(live[4149])
    if live[4115] then
        local separation = rat.distance-cat.distance
        assert(separation > 256 and separation <= gap)
        gap = separation
    end
end
assert(rat.turns == "1303" and cat.turns == rat.turns and gap < 640)
idle()
assert(not next(live) and slots == 2 and cries == 1)
for capacity = 0, 1 do
    slots = capacity
    enter()
    idle()
    assert(not next(live) and slots == capacity and cries == 1)
end
print("Pallet chase, turns, spacing, cleanup and actor limits OK")
