-- Run with lua mods/kanto/tests/mansion.lua from the repository root.
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, actors, state, bag = {}, {}, {}, {}, {}
local zone, saved, pos = 735, "", {x = 0, z = 0}
local tick, interact, asking, answer = nil, nil, nil, 1
local warp, win, duels, faces = nil, false, 0, {}
local failure
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    if failure then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function spawn(spec)
    assert(zone == spec.zone and not actors[spec.id])
    local other = 0
    for _, a in pairs(actors) do
        assert(a.x ~= spec.x or a.z ~= spec.z)
        other = other + 1
    end
    local actor = {dir = spec.dir, object = 0x8000 + other, x = spec.x, z = spec.z}
    actors[spec.id] = actor
    function actor:Despawn() actors[spec.id] = nil return true end
    function actor:Face(d) self.dir = d table.insert(faces, d) return true end
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    return actor
end
local lines = {}
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        Zone = function() return zone end, FieldReady = yes, ShowMessage = function(line) lines[#lines + 1] = line return true end, ShowReward = yes, HoldDirections = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {position = {x = pos.x, z = pos.z}} end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        Ask = function() asking = true return 33 end,
        Warp = function(id, x, z) warp = {id, x, z} return true end,
    },
}
Mod.Quest = assert(loadfile("eidos/sdk/lua/quest.lua"))(function(_, talk, update)
    interact, tick = talk, update
end, {
    playerIdle = yes, position = function() return nil end,
})
local Q = Mod.Quest()
Q.state {fields = require("mansion_fields")}
package.loaded.pewter_npcs = function(_, _, _, party)
    duels = duels + 1
    assert(#party >= 1 and #party <= 3)
    return win
end
require("mansion")
Q.register()
local function finish()
    for _ = 1, 150 do
        tick()
        if asking then emit("confirm.done", {ticket = 33, answer = answer}) asking = nil end
        if not Q.active() then return end
    end
    error("Unfinished scene " .. Q.active())
end
local function step(x, z)
    pos = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end
local function enter(id)
    zone, actors = id, {}
    emit("route.change", {zone = id})
    if entries[id] then assert(entries[id]() ~= false) end
    step(0, 0)
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter(zone)
end
local function talk(id)
    assert(interact({zone = zone, object_id = actors[id].object}))
    finish()
end

local function tile(x, z)
    assert(interact {zone = zone, x = x, z = z})
    finish()
end
enter(735)
answer = 0
tile(11, 20)
assert(actors["mansionGate735-13-18"])
answer = 1
tile(11, 20)
assert(not actors["mansionGate735-13-18"])
reload()
assert(Q.data.mansionSwitch)
enter(736)
assert(actors["mansionGate736-15-14"] and not actors["mansionGate736-15-23"])
tile(12, 12)
assert(not actors["mansionGate736-15-14"] and actors["mansionGate736-15-23"])
tile(12, 9)
assert(lines[#lines]:find("Guyana"))
tile(8, 23)
assert(lines[#lines]:find("Pokémon Mew"))
enter(737)
tile(12, 10)
assert(lines[#lines]:find("gave birth"))
assert(actors["mansionGate737-11-18"])
tile(9, 16)
assert(not actors["mansionGate737-11-18"])
answer = 0
step(9, 23)
assert(not warp)
answer = 1
step(19, 23)
assert(warp[1] == 736 and warp[2] == 21 and warp[3] == 24)
step(12, 23)
assert(warp[1] == 735 and warp[2] == 23 and warp[3] == 19)
enter(735)
step(19, 24)
talk("mansionBolt")
assert(actors.mansionBolt)
step(21, 24)
talk("mansionBolt")
assert(not actors.mansionBolt)
enter(738)
assert(actors["mansionGate738-12-17"] and not actors["mansionGate738-18-22"])
tile(10, 15)
assert(not actors["mansionGate738-12-17"] and actors["mansionGate738-18-22"])
tile(15, 20)
tile(14, 25)
assert(lines[#lines]:find("violent impulses"))
failure = true
talk("gotSecretKey")
assert(actors.gotSecretKey and not bag[661])
failure = false
talk("gotSecretKey")
reload()
assert(bag[661] == 1 and Q.data.gotSecretKey and not actors.gotSecretKey)
-- A key already in the bag must not be duplicated, even if its flag is missing.
Q.data.gotSecretKey = nil
reload()
talk("gotSecretKey")
assert(bag[661] == 1 and Q.data.gotSecretKey and not actors.gotSecretKey)
enter(726)
assert(not Q.data.mansionSwitch and not Q.data.mansionLatch)
for i, m in ipairs({735,736,737,737,738,738}) do
    enter(m)
    local flag = "mansionTrainer" .. i
    local actor = actors[flag]
    step(actor.x - 1, actor.z)
    win = false
    talk(flag)
    assert(not Q.data[flag] and faces[#faces - 1] == 2 and faces[#faces] == 1)
    win = true
    talk(flag)
    talk(flag)
    assert(Q.data[flag] and duels == 2 * i)
end
for i, m in ipairs({735,735,736,737,737,738,738,738,738}) do
    enter(m)
    talk("mansionItem" .. i)
    reload()
    assert(not actors["mansionItem" .. i])
end
for _, p in ipairs({{735,6,24},{737,6,14},{738,6,12}}) do
    enter(p[1])
    tile(p[2], p[3])
    assert(not interact {zone = zone, x = p[2], z = p[3]})
end
assert(bag[50] == 2 and bag[81] == 1 and bag[29] == 1 and bag[341] == 1 and bag[349] == 1)
print("Mansion OK")
