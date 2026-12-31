package.path = "mods/kanto/?.lua;"..package.path
math.random = function(n) assert(n == 2) return 1 end
-- Run from the repository root with lua mods/kanto/tests/vermilion_krabby.lua.
local enter, idle, p, cries, live = nil, nil, {x=139,z=269}, 0, {}
local map = {
    onEnter=function(_, f) enter=f end,
    onIdle=function(_, f) idle=f end,
}
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone) assert(zone == 545) return map end,
    player={position=function() return p end},
}
Mod = {Game={PoseDecoration=function() end, PlayCry=function(species)
    assert(species == 98)
    cries = cries+1
end}}
local full, sprays = false, 0
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(spec)
        assert(spec.zone == 545 and spec.z == 271 and spec.decoration and not live[spec.id])
        if full then return nil, "full" end
        local actor = {x=spec.x}
        if spec.sprite == 0x3702 then sprays = sprays+1 end
        function actor:Pose(dir, x, height, z, animate)
            assert(math.type(x) == "integer" and math.type(height) == "integer")
            local tile = spec.x+x/256
            if spec.sprite == 4195 then
                assert(dir == 3 and tile <= self.x and math.abs(z) < 128)
                if height < 0 then assert(tile < 129) end
                self.x = tile
            else
                assert(tile < 129 and height < 0)
            end
        end
        function actor:Despawn() live[spec.id] = nil end
        live[spec.id] = actor
        return actor
    end,
}
dofile("mods/kanto/zones/vermilion/vermilion_krabby.lua")
enter()
idle()
local first, second = live["krabby-1"], live["krabby-2"]
assert(first and second and cries == 0)
p.x = 135
for tick = 1, 180 do
    idle()
    if tick == 16 then assert(first.x < 132 and second.x == 134) end
    if tick == 60 then assert(first.x < second.x and second.x < 134) end
    if not next(live) then break end
end
idle()
assert(not next(live) and cries == 1 and sprays == 2)
full = true
enter()
idle()
assert(not next(live) and cries == 1)
print("Vermilion Krabby trigger, sideways movement, splashes and cleanup OK")
