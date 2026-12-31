package.path = "mods/kanto/?.lua;"..package.path
-- Run from the repository root with lua mods/kanto/tests/burrow.lua.
local enter, idle, p, live, cries, bonus, full
local map = {
    onEnter=function(_, f) enter=f end,
    onIdle=function(_, f) idle=f end,
}
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone) assert(zone == 641) return map end,
    player={position=function() return p end},
}
Mod = {Game={PoseDecoration=function() end, PlayCry=function(id) cries[#cries+1] = id end}}
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(s)
        assert(s.zone == 641 and s.decoration and not live[s.id])
        if full then return nil, "full" end
        local actor = {sprite=s.sprite}
        function actor:Pose(dir, x, y, z)
            assert(dir >= 0 and dir <= 3 and math.type(x) == "integer")
            assert(math.type(y) == "integer" and math.type(z) == "integer")
            self.height, self.x, self.z, self.dir = y, s.x+x/256, s.z+z/256, dir
        end
        function actor:Despawn() live[s.id] = nil end
        live[s.id] = actor
        return actor
    end,
}
local random = math.random
math.random = function(n) if n == 2 then return 1 end assert(n == 3) return bonus and 1 or 2 end
dofile("mods/kanto/zones/routes/burrow.lua")
local function begin(z, special)
    live, cries, bonus, p = {}, {}, special, {x=92,z=z}
    enter()
    idle()
    assert(not next(live))
end

local function step(dx, dz, pace)
    p.x, p.z = p.x+dx, p.z+dz
    for _ = 1, pace do idle() end
end

local function cleared()
    for _ = 1, 80 do
        if not next(live) then return end
        idle()
    end
    error("Expected empty trail, still active: "..next(live))
end

for _,direction in ipairs({1,-1}) do
    local pace = direction == 1 and 16 or 8
    begin(direction == 1 and 63 or 75, direction == -1)
    for count = 1, 8 do
        step(0, direction, pace)
        for i = 1, 3 do
            local actor = live["burrow-"..i]
            if count < i+2 then assert(not actor)
            else
                assert(actor and actor.sprite == (bonus and i == 3 and 4148 or 4147))
                assert((p.z-actor.z)*direction >= i+1)
                assert(actor.dir == (direction == 1 and 1 or 0))
            end
        end
    end
    assert(cries[1] == 50 and cries[2] == (bonus and 51 or nil))
    cleared()
end

begin(63, false)
for _ = 1, 5 do step(0, 1, 16) end
for _ = 1, 3 do step(1, 0, 16) end
assert(live["burrow-1"].dir == 3 and live["burrow-1"].x < p.x)
assert(live["burrow-3"].dir == 1)
step(-1, 0, 8)
cleared()
assert(#cries == 1)

full = true
begin(75, false)
for _ = 1, 8 do step(0, -1, 16) end
assert(not next(live) and #cries == 0)
math.random = random
print("Diglett follows turns, walking and running, retreats on stops and reversals, respects actor limits")
