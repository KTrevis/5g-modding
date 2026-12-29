-- The game has no pcall.
pcall = nil
-- Placed NPCs of the zones next to the player's are named to the engine.
local update, calls, zone = nil, {}, 1
Mod = {Field={OnActorUpdate=function(fn) update = fn end}, Game={
    Zone=function() return zone end,
    GetPlayer=function() return {position={x=100, z=100}} end,
    Actor=function(op, key, dir, flags, x, z)
        calls[#calls+1] = {op=op, key=key, dir=dir, flags=flags, x=x, z=z}
        if op == "next" then return 3 end
        return 0, 7, 0x8000, dir, x, 0, z
    end}}
local Patrol = require("mods.actors.patrol")
local open = true
local near = {id="near", zone=2, sprite=11, x=104, z=90, dir=2}
local roams = {id="roams", zone=2, sprite=12, x=96, z=120, behavior="wander", when=function() return open end}
for _, spec in ipairs({near, roams, near,
    {id="far", zone=2, sprite=13, x=140, z=100}, {id="below", zone=2, sprite=14, x=100, z=130},
    {id="here", zone=1, sprite=15, x=101, z=100}}) do Patrol.Watch(spec) end

local function named()
    calls = {}
    for _ = 1, 8 do update() end
    local list = {}
    for _, call in ipairs(calls) do
        assert(call.op == "guest" and call.flags & 0xffff == 2)
        list[#list+1] = (call.flags > 0xffff and "-" or "") .. call.key .. ":" .. call.dir .. ":" .. call.x .. "," .. call.z
    end
    return table.concat(list, " ")
end
assert(named() == "11:2:104,90 12:1:96,120")
open = false -- It leaves at once, and is no longer named.
assert(named() == "11:2:104,90 -12:1:96,120")
assert(named() == "11:2:104,90")

-- The engine keeps a placed actor in view, and the tile a roaming one reached.
zone, calls = 2, {}
assert(Patrol.SpawnNPC(near) and calls[1].op == "spawn" and calls[1].flags == 0x20000)
calls = {}
assert(Patrol.SpawnNPC(roams) and calls[1].flags == 0x60000)
calls = {}
assert(Patrol.SpawnNPC({id="scene", zone=2, sprite=11, x=1, z=1, nextZone=5}) and calls[1].flags == 6)
print("Actor guests: NPCs of the next zone named OK")
