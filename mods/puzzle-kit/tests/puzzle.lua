-- No campaign, scene library, actor library or save system is loaded.
local kit = require("mods.puzzle-kit.puzzle")
local maps, busy, blocked, actions, destination = {}, false, {}, 0, nil
local function map(zone)
    if maps[zone] then return maps[zone] end
    local m = {steps={}, entries={}, prompts={}}
    function m:onStep(fn) table.insert(self.steps, fn) end
    function m:onEnter(fn) table.insert(self.entries, fn) end
    function m:onInteract(x, z, action, when) self.prompts[x] = {action=action, when=when, z=z} end
    function m:enter() for _, fn in ipairs(self.entries) do fn() end end
    function m:step(x, z) for _, fn in ipairs(self.steps) do fn({zone=zone, x=x, z=z}) end end
    maps[zone] = m
    return m
end
local field = {map=map, active=function() return busy end, run=function(name, fn)
    assert(not busy and name == "bridge")
    actions = actions + 1
    fn()
end}
Mod = {Game={
    SetTileBlocked=function(x, z, value) blocked[x] = value return true end,
    Warp=function(zone, x, z, dir) destination = {zone, x, z, dir} return true end,
}}
local p = kit.bind(field)
local state = {}
local circuit = p.switch(state, "power")
local forward, reverse = {}, {}
local function motion(log)
    return function(from, to) table.insert(log, {from, to}) end
end
local first = circuit.add(4, 2, 5, true, motion(forward), function() end)
circuit.add(4, 4, 5, false, motion(reverse))
circuit.add(5, 6, 8, true)
assert(circuit.nearest(4, 3, 5) == first and not circuit.nearest(9, 0, 0))
map(4):enter()
assert(blocked[2] and not blocked[4] and not blocked[6] and map(4).prompts[2].when())
assert(#forward == 0 and #reverse == 1 and reverse[1][2] == 1)
local doors = circuit.toggle(4)
assert(state.power and #doors == 2)
assert(kit.slide(doors, 2, function(frames, update)
    for t = 1, frames do
        assert(blocked[2] and not blocked[4])
        update(t, (t-1)/frames, t/frames)
    end
    return true
end))
assert(forward[1][1] == 0 and forward[2][2] == 1 and reverse[2][1] == 1 and reverse[3][2] == 0)
assert(not blocked[2] and blocked[4] and not map(4).prompts[2].when())
map(5):enter()
assert(blocked[6] == false)
assert(not package.loaded["mods.world-kit.world"], "non-travel puzzles must work without World Kit")
local accept = false
p.teleporter({name="bridge", zone=4, x=10, z=20, width=2, height=3,
    when=function() return state.power end}, {zone=8, x=0, z=9, dir=0},
    function(e) assert(e.zone == 4) return accept end)
map(4):step(9,20)
map(4):step(12,21)
map(4):step(11,23)
busy = true
map(4):step(11,22)
busy = false
assert(actions == 0)
map(4):step(10,20)
assert(actions == 1 and not destination)
accept = true
map(4):step(11,22)
assert(actions == 2 and table.concat(assert(destination),",") == "8,0,9,0")
circuit.toggle(4)
map(4):step(11,22)
assert(actions == 2)
assert(not pcall(p.area, {zone=4, x=0, z=3, width=0, name="bad"}, function() end))
assert(not pcall(p.teleporter, {name="bridge", zone=4, x=1, z=2}, {zone=65535, x=1, z=1}))
local group = kit.group(state, {"a","b"}, 2)
state.a = 2
group.resetIncomplete()
assert(not state.a and state.power == false)
state.a, state.b = 2, 2
group.resetIncomplete()
assert(group.solved())
local pos, allowed, reached, removed = {x=5,z=1}, false, false, false
field.player = {position=function() return pos end}
local source = {x=5, z=2}
local actor = {Inspect=function() return source end, Despawn=function() removed = true return true end}
field.walk = function(a, steps, timeout)
    assert(a == actor and #steps == 1 and timeout == 90)
    return true, nil, {x=reached and 7 or 6, z=2}
end
local push = {x=7,z=2,dx=1,dz=0,steps={{}},timeout=90,remove=true,allow=function() return allowed end}
local function denied(why)
    local ok, reason = p.push(actor, push)
    assert(not ok and reason == why and not removed)
end
denied("side")
pos.z = 2
denied("stale")
source.x = 6
denied("denied")
allowed = true
denied("blocked")
reached = true
assert(p.push(actor, push) and removed)
assert(not package.loaded["mods.scenario-kit.quest"] and not package.loaded["mods.cutscene-kit.cutscene"])
print("Puzzle Kit OK")
