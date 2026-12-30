local World = require("mods.world-kit.world")
local calls, receipts, attempts, route = {}, 0, 0
local nextResult = "unavailable"
Mod = {
    Game = {Warp = function(...)
        calls[#calls+1] = {...}
        return nextResult == nil, nextResult
    end},
    On = function(name, fn) assert(name == "route.change") route = fn end,
}

local function retry(action, ...)
    for i=1,3 do
        attempts = attempts+1
        local ok, reason = action(...)
        if ok or reason == "destination" or i == 3 then return ok, reason end
    end
end
local dest = {zone=8, x=25, z=17, dir=0, y=-2, retry=retry, accepted=function() receipts=receipts+1 end}
local go = World.warp(dest)
dest.zone = 9
local ok, why = go()
assert(not ok and why == "unavailable" and attempts == 3 and receipts == 0)
nextResult = "destination"
ok, why = go()
assert(not ok and why == "destination" and attempts == 4 and receipts == 0)
nextResult = nil
assert(go() and attempts == 5 and receipts == 1)
assert(table.concat(calls[5], ",") == "8,25,17,0,-2")
assert(go(3) and calls[6][4] == 3 and receipts == 2)
for _, invalid in ipairs({
    {zone=65535,x=0,z=0}, {zone=1,x=-1,z=1}, {zone=1,x=2,z=32768},
    {zone=1,x=2,z=3,y=32768}, {zone=1,x=2,z=3,dir=4},
}) do assert(not pcall(World.warp, invalid)) end

local arrived, enter = 0
local field = {map=function(zone)
    assert(zone == 8)
    return {onEnter=function(_, fn) enter=fn end}
end}
World.connection(field, 3, 8, function(previous) assert(previous == 3) arrived=arrived+1 end)
enter(nil)
enter(4)
enter(3)
assert(arrived == 1)
local resets = 0
local inside = World.group({3,8}, function() resets=resets+1 end)
assert(inside(3) and not inside(4) and not inside(nil))
route{zone=8}
route{zone=4}
assert(resets == 1)
assert(not pcall(World.group, {3,3}))
local prompt = 0
local gate = {zone=9,x=4,z=6}
local cross = World.passage(gate, 0, -1, function() prompt=prompt+1 end)
assert(not cross(nil) and not cross({x=4,z=7}) and prompt == 0)
nextResult = "unavailable"
local handled, moved, reason = cross({x=4,z=5,dir=2})
assert(handled and not moved and reason == nextResult and prompt == 1)
assert(table.concat(calls[#calls], ",") == "9,4,7,2")
assert(not pcall(World.passage, gate, 1, 1))

local placed, live, state = {}, {}, {}
local permitted, opened = false, 0
World.door({
    zone=5, x=3, z=7, sprite=12, width=2, vertical=true, state=state, key="lock", id="gate",
    allow=function() return permitted end,
    opened=function() assert(state.lock and not next(live)) opened=opened+1 end,
}, function(spec)
    placed[spec.id]=spec
    live[spec.id]={Despawn=function() live[spec.id]=nil end}
end, function(id) return live[id] end)
local first, second = placed["gate-1"], placed["gate-2"]
assert(first.x == 3 and first.z == 7 and second.x == 3 and second.z == 8)
first.talk()
assert(first.when() and second.when() and not state.lock and opened == 0)
permitted = true
second.talk()
first.talk()
assert(not first.when() and not second.when() and opened == 1)
state.lock = nil
assert(first.when() and second.when())

local blocked, attempts, closed = {}, 0, true
Mod.Game.SetTileBlocked = function(x,z,value)
    attempts = attempts + 1
    if attempts==2 then return false end
    blocked[x..","..z]=value
    return true
end
local apply = World.line(4,5,3,true,function() return closed end)
assert(not apply() and blocked["4,5"] and blocked["4,7"]==nil)
assert(apply() and blocked["4,7"])
closed=false
assert(apply() and blocked["4,6"]==false)
assert(World.block(3,5,true,retry) and blocked["3,5"])
assert(not pcall(World.line,32767,1,2,false,function() return true end))
