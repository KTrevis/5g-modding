-- Walk rounds and wander, turn back when blocked, and return after a battle.
local vectors = {[0]={0,-1}, {0,1}, {-1,0}, {1,0}}
local player, scene = {x=0,z=0}, nil
local actor = {x=10, z=10, dir=1}
local function at(x, z) return x .. "," .. z end
function actor:Inspect() return {x=self.x, z=self.z, dir=self.dir, state=self.state, moving=self.moving} end
function actor:Face(dir) self.dir = dir return true end
function actor:SightDistance(range) return range end
function actor:Play(plan) self.next, self.state = plan[1], "playing" return true end
-- The engine finishes a step a few ticks later, or refuses an occupied tile.
function actor:settle()
    if not self.next then return end
    local v = vectors[self.next]
    local x, z = self.x + v[1], self.z + v[2]
    self.dir, self.next, self.state = self.next, nil, "blocked"
    if x ~= player.x or z ~= player.z then self.x, self.z, self.state = x, z, "done" end
end
function actor:ApproachPlayer(_, dir)
    self.x, self.z = player.x - vectors[dir][1], player.z - vectors[dir][2]
    return true
end
Mod = {Game={}, On=function() end}
local function move(dir) return function() return dir end end
package.loaded["mods.actors.patrol"] = {GetNPC=function() return actor end,
    Move={up=move(0), down=move(1), left=move(2), right=move(3), sequence=function(steps) return steps end}}
local Q = {data={}, active=function() return scene end, map=function() end,
    player={position=function() return player end},
    run=function(id, fn) scene = id fn() scene = nil end}
package.loaded["mods.scenario-kit.quest"] = Q
local Trainer = require("mods.trainer-kit.trainer")({looks={
    round={walk="R3 D2 L3 U2"}, line={walk="D3 U3"}, field={area={".o.","oHo"}}}})
local fights = 0
local function watch(id, sight)
    local m = {}
    function m:onEnter(fn) self.enter = fn end
    function m:onStep(fn) self.step = fn end
    function m:onIdle(fn) self.idle = fn end
    Trainer.watch(m, id, 10, 10, 1, sight, function() fights = fights + 1 end)
    actor.x, actor.z, actor.state, actor.next = 10, 10, nil, nil
    m.enter()
    return m
end
local function run(m, ticks)
    local seen, order = {}, {}
    for i = 1, ticks do
        m.idle()
        if i % 16 == 0 then actor:settle() end
        local key = at(actor.x, actor.z)
        if order[#order] ~= key then order[#order+1] = key end
        seen[key] = true
    end
    return seen, order
end

local m = watch("round", 0)
local seen, order = run(m, 1200)
assert(table.concat(order, " ", 1, 11) == "10,10 11,10 12,10 13,10 13,11 13,12 12,12 11,12 10,12 10,11 10,10")
assert(seen["13,12"] and not seen["14,10"] and not seen["11,11"])

-- A player in the way sends the trainer back along the same line.
m = watch("line", 0)
player = {x=10, z=12}
seen, order = run(m, 800)
assert(seen["10,11"] and not seen["10,12"] and order[3] == "10,10")
player = {x=0, z=0}
assert(run(m, 800)["10,13"])

-- Wandering stays inside the drawing.
m = watch("field", 0)
seen = run(m, 20000)
for key in pairs(seen) do assert(key == "10,10" or key == "9,10" or key == "11,10" or key == "10,9", key) end
assert(seen["9,10"] and seen["11,10"] and seen["10,9"])

-- Spot the player along the walk, then go back and resume the round.
m = watch("line", 3)
player = {x=10, z=16}
for _ = 1, 2000 do
    run(m, 1)
    actor:settle()
    if fights > 0 then break end
end
assert(fights == 1 and actor.x == 10 and actor.z == 15)
Q.data.line, player = true, {x=0, z=0}
run(m, 400)
seen = run(m, 1200)
assert(seen["10,10"] and seen["10,13"] and not seen["10,14"] and fights == 1)

-- Coming back to a map where the trainer stopped mid-round keeps the same line.
m = watch("round", 0)
run(m, 300)
actor.x, actor.z, actor.state, actor.next = 13, 11, nil, nil
m.enter()
seen = run(m, 1500)
assert(seen["10,10"] and seen["10,12"] and not seen["13,13"] and not seen["14,11"])
actor.x, actor.z, actor.state, actor.next = 10, 14, nil, nil
m.enter()
seen = run(m, 1500)
assert(seen["10,13"] and seen["13,12"] and not seen["10,15"])
print("Trainer walks: rounds, wandering, blocked way, sight and return OK")
