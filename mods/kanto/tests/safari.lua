-- From the repository root, run lua mods/kanto/tests/safari.lua
package.path = "mods/kanto/?.lua;" .. package.path
local items = require("data.items")
local hooks, entries, actors, bag, rewards = {}, {}, {}, {}, {}
local zone, pos, money, saved, answer = 620, {}, 499, "", 1
local tick, interact, asking, warp, badge, move, storageFull, caught, blocked
local failures, found = 0, nil
local battle, captures = nil, 0
local choices, rolls, faces = {}, {}, {}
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
function bag:Remove(id)
    if self:Count(id) == 0 then return false end
    self[id] = self[id] - 1
    return true
end
local function spawn(spec)
    assert(spec.zone == zone and not actors[spec.id])
    local actor = {object = 0x8000, x = spec.x, z = spec.z, dir = spec.dir}
    for _, other in pairs(actors) do
        assert(other.x ~= spec.x or other.z ~= spec.z)
        actor.object = math.max(actor.object, other.object + 1)
    end
    actors[spec.id] = actor
    function actor:Play(steps)
        assert(spec.sprite == 206 and steps[1] == 1)
        self.z, self.state = self.z - 1, "done"
        return true
    end
    function actor:Face(dir)
        assert(spec.sprite ~= 206 and spec.sprite ~= 110)
        self.dir = dir
        table.insert(faces, dir)
        return true
    end
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn() actors[spec.id] = nil return true end
    return actor
end
local topics = {}
Mod = {
    Publish = function(topic, data) topics[topic] = data end,
    Published = function(topic) return topics[topic] and {{source="other", data=topics[topic]}} or {} end,
    Session = {}, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        ENCOUNTER_FISHING = 3, ENCOUNTER_SHAKING = 4,
        Move = {up = function(n) return n end, sequence = function(steps) return steps end},
        Zone = function() return zone end, FieldReady = function() return not battle end,
        GetInventory = function() return bag end,
        GetPlayer = function() return {position = pos} end,
        HoldDirections = function(dir)
            if dir then assert(dir == 1) pos.z = pos.z + 1 end
        end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        ShowMessage = yes,
        ShowReward = function(id) if type(id) == "table" then id = id.species end rewards[id] = (rewards[id] or 0) + 1 return true end,
        Ask = function() asking = true return 33 end,
        GetSpecies = function() return {hp=100, speed=40, catchRate=30} end,
        Warp = function(id, x, z, dir)
            if failures > 0 then failures = failures - 1 return false end
            if blocked then return false end
            if id == 680 then assert(x == 79 and z == 100 and dir == 0)
            else assert(id == 623 and x == 6 and z == 7 and dir == 1) end
            warp = id
            return true
        end,
        Money = function() return money end,
        MoneySet = function(n) money = n return 0 end,
        SetTileBlocked = function(x, z, value) assert(x == 6 and z == 3 and value) return true end,
        SpeciesLearns = function() return 0 end,
        BadgeHas = function(i) assert(i == 3) return badge end,
        StartFieldMoveCutIn = function(slot) assert(slot == 2) return true end,
        GetBox = function(index)
            if index > 1 then return nil end
            local slots = {}
            for i=1,30 do slots[i] = {} end
            return slots
        end,
        GetParty = function()
            if storageFull then return {{},{},{},{},{},{}} end
            return {{isEgg = 1, move1 = 70}, {isEgg = 0, move4 = move, Name = function() return "Rocky" end}} end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {
    playerIdle = yes,
    startBattle = function(id, level, profile, _, traits)
        found = traits
        assert(profile.markSeen and profile.commands[1].ball == 5)
        assert(not battle and profile.stockCount == 1)
        battle = {id, level}
        return 1
    end,
    attachBattle = function(profile)
        assert(profile.commands[2].icon == 155 and profile.commands[3].icon == 238)
        assert(battle and profile.stockCount == 1)
        return 1
    end,
    battleTurn = function(action, result)
        if not action then return choices[1] end
        local remaining, ball, escape = result.stock, result.ball, result.escape
        assert(table.remove(choices, 1) == action)
        assert(remaining == Mod.Session.safariBalls)
        assert(ball == (action == 1 and 5 or 0))
        local left = action == 4 or remaining == 0 and not result.caught
        assert(escape == (left and 1 or 0))
        if action == 2 or action == 3 then
            assert(result.state == action)
            return
        end
        if result.caught then
            assert(result.shakes == 3 and action == 1)
            caught = battle
            captures = captures+1
        end
        battle = nil
    end,
})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = require("campaign.fields.safari_fields")}
require("zones.fuchsia.safari")
Q.register()
local s = Q.data
local function finish()
    for _ = 1, 200 do
        tick()
        if asking then emit("confirm.done", {ticket = 33, answer = answer}) asking = nil end
        if not Q.active() then return end
    end
    error("Scene stalled: " .. tostring(Q.active()))
end
local function enter(id)
    local prev = zone
    zone, actors, warp = id, {}, nil
    pos = {x = 6, z = 4}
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
local function talk(id, x, z)
    pos = {x = x, z = z}
    faces = {}
    assert(interact({zone = zone, object_id = actors[id].object}))
    finish()
end
local function step(x, z)
    pos = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z, dir = 0})
    finish()
end

enter(623)
step(6,4)
assert(money == 499 and not warp and pos.z == 7)
money, answer = 500, 0
talk("safari-keeper", 6, 5)
assert(money == 500 and not warp and pos.z == 7)
answer, blocked = 1, true
talk("safari-keeper", 6, 5)
assert(money == 500 and not warp)
blocked = false
talk("safari-keeper", 6, 5)
assert(money == 0 and warp == 680 and s.safariSteps == 500 and s.safariBalls == 30)
enter(680)
step(79,99)
step(79,99)
assert(s.safariSteps == 499)
reload()
assert(s.safariSteps == 499 and s.safariBalls == 30)
answer, blocked = 0, true
enter(623)
assert(not warp and s.safariSteps == 499 and s.safariBalls == 30 and money == 0)
blocked = false
talk("safari-keeper", 6, 5)
assert(warp == 680 and s.safariSteps == 499 and money == 0)
enter(688)
bag.full = true
talk("safari-host", 7,7)
assert(not s.gotHM03 and faces[1] == 2 and faces[2] == 1)
bag.full = false
talk("safari-host", 7,7)
talk("safari-host", 7,7)
assert(s.gotHM03 and rewards[items.hm03] == 1 and not s.gotGoldTeeth)
answer = 1
enter(623)
assert(s.safariSteps == 0 and s.safariBalls == 0 and s.gotHM03)
money = 500
step(6,4)
assert(warp == 680 and s.safariSteps == 500 and s.safariBalls == 30)
enter(683)
bag.full = true
talk("gotGoldTeeth", 45,73)
assert(not s.gotGoldTeeth and actors.gotGoldTeeth)
bag.full = false
talk("gotGoldTeeth", 45,73)
reload()
assert(s.gotGoldTeeth and not actors.gotGoldTeeth and bag[items.goldTeeth] == 1)
s.safariSteps = 1
step(45,73)
assert(warp == 623 and s.safariBalls == 0 and s.safariSteps == 0 and s.gotGoldTeeth)
enter(622)
answer = 0
talk("warden", 7,7)
assert(not s.gaveGoldTeeth and faces[1] == 3 and faces[2] == 1)
answer, bag.full = 1, true
talk("warden", 7,7)
assert(s.gaveGoldTeeth and not s.gotHM04 and bag[items.goldTeeth] == 0)
reload()
bag.full = false
talk("warden", 7,7)
talk("warden", 7,7)
assert(s.gotHM04 and rewards[items.hm04] == 1)
for _, pair in ipairs({{0,70},{1,15},{1,70}}) do
    badge, move = table.unpack(pair)
    talk("warden-rock", 3,9)
    assert(actors["warden-rock"].z == (badge == 1 and move == 70 and 7 or 8))
end
talk("wardenCandy", 3,8)
reload()
assert(s.wardenCandy and not actors.wardenCandy and bag[50] == 1)

local random = math.random
math.random = function(n)
    local roll = assert(table.remove(rolls, 1))
    assert(roll >= 1 and roll <= n)
    return roll
end
for _, row in ipairs({{680,77,98,113,23},{681,116,66,123,28},{682,80,35,128,28},{683,32,89,115,28}}) do
    local id,x,z,species,level = table.unpack(row)
    enter(id)
    assert(hooks["encounter.wild"][1]({zone=id}) and not hooks["encounter.wild"][1]({zone=620}))
    s.safariSteps, s.safariBalls = 0, 0
    local refuse = hooks["encounter.wild"][1]
    assert(refuse({zone=id, method=3}))
    s.safariSteps, s.safariBalls = 50, 1
    assert(refuse({zone=id, method=0}))
    -- Rustling grass opens the same Safari battle and refuses the native one.
    rolls, choices, caught = {128,128,1,1}, {1}, nil
    assert(refuse({zone=id, method=4, species=113, level=26}))
    finish()
    assert(caught[1] == 113 and caught[2] == 26 and s.safariBalls == 0)
    enter(id)
    s.safariSteps, s.safariBalls, warp = 50, 1, nil
    local cast = {zone=id, method=3, species=147, level=15}
    -- A native fishing event already owns the field when the roll arrives.
    battle, rolls, choices = {147,15}, {128,128}, {}
    assert(not refuse(cast) and Q.active() == "attached-battle")
    tick()
    battle = nil -- missed the bite
    finish()
    assert(s.safariBalls == 1 and s.safariSteps == 50 and not warp)
    battle, rolls, choices = {147,15}, {128,128,1,1}, {1}
    assert(not refuse(cast))
    finish()
    assert(caught[1] == 147 and caught[2] == 15 and warp == 623)
    assert(s.safariBalls == 0 and s.safariSteps == 0)
    enter(id)
    s.safariSteps, s.safariBalls = 50, 1
    rolls, choices = {1,100,128,128,4,256,5,256}, {2,3,4}
    step(x,z)
    assert(not actors["safari-wild"] and s.safariBalls == 1 and not warp)
    rolls, choices = {1,100,128,128,1,1}, {1}
    step(x+1,z)
    assert(caught[1] == species and caught[2] == level and warp == 623)
    assert(not actors["safari-wild"] and s.safariBalls == 0 and s.safariSteps == 0)
end
-- A NavDex search halves grass odds and keeps the targeted Safari battle.
enter(681)
assert(topics.wild:find("681 grass 123 0 28 28 1", 1, true) and not found)
s.safariSteps, s.safariBalls = 50, 1
topics["navdex.search"], rolls = "681", {512}
assert(hooks["encounter.wild"][1]({zone=681, method=4, species=113, level=26}))
assert(not battle and s.safariBalls==1)
step(116,66)
assert(#rolls == 0 and not battle)
-- The target wins on its tile, without a random roll.
topics["navdex.spot"], rolls = "681 116 66", {1}
step(116,66)
assert(#rolls == 1 and not battle)
topics["navdex.spot"] = nil
topics["navdex.search"], topics["navdex.battle"] = nil, "9 681 123 28 0 3 0 1 2 3 4 5 31"
rolls, choices = {128,128,1,1}, {1}
finish()
tick()
finish()
assert(caught[1] == 123 and caught[2] == 28 and found.ability == 3 and warp == 623)
assert(s.safariBalls == 0)
topics["navdex.battle"] = nil
enter(680)
s.safariSteps, s.safariBalls = 3, 1
rolls, choices, caught = {1,100,128,128,151}, {1}, nil
step(77,98)
assert(not caught and warp == 623 and s.safariBalls == 0 and s.safariSteps == 0)
enter(680)
s.safariSteps, s.safariBalls = 3, 1
rolls, storageFull = {1,100}, true
assert(hooks["encounter.wild"][1]({zone=680, method=3, species=147, level=15}))
finish()
step(77,98)
assert(not caught and not warp and s.safariBalls == 1 and not battle)
storageFull = false
-- A failed exit cannot grant free exploration or allow the reward twice.
s.safariSteps, s.safariBalls = 1, 30
enter(680)
blocked = true
step(79,99)
assert(not warp and s.safariSteps == 0 and s.safariBalls == 30)
assert(not interact({zone=680, object_id=actors.safariNugget.object}))
step(77,98)
assert(not warp and not s.safariNugget)
reload()
assert(not warp and not actors.safariNugget)
s.gotHM03 = nil
enter(688)
assert(not actors["safari-host"])
blocked = false
step(7,7)
assert(warp == 623 and s.safariBalls == 0)
s.safariSteps, s.safariBalls = 5, 1
enter(680)
rolls, choices = {1,100,128,128,1,1}, {1}
blocked = true
local before = captures
step(77,98)
assert(not warp and s.safariBalls == 0 and s.safariSteps == 4 and captures == before + 1)
blocked = false
reload()
assert(warp == 623 and s.safariSteps == 0 and captures == before + 1)
s.safariSteps, s.safariBalls = 1, 30
enter(680)
failures = 2
step(79,99)
assert(warp == 623 and s.safariBalls == 0)
math.random = random
print("Safari: tickets, exits, steps, capture, items, facing and Strength OK")
