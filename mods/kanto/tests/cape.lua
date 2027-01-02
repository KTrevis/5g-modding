-- From the repository root, run lua mods/kanto/tests/cape.lua
package.path = "mods/kanto/?.lua;" .. package.path
local channelClosed
local hooks, entries, state, actors, bag = {}, {}, {}, {}, {}
local zone, saved, pos, facing, messages = 458, "", {}, 0, {}
local tick, interact, battle, ask, answer, choices, failPod
local outcome, whiteouts, starts, rewards = 0, 0, {}, {}
local items = require("data.items")
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    assert(id)
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function move(dx, dz)
    return function(n) return {dx, dz, n} end
end
local function spawn(spec)
    if spec.id == "bridge-rocket" then assert(spec.sprite == 61) end
    assert(spec.zone == zone and not actors[spec.id])
    if failPod and spec.x == 5 then return nil, "busy" end
    local actor = {object = 0x8000, x = spec.x, z = spec.z, sprite = spec.sprite}
    for _, other in pairs(actors) do
        assert(other.x ~= spec.x or other.z ~= spec.z)
        actor.object = math.max(actor.object, other.object + 1)
    end
    actors[spec.id] = actor
    function actor:Play(steps)
        for _, step in ipairs(steps) do
            for _ = 1, step[3] do
                self.x, self.z = self.x + step[1], self.z + step[2]
                assert(self.x ~= pos.x or self.z ~= pos.z)
                assert(self.z ~= 7 or self.x < 5 or self.x > 7)
            end
        end
        self.state = "done"
        return true
    end
    function actor:Face(dir) self.dir = dir return true end
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn() actors[spec.id] = nil return true end
    return actor
end
local currentParty, focused, light
local sounds, transfers = {}, 0
Mod = {
    Session = state, DeferReload = function() end,
    Storage = { Load = function() return saved end, Store = function(s) saved = s return true end },
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        SetTileBlocked = function(x, z, closed)
            assert(zone == 458 and x == 171 and z == 64)
            channelClosed = closed
            return true
        end,
        Move = {left = move(-1,0), right = move(1,0), up = move(0,-1), down = move(0,1),
            sequence = function(steps) return steps end},
        Zone = function() return zone end, FieldReady = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash", position = {x = pos.x, z = pos.z}} end,
        GetPlayerFacing = function() return facing end,
        HoldDirections = function(dir)
            if dir then assert(dir == 1) pos.z = pos.z + 1 end
        end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        PlaySound = function(id) sounds[#sounds+1] = id end,
        FocusCamera = function(x, z, frames)
            if not focused then
                assert(x == 12 and z == 6 and frames == 24)
                transfers = transfers + 1
            elseif x == 5 then
                assert(z == 6 and frames == 48)
            else
                assert(x == 6 and z == 8 and frames == 24)
            end
            focused = true
            return true
        end,
        FollowPlayer = function() assert(focused) focused = false end,
        SetRadialLight = function(inner, outer, edge, data)
            if outer == 0 then
                assert(inner == 0 and data == "")
            else
                assert(inner >= 0 and outer == inner + 86 and #data == 257)
                assert(edge ~= 0 and data:byte(1) == 0)
            end
            light = data
        end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        PartyCount = function() return 1 end,
        ShowMessage = function(line) messages[#messages + 1] = line return true end,
        ShowReward = function(id) rewards[id] = (rewards[id] or 0) + 1 return true end,
        Ask = function() ask = true return 33 end,
        Choose = function(_, labels) assert(#labels == 5) return 7 end,
        TakeChoice = function(ticket) assert(ticket == 7) return table.remove(choices, 1) end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name, class)
            if name == "Grunt" then assert(class == 120) end
            local size = assert(({[26]=1,[33]=2,[34]=3,[42]=4})[row])
            assert(#currentParty == size + 1)
            for i = 1, size do
                local e = {trainer_id = row, index = i - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == currentParty[i+1] and e.level == currentParty[1])
                assert(e.ability and e.move1 and e.item == 0 and e.form == 0)
            end
            starts[#starts + 1], battle = name, row
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {playerIdle = yes, dexPage = function(id, t)
    assert(id == ({133,136,135,134})[5-#choices])
    return t == 16 and 1 or 0
end})
local Q = require("mods.scenario-kit.quest")
local fields = require("campaign.fields.cape_fields")
fields.beatCeruleanRival = "boolean"
Q.state {fields = fields}
require("zones.cerulean.cape")
Q.register()
local function finish()
    for _ = 1, 200 do
        tick()
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if ask then emit("confirm.done", {ticket = 33, answer = answer}) ask = nil end
        if not Q.active() then return end
    end
    error("Scene stalled: " .. tostring(Q.active()))
end
local function enter(id)
    local prev = zone
    zone, actors = id, {}
    emit("route.change", {zone = id, prev_zone = prev})
    assert(entries[id]() ~= false)
    finish()
    emit("player.step", {zone = zone, x = 0, z = 0})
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
local function pc(dir)
    pos, facing = {x = 6, z = 8}, dir
    assert(interact({zone = zone, x = 6, z = 7}) == (dir == 0))
    finish()
end

enter(458)
assert(channelClosed)
state.beatCeruleanRival, state.gotNugget = true, true
for i = 1, 5 do
    reload()
    assert(channelClosed)
    state["beatRoute24Trainer" .. i] = true
end
reload()
assert(channelClosed == false)
state.beatCeruleanRival = nil
reload()
assert(channelClosed)
state.beatCeruleanRival, state.gotNugget = true, nil
reload()
assert(channelClosed)
state.billStage = "returned"
reload()
assert(channelClosed == false)
emit("game.new")
enter(468)
step(166, 54)
assert(#starts == 0)
outcome, currentParty = 1, {10,10,13,11,14}
step(167, 54)
assert(whiteouts == 1 and not state.beatRoute24Trainer1)
outcome = 0
for i, team in ipairs({{10,10,13,11,14}, {12,16,43,69}, {14,27,23}, {16,32,29}, {18,56}, {14,19,23}}) do
    currentParty = team
    local id = "beatRoute24Trainer" .. i
    if i == 6 then step(162, 40) else step(168, actors[id].z) end
    assert(state[id])
    talk(id)
    assert(#starts == i + 1)
end
reload()
assert(state.beatRoute24Trainer1 and state.beatRoute24Trainer6)
bag.full = true
step(167, 38)
assert(not state.gotNugget and pos.z == 39 and #starts == 7)
bag.full, currentParty, outcome = false, {15,23,41}, 1
step(167, 39)
step(168, 38)
assert(whiteouts == 2 and starts[8] == "Grunt" and state.gotNugget and not state.beatBridgeRocket)
reload()
step(167, 38)
assert(#starts == 8)
pos, facing = {x = 169, z = 39}, 0
talk("bridge-rocket")
assert(whiteouts == 3 and starts[9] == "Grunt" and not state.beatBridgeRocket)
outcome = 0
talk("bridge-rocket")
assert(starts[10] == "Grunt" and state.beatBridgeRocket)
reload()
talk("bridge-rocket")
step(167, 38)
assert(#starts == 10 and bag[items.nugget] == 1 and rewards[items.nugget] == 1)
talk("gotTM45")
reload()
assert(not actors.gotTM45 and bag[items.tm45] == 1)

enter(469)
for i, team in ipairs({{15,19,21}, {17,79}, {14,19,23}, {15,32,29}, {14,23,27},
                      {13,43,16,43}, {15,66,74}, {13,74,74,66,74}, {17,95}}) do
    currentParty = team
    local id = "beatRoute25Trainer" .. i
    talk(id)
    assert(state[id] and #starts == 10 + i)
end
bag.full = true
talk("gotTM19")
assert(actors.gotTM19 and not state.gotTM19)
bag.full = false
talk("gotTM19")
reload()
assert(not actors.gotTM19 and bag[items.tm19] == 1 and state.beatRoute25Trainer9)

enter(470)
pc(0)
assert(not state.billStage and actors.bill.sprite == 4132)
answer, pos = 0, {x = 12, z = 7}
talk("bill")
assert(state.billStage == "machine" and not actors.bill and messages[#messages-1]:find("paws"))
reload()
assert(not actors.bill)
enter(469)
enter(470)
assert(actors.bill.sprite == 4132)
answer, pos = 1, {x = 12, z = 9}
talk("bill")
pc(2)
assert(state.billStage == "machine")
failPod = true
pc(0)
assert(not actors.bill and state.billStage == "machine")
assert(transfers == 1 and not focused and light == "")
failPod = false
pc(0)
assert(state.billStage == "human" and actors.bill.sprite == 12552 and actors.bill.x == 9 and actors.bill.z == 8)
pc(0)
assert(messages[#messages]:find("Bill is waiting"))
assert(transfers == 2 and not focused and light == "")
assert(table.concat(sounds,",") == "1366,1366,1372,1709,1721,1372,1709,1721,1365")
enter(469)
enter(470)
bag.full = true
talk("bill")
assert(not state.gotSSTicket and not bag[items.ssTicket])
reload()
bag.full = false
talk("bill")
talk("bill")
assert(state.gotSSTicket and bag[items.ssTicket] == 1 and rewards[items.ssTicket] == 1)
pc(0)
assert(messages[#messages]:find("signed off"))
enter(469)
reload()
enter(470)
assert(state.billStage == "returned" and actors.bill.x == 12)
choices = {1, 2, 3, 4, 5}
pc(0)
assert(#choices == 0 and messages[#messages]:find("Vaporeon"))
enter(468)
assert(not actors["bridge-rocket"])
emit("game.new")
enter(468)
currentParty = {15,23,41}
talk("bridge-rocket")
assert(state.beatBridgeRocket and state.gotNugget)
print("Nugget Bridge, Route 25 and Bill OK")
