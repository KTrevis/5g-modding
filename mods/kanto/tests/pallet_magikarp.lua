package.path = "mods/kanto/?.lua;"..package.path
math.random = function(n) assert(n == 2) return 1 end
-- Run from the repository root with lua mods/kanto/tests/pallet_magikarp.lua.
local enter, idle, p, cries, live = nil, nil, {x=46,z=268}, 0, {}
local map = {
    onEnter=function(_, f) enter=f end,
    onIdle=function(_, f) idle=f end,
}
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone) assert(zone == 428) return map end,
    player={position=function() return p end},
}
Mod = {Game={PoseDecoration=function() end, PlayCry=function(species)
    assert(species == 129)
    cries = cries+1
end}}
local full, sprays, heights = false, {}, {}
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(spec)
        assert(spec.zone == 428 and spec.z == 273 and spec.decoration and not live[spec.id])
        if full then return nil, "full" end
        local actor = {}
        if spec.sprite == 0x3702 then sprays[#sprays+1] = spec.x end
        function actor:Pose(dir, x, height, z, animate)
            assert(z == 0 and math.type(x) == "integer" and math.type(height) == "integer")
            local tile = spec.x+x/256
            assert(tile > 44 and tile < 47)
            if spec.sprite == 4226 then
                assert(dir == 3 and animate)
                heights[#heights+1] = height
            end
        end
        function actor:Despawn() live[spec.id] = nil end
        live[spec.id] = actor
        return actor
    end,
}
dofile("mods/kanto/systems/wildlife/ambient_magikarp.lua")(428, 44, 273, 47, 42, 269, 49, 274)
enter()
idle()
assert(not next(live))
p.z = 273
idle()
assert(not next(live))
p.z = 270
for tick = 1, 120 do
    idle()
    if #sprays == 2 and not next(live) then break end
end
idle()
assert(cries == 1 and not next(live))
assert(#sprays == 2 and sprays[1] == 44 and sprays[2] == 47)
assert(heights[1] < 0 and heights[#heights] < 0 and math.max(table.unpack(heights)) > 256)
full = true
enter()
idle()
assert(not next(live) and cries == 1)
print("Pallet Town Magikarp trigger, arc, splashes and cleanup OK")
