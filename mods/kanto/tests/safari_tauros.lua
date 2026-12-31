package.path = "mods/kanto/?.lua;"..package.path
math.random = function(n) assert(n == 2) return 1 end
-- Run from the repository root with lua mods/kanto/tests/safari_tauros.lua.
local enter, idle, p, cries, live = nil, nil, {x=76, z=40}, 0, {}
local map = {
    onEnter=function(_, f) enter=f end,
    onIdle=function(_, f) idle=f end,
}
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone) assert(zone == 682) return map end,
    player={position=function() return p end},
}
Mod = {Game={PoseDecoration=function() end, PlayCry=function(species)
    assert(species == 128)
    cries = cries+1
end}}
local slots = 6
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(spec)
        assert(spec.zone == 682 and spec.decoration and not live[spec.id])
        if slots == 0 then return nil, "full" end
        slots = slots-1
        local actor = {sprite=spec.sprite}
        function actor:Pose(dir, x, height, z, animate)
            if self.sprite == 4225 then
                assert(dir == 2 and animate and height >= 0)
                assert(not self.x or self.x > x)
                assert(math.abs(z) < 128 and spec.z >= 34 and spec.z <= 36)
            else
                assert(self.sprite == 0x3701 and dir >= 0 and dir <= 3)
            end
            self.x = x
        end
        function actor:Despawn()
            live[spec.id] = nil
            slots = slots+1
        end
        live[spec.id] = actor
        return actor
    end,
}
dofile("mods/kanto/zones/fuchsia/safari_tauros.lua")
enter()
idle()
assert(not next(live))
p.x = 75
for capacity = 6, 2, -1 do
    slots = capacity
    enter()
    idle()
    if capacity >= 3 then
        local a, b, c = live["tauros-1"], live["tauros-2"], live["tauros-3"]
        assert(a.x < b.x and b.x < c.x and slots == 0)
        for tick = 1, 260 do
            idle()
            if not next(live) then break end
        end
        assert(a.x < -36*256 and b.x < -36*256 and c.x < -32*256)
    end
    idle()
    assert(not next(live) and slots == capacity and cries == math.min(7-capacity, 4))
end
print("Safari Zone herd, formation, cleanup and actor limits OK")
