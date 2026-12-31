package.path = "mods/kanto/?.lua;"..package.path
math.random = function(n) assert(n == 2) return 1 end
-- Run from the repository root with lua mods/kanto/tests/route1_flock.lua.
local enter, idle, z, cries, live = nil, nil, 255, 0, {}
local map = {
    onEnter=function(_, f) enter=f end,
    onIdle=function(_, f) idle=f end,
}
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone) assert(zone == 429) return map end,
    player={position=function() return {x=48,z=z} end},
}
Mod = {Game={PoseDecoration=function() end, PlayCry=function(species) assert(species == 16) cries=cries+1 end}}
local full
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(spec)
        assert(spec.decoration and spec.zone == 429 and not live[spec.id])
        if full and spec.sprite == 0x3700 then return nil, "full" end
        local actor = {}
        function actor:Pose(dir, x, y, depth)
            assert(dir >= 0 and dir <= 3 and math.type(y) == "integer")
            self.y, self.x, self.depth = y, x, depth
        end
        function actor:Despawn() live[spec.id] = nil end
        live[spec.id] = actor
        return actor
    end,
}
dofile("mods/kanto/systems/wildlife/ambient_pidgey.lua")(429, 48, 248, 3)
enter()
idle()
assert(cries == 0 and not live["pidgey-1"].y)
z = 251
idle()
assert(cries == 1 and live["pidgey-alert-1"].y > 0 and not live["pidgey-1"].y)
assert(not live["pidgey-alert-2"])
for tick = 1, 100 do
    idle()
    if tick == 10 then
        for i = 1, 3 do assert(live["pidgey-alert-"..i].y > 0) end
    elseif tick == 18 then
        assert(live["pidgey-1"].y == 0 and not live["pidgey-2"].y)
    end
    for i = 1, 3 do
        local body, wings = live["pidgey-"..i], live["wings-"..i]
        assert((body == nil) == (wings == nil))
        if wings and wings.y then assert(not live["pidgey-alert-"..i]) end
        if wings and wings.y then assert(body.y == wings.y and body.x == wings.x) end
    end
    if not next(live) then break end
end
assert(not next(live) and cries == 1)
full = true
enter()
idle()
assert(not next(live) and cries == 1)
print("Route 1 flock trigger, staggered flight and cleanup OK")
