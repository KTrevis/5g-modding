-- Run from the repository root with lua mods/kanto/tests/plant_magnemite.lua.
local enter, idle
local map = {
    onEnter=function(_, f) enter=f end,
    onIdle=function(_, f) idle=f end,
}
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone) assert(zone == 511) return map end,
}
Mod = {Game={PoseDecoration=function() end}}
local attempts, live, capacity = 0, {}, 8
local loops = {240, 240, 212, 178, 206, 224, 264, 194}
local anchors = {{12,37}, {12,37}, {11,32}, {25,37}, {25,47}, {33,47}, {49,47}, {34,27}}
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(spec)
        attempts = attempts+1
        assert(spec.zone == 511 and spec.sprite == 4178 and spec.decoration)
        local index = tonumber(spec.id:match("^plant%-magnemite%-(%d+)$"))
        local anchor = anchors[index]
        assert(spec.x == anchor[1] and spec.z == anchor[2] and not live[spec.id])
        if capacity == 0 then return nil, "full" end
        capacity = capacity-1
        local actor = {directions={}}
        function actor:Pose(dir, dx, dy, dz, animate)
            assert(animate and dir >= 0 and dir <= 3)
            assert(math.type(dx) == "integer" and math.type(dz) == "integer")
            assert(math.type(dy) == "integer" and dy > 0)
            self.x, self.y, self.z = spec.x+dx/256, dy/256, spec.z+dz/256
            assert(math.abs(dx) <= 508 and dz >= -260 and dz <= 110)
            if not self.start then self.start = {self.x, self.y, self.z} end
            if self.x ~= self.start[1] and self.y ~= self.start[2] then self.moved = true end
            if index <= 2 and self.z < 36.5 and self.x >= 11.5 and self.x <= 13.5 then
                assert(self.y > 1.84)
            end
            self.directions[dir] = true
        end
        live[spec.id] = actor
        return actor
    end,
}
dofile("mods/kanto/zones/plant/plant_magnemite.lua")
enter()
idle()
local a, b = live["plant-magnemite-1"], live["plant-magnemite-2"]
assert(attempts == 8 and capacity == 0)
for frame = 1, 264 do
    idle()
    assert(math.abs(a.x+b.x-25) < .01)
    assert(math.abs(a.x-b.x) > 1 or math.abs(a.z-b.z) > 1)
    if frame == 60 then assert(a.z > 37 and a.y < 1 and b.y > 1.84) end
    for i, period in ipairs(loops) do
        if frame == period then
            local actor = live["plant-magnemite-"..i]
            assert(actor.moved and actor.x == actor.start[1])
            assert(actor.y == actor.start[2] and actor.z == actor.start[3])
        end
    end
end
for dir = 0, 3 do assert(a.directions[dir] and b.directions[dir]) end
for slots = 0, 7 do
    live, capacity, attempts = {}, slots, 0
    enter()
    idle()
    idle()
    assert(attempts == 8 and capacity == 0)
    for i = 1, 8 do assert((live["plant-magnemite-"..i] ~= nil) == (i <= slots)) end
end
print("Eight Power Plant patrols, clearance, loops and actor limits OK")
