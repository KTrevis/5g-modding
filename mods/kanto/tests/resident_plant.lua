local enter, idle, capacity, actors, attempts
local map = {
    onEnter=function(_, f) enter=f end,
    onIdle=function(_, f) idle=f end,
}
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone) assert(zone == 511) return map end,
}
Mod = {Game={PoseDecoration=function() end}}
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(s)
        attempts = attempts+1
        assert(s.zone == 511 and s.sprite == 4197 and s.decoration and s.z == 41)
        assert(s.id == "plant-voltorb-"..attempts)
        if attempts > capacity then return nil, "full" end
        local ball = {directions={}}
        function ball:Pose(dir, dx, dy, dz)
            assert(math.type(dx) == "integer" and math.type(dy) == "integer" and dz == 0)
            self.x, self.y = s.x*256+dx, dy
            self.directions[dir] = true
            assert(self.x >= 20*256 and self.x <= 28*256 and dy >= 0 and dy <= 144)
        end
        function ball:Despawn() actors[s.id] = nil end
        actors[s.id] = ball
        return ball
    end,
}
dofile("mods/kanto/zones/plant/resident_plant.lua")
for slots=0,2 do
    capacity, actors, attempts = slots, {}, 0
    enter()
    for tick=0,288 do
        idle()
        if slots < 2 then
            assert(not next(actors) and attempts == slots+1)
        else
            local a, b = actors["plant-voltorb-1"], actors["plant-voltorb-2"]
            assert(attempts == 2 and a.x+b.x == 48*256 and a.y == b.y)
            assert(b.x-a.x >= 200)
            local t = tick%144
            if t == 0 then assert(a.x == 20*256 and a.y == 0) end
            if t == 72 then assert(b.x-a.x == 200 and a.y == 0) end
            if t == 86 then assert(a.y == 144) end
            if t == 104 then assert(a.y == 46) end
        end
    end
end
for _, ball in pairs(actors) do
    for dir=0,3 do assert(ball.directions[dir]) end
end
print("Voltorb pair, two full loops, bounces and capacity OK")
