package.path = "mods/kanto/?.lua;"..package.path
math.random = function(n) assert(n == 2) return 1 end
-- Run from the repository root with lua mods/kanto/tests/ambient_tentacool.lua.
local maps, p, full, active, facing = {}, nil, false, 524, 2
local live, events = {}, {}
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone)
        local m = {}
        maps[zone] = m
        function m:onEnter(f) self.enter=f end
        function m:onIdle(f) self.idle=f end
        return m
    end,
    player={position=function() return p end},
}
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(spec)
        assert(spec.zone == active and spec.decoration and not live[spec.id])
        if active == 524 then
            assert(spec.x >= 271 and spec.x <= 273 and spec.z >= 253 and spec.z <= 255)
        end
        if full then return nil, "full" end
        local actor = {sprite=spec.sprite, poses={}}
        function actor:Pose(dir, x, y, z, animate)
            assert(math.type(x) == "integer" and math.type(y) == "integer" and z == 0)
            if self.sprite == 4169 then
                assert(dir == facing and animate and y < 0)
            else
                assert(self.sprite == 0x3702 and dir >= 1 and dir <= 3)
            end
            self.poses[#self.poses+1] = y
        end
        function actor:Despawn()
            assert(live[spec.id] == self)
            live[spec.id] = nil
        end
        live[spec.id] = actor
        events[#events+1] = actor
        return actor
    end,
}
Mod = {Game={}}
dofile("mods/kanto/systems/wildlife/ambient_tentacool.lua")
assert(not next(maps))
Mod.Game.PoseDecoration = function() end
dofile("mods/kanto/systems/wildlife/ambient_tentacool.lua")
local enter, idle = maps[524].enter, maps[524].idle
enter()
idle()
p = {x=269,z=251}
idle()
p = {x=271,z=253}
idle()
assert(#events == 0)
p.x = 269
idle()
assert(#events == 1)
p.z = 251
for i=1,200 do
    idle()
    if #events == 6 and not next(live) then break end
end
assert(#events == 6 and not next(live))
for i=1,3 do
    local poses = events[i].poses
    assert(events[i].sprite == 4169 and events[i+3].sprite == 0x3702)
    assert(poses[1] < poses[40] and poses[#poses] < poses[40])
end
p.z = 253
idle()
assert(#events == 6)
enter()
full = true
idle()
assert(not next(live))
enter()
full = false
idle()
assert(#events == 7)

for _, site in ipairs({
    {527,280,324,2,2}, {740,94,391,3,3}, {545,125,279,3,2},
    {726,53,412,2,3}, {813,13,45,3,2},
}) do
    active, facing = site[1], site[4]
    live, events = {}, {}
    local m = maps[active]
    m.enter()
    m.idle()
    assert(#events == 0)
    p = {x=site[2], z=site[3]}
    for _ = 1, 200 do m.idle() end
    assert(not next(live) and #events == 2*site[5])
    for i=1,site[5] do
        assert(events[i].sprite == 4169 and events[i+site[5]].sprite == 0x3702)
    end
end
print("Six Tentacool schools, dives, ripples, cleanup and re-entry OK")
