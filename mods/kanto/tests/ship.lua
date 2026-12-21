-- Depuis la racine, lua mods/kanto/tests/ship.lua
package.path = "mods/kanto/?.lua;" .. package.path
local items = require("items")
local hooks, entries, actors, state, bag, blocked = {}, {}, {}, {}, {}, {}
local zone, pos, facing, saved = 545, {}, 1, ""
local tick, interact, battle, warp
local outcome, whiteouts, rewards, duels, messages = 0, 0, 0, 0, 0
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    assert(id == 420)
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function move(dx, dz)
    return function(n) assert(n > 0) return {dx * n, dz * n} end
end
local function spawn(spec)
    if spec.id == "ship-captain" then assert(spec.sprite == 119) end
    assert(spec.zone == zone and not actors[spec.id])
    local actor = {object = 0x8000, x = spec.x, z = spec.z, dir = spec.dir}
    actors[spec.id] = actor
    function actor:Play(steps)
        for _, step in ipairs(steps) do
            self.x, self.z = self.x + step[1], self.z + step[2]
            assert(self.x ~= pos.x or self.z ~= pos.z)
            assert(self.z >= 12 or self.x >= 32 and self.x <= 34)
        end
        return true
    end
    function actor:Face(dir) self.dir = dir return true end
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn() actors[spec.id] = nil return true end
    return actor
end
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(name, callback)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], callback)
    end,
    Game = {
        Move = {left = move(-1,0), right = move(1,0), down = move(0,1), sequence = function(s) return s end},
        Zone = function() return zone end, FieldReady = yes,
        HoldDirections = function(dir)
            if dir == nil then return end
            pos.x, pos.z = pos.x + ({[0]=0,0,-1,1})[dir], pos.z + ({[0]=-1,1,0,0})[dir]
        end,
        GetPlayerFacing = function() return facing end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash", position = pos} end,
        ShowMessage = function() messages = messages + 1 return true end,
        ShowReward = function(id)
            assert(id == 420 and state.gotHM01 and state.helpedCaptain)
            rewards = rewards + 1
            return true
        end,
        SetTileBlocked = function(x, z, closed)
            assert(zone == 650 and x == 32 and z == 14)
            blocked[x] = closed
            return true
        end,
        Warp = function(id, x, z, dir)
            assert(state.shipLeft and pos.x == 32 and pos.z == 1)
            assert(id == 545 and x == 138 and z == 297 and dir == 0)
            warp = id
            return true
        end,
        Choose = function() return 42 end, TakeChoice = function() return 2 end,
        PartyCount = function() return 1 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        StartTrainerDuel = function(row, name, class)
            assert(not battle and row == (name == "Blue" and 90 or 42) and name == (state.rivalName or "Blue") and class == 103)
            local rival = actors["ship-rival"]
            assert(rival.x == pos.x and rival.z == pos.z - 1 and rival.dir == 1)
            duels = duels + 1
            local starter = ({5, 8, 2})[state.starterChoice1g]
            for i, species in ipairs({17, 20, 64, starter}) do
                local e = {trainer_id = row, index = i - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == species and e.level == ({19, 16, 18, 20})[i])
            end
            battle = row
            return true
        end,
    },
}
Mod.Quest = assert(loadfile("eidos/sdk/lua/quest.lua"))(function(_, talk, update)
    interact, tick = talk, update
end, {playerIdle = yes})
local Q = Mod.Quest()
local fields = require("ship_fields")
fields.rivalName, fields.starterChoice1g = "string", "number"
Q.state{fields = fields}
require("ship")
Q.register()

local function finish()
    for _ = 1, 150 do
        tick()
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if not Q.active() then return end
    end
    error("Unfinished scene " .. Q.active())
end
local function enter(id, from)
    zone, actors = id, {}
    emit("route.change", {zone = id, prev_zone = from})
    if entries[id] then assert(entries[id]() ~= false) end
    finish()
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
local function step(x, z)
    pos = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end

for x = 137, 139 do
    enter(545)
    step(x, 296)
    step(x, 297)
    assert(pos.z == 296)
end
enter(650, 828)
assert(blocked[32])
enter(545, 650)
facing = 0
local count = messages
step(138, 298)
step(138, 297)
assert(messages == count and pos.z == 297)
facing = 1
bag[items.ssTicket] = 1
enter(650, 545)
assert(not blocked[32])
enter(545)
step(137, 296)
step(137, 297)
assert(pos.x == 138 and pos.z == 297 and bag[items.ssTicket] == 1)
facing = 0
local before = messages
step(138, 298)
step(138, 297)
assert(before == messages)
pos = {x = 32, z = 14}
enter(650, 651)
assert(not state.shipLeft and not warp)
for i = 1, 3 do
    local x = 31 + i
    state.starterChoice1g, state.rivalName, state.beatShipRival = i, i == 1 and "Rudy" or nil, nil
    outcome = 1
    enter(666)
    step(x, 10)
    step(x, 9)
    assert(not state.beatShipRival and whiteouts == i)
    outcome = 0
    enter(666)
    step(x, 10)
    step(x, 9)
    assert(state.beatShipRival and not actors["ship-rival"])
    reload()
    assert(not actors["ship-rival"] and duels == 2 * i)
end
state.beatShipRival, state.starterChoice1g = nil, nil
enter(666)
step(33, 10)
step(33, 9)
assert(state.starterChoice1g == 2 and state.beatShipRival)
pos = {x = 6, z = 6}
enter(673)
bag.full = true
talk("ship-captain")
assert(state.helpedCaptain and not state.gotHM01 and not bag[420])
reload()
assert(state.helpedCaptain)
bag.full = false
talk("ship-captain")
reload()
talk("ship-captain")
assert(state.gotHM01 and rewards == 1 and bag[420] == 1)
local walk, block, transfer = Q.player.walkTo, Mod.Game.SetTileBlocked, Mod.Game.Warp
local function depart()
    pos = {x = 32, z = 14}
    enter(650, 651)
end
Q.player.walkTo = function() return false end
depart()
assert(not state.shipLeft and not blocked[32] and not warp)
Q.player.walkTo = walk
Mod.Game.SetTileBlocked = function(x, z, closed)
    if closed then return false end
    return block(x, z, closed)
end
depart()
assert(not state.shipLeft and not blocked[32] and not warp)
Mod.Game.SetTileBlocked = block
Q.player.walkTo = function(self, x, z)
    if z == 1 then return false end
    return walk(self, x, z)
end
depart()
assert(state.shipLeft and blocked[32] and not warp and pos.z == 7)
Q.player.walkTo, state.shipLeft = walk, nil
local refusals = 0
Mod.Game.Warp = function() refusals = refusals + 1 return false end
depart()
assert(state.shipLeft and blocked[32] and not warp and refusals == 30 and pos.z == 1)
reload()
assert(state.shipLeft and blocked[32])
Mod.Game.Warp, state.shipLeft = transfer, nil
pos = {x = 32, z = 14}
enter(650, 651)
assert(warp == 545 and state.shipLeft and blocked[32])
enter(warp)
reload()
assert(state.shipLeft and bag[items.ssTicket] == 1)
facing = 1
step(139, 296)
step(139, 297)
assert(pos.z == 297)
enter(650, 545)
assert(blocked[32])
enter(650, 828)
assert(blocked[32])
print("Ship ticket, rival, captain and departure OK")
