package.path = "mods/kanto/?.lua;"..package.path
math.random = function(n) assert(n == 2) return 1 end
-- Run from the repository root with lua mods/kanto/tests/lavender_gastly.lua.
local enter, idle, hour, capacity = nil, nil, 19, 2
local live = {}
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone)
        assert(zone == 496)
        return {
            onEnter=function(_, f) enter=f end,
            onIdle=function(_, f) idle=f end,
        }
    end,
}
Mod = {Game={PoseDecoration=function() end, ClockHour=function() return hour end}}
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(spec)
        assert(spec.zone == 496 and spec.sprite == 4189 and spec.decoration)
        assert(not live[spec.id])
        if capacity == 0 then return nil, "full" end
        capacity = capacity-1
        local ghost = {}
        function ghost:Pose(dir, x, height, z, animate)
            assert(animate and dir >= 0 and dir <= 3)
            assert(math.type(x) == "integer" and math.type(z) == "integer")
            assert(math.type(height) == "integer" and height > 0)
            self.x, self.z, self.height = x, z, height
        end
        function ghost:Despawn()
            live[spec.id] = nil
            capacity = capacity+1
        end
        live[spec.id] = ghost
        return ghost
    end,
}
dofile("mods/kanto/zones/lavender/lavender_gastly.lua")
enter()
idle()
assert(not next(live))
hour = 20
idle()
local first, second = live["lavender-gastly-1"], live["lavender-gastly-2"]
local x, z, height = first.x, second.z, second.height
hour = 0
idle()
assert(first.x ~= x and second.z ~= z and second.height ~= height)
hour = 4
idle()
assert(capacity == 0)
hour = 5
idle()
assert(not next(live) and capacity == 2)
for slots = 0, 1 do
    enter()
    capacity, hour = slots, 23
    idle()
    assert(capacity == 0 and (next(live) ~= nil) == (slots == 1))
    hour = 12
    idle()
    assert(not next(live) and capacity == slots)
end
print("Lavender Gastly movement, night boundaries and actor limits OK")
