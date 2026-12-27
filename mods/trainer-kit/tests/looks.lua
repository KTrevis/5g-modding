-- Turn trainers through their listed directions and only notice in the current one.
local vectors = {[0]={0,-1}, {0,1}, {-1,0}, {1,0}}
local player, scene, blocked, exploring = {x=0,z=0}, nil, false, false
local actor = {dir=1}
function actor:Inspect() return {x=10, z=10, dir=self.dir} end
function actor:Face(dir) self.dir = dir return true end
function actor:SightDistance(range, dir)
    assert(dir == self.dir)
    return not blocked and range or nil, "blocked"
end
function actor:ApproachPlayer(range, dir) self.approach = {range, dir} return true end
Mod = {Game={}, On=function() end}
package.loaded["mods.actors.patrol"] = {GetNPC=function() return actor end}
local Q = {data={}, active=function() return scene end, exploring=function() return exploring end,
    player={position=function() return player end}, map=function() end,
    run=function(id, fn) scene = id fn() scene = nil end}
package.loaded["mods.scenario-kit.quest"] = Q
local all = {0,1,2,3}
local Trainer = require("mods.trainer-kit.trainer")({looks={
    all={dirs=all,sight=2}, pair={dirs={1,3},sight=9}, spin={dirs={1,3,0,2},spin=true}}})
local function watch(id, sight)
    local m, count = {tracked={}}, {n=0}
    function m:onEnter(fn) self.enter = fn end
    function m:onStep(fn) self.step = fn end
    function m:onIdle(fn) self.idle = fn end
    function m.trackTrainer(...) m.tracked = {...} end
    Trainer.watch(m, id, 10, 10, 1, sight, function() count.n = count.n + 1 end)
    m.enter()
    return m, count
end
local function step(m, x, z, mode)
    player = {x=x, z=z, mode=mode or 0}
    m.step(player)
end

-- Every listed direction appears, after 32 to 128 ticks.
local m = watch("all", 4)
assert(m.tracked[4] == nil and m.tracked[5] == 2)
local seen, last, quiet = {}, actor.dir, 0
for _ = 1, 6000 do
    m.idle()
    quiet = quiet + 1
    if actor.dir ~= last then
        assert(quiet % 32 == 0)
        last, quiet = actor.dir, 0
        seen[last] = true
    end
end
for _, dir in ipairs(all) do assert(seen[dir], dir) end
m = watch("pair", 3)
actor.dir = 1
for _ = 1, 3000 do m.idle() assert(actor.dir == 1 or actor.dir == 3) end
m = watch("spin", 2)
for _, dir in ipairs{1,3,0,2,1} do
    for _ = 1, 48 do m.idle() end
    assert(actor.dir == dir)
end

-- A walking player can pass behind. The lane follows the live direction.
local fights
m, fights = watch("all", 4)
for dir = 0, 3 do
    actor.dir = dir
    for other = 0, 3 do
        for distance = 1, 3 do
            local before = fights.n
            step(m, 10 + vectors[other][1] * distance, 10 + vectors[other][2] * distance)
            assert(fights.n - before == (other == dir and distance <= 2 and 1 or 0))
        end
    end
end
assert(actor.approach[1] == 2)
actor.dir = 0
local before = fights.n
step(m, 11, 9)
blocked = true step(m, 10, 9) blocked = false
exploring = true step(m, 10, 9) exploring = false
assert(fights.n == before)

-- Turning reveals a player who waits in range.
step(m, 12, 10)
for _ = 1, 3000 do
    m.idle()
    if fights.n > before then break end
end
assert(fights.n == before + 1 and actor.dir == 3)

-- Running draws attention at once. Cycling and distant running do not.
m, fights = watch("all", 4)
actor.dir = 0
step(m, 8, 10, 2) m.idle()
step(m, 7, 10, 1) m.idle()
assert(actor.dir == 0 and fights.n == 0)
step(m, 8, 10, 1) m.idle()
assert(actor.dir == 2 and fights.n == 1)

-- Defeated trainers keep turning without another challenge.
Q.data.all, seen = true, {}
for _ = 1, 6000 do m.idle() seen[actor.dir] = true end
assert(seen[0] and seen[1] and seen[2] and seen[3] and fights.n == 1)
print("Trainer looks: directions, delays, live sight, running and defeat OK")
