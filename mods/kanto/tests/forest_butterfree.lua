package.path = "mods/kanto/?.lua;"..package.path
math.random = function(n) assert(n == 2) return 1 end
-- Run from the repository root with lua mods/kanto/tests/forest_butterfree.lua.
local enter, idle, p, cries, live = nil, nil, {x=10, z=22}, 0, {}
local map = {
    onEnter=function(_, f) enter=f end,
    onIdle=function(_, f) idle=f end,
}
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone) assert(zone == 442) return map end,
    player={position=function() return p end},
}
Mod = {Game={PoseDecoration=function() end, PlayCry=function(species)
    assert(species == 12)
    cries = cries+1
end}}
local full
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(spec)
        assert(spec.zone == 442 and spec.sprite == 4108 and spec.decoration)
        assert(not live[spec.id])
        if full then return nil, "full" end
        local actor = {}
        function actor:Pose(dir, x, height, z, animate)
            assert(animate and dir >= 0 and dir <= 3)
            assert(math.type(x) == "integer" and math.type(z) == "integer")
            assert(math.type(height) == "integer" and height > 0)
            self.dir, self.height = dir, height
        end
        function actor:Despawn() live[spec.id] = nil end
        live[spec.id] = actor
        return actor
    end,
}
dofile("mods/kanto/zones/forest/forest_butterfree.lua")
enter()
idle()
assert(not next(live))
p = {x=34,z=75}
idle()
local first, second, third = live["butterfree-1"], live["butterfree-2"], live["butterfree-3"]
local height = first.height
idle()
assert(first.height ~= height and cries == 0)
p.z = 73
for tick = 1, 240 do
    idle()
    if tick == 16 then assert(first.dir == 1 and second.dir == 3 and third.dir == 1) end
    if tick == 60 then assert(first.dir == 2 and second.dir == 3 and third.dir == 3) end
    if not next(live) then break end
end
idle()
assert(not next(live) and cries == 1)
full = true
enter()
idle()
assert(not next(live) and cries == 1)
print("Viridian Forest hovering, flight, cleanup and actor limit OK")
