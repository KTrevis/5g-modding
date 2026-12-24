local healSounds = 0
-- From the repository root, run lua mods/kanto/tests/silph.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, state, bag, actors = {}, {}, {}, {}, {}
local zone, saved, player = 481, "", {name = "Ash"}
local tick, interact, battle, expected
local heals, losses, wins, outcome = 0, 0, 0, 0
local function emit(event, data)
    for _, callback in ipairs(hooks[event] or {}) do callback(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function spawn(spec)
    assert(zone == spec.zone and not actors[spec.id])
    if spec.id:match("^silphDoor") then assert(spec.sprite == 181) end
    local actor = {object = 0x8000, x = spec.x, z = spec.z, dir = spec.dir, sprite = spec.sprite}
    function actor:Face(d) self.dir = d return true end
    for _, current in pairs(actors) do
        assert(actor.x ~= current.x or actor.z ~= current.z)
        actor.object = math.max(actor.object, current.object + 1)
    end
    actors[spec.id] = actor
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn() actors[spec.id] = nil return true end
    return actor
end
local levels = {26,28,29,25,28,29,29,33,28,33,26,29,33,29,25,28,26,29,29,29,26,29,28,28,28,28,33,29,25,32}
local sizes = {4,3,2,5,3,2,2,1,3,1,4,2,1,2,5,3,4,2,2,2,4,2,3,3,3,3,1,2,5,3}
local items = require("items")
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        Zone = function() return zone end, FieldReady = yes, HoldDirections = function() end,
        GetPlayer = function() return player end, GetInventory = function() return bag end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        GetNPC = function(id) return actors[id] end, SpawnNPC = spawn,
        PartyCount = function() return 1 end, ShowMessage = yes, ShowReward = yes,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        Whiteout = function() losses = losses + 1 return 0 end,
        PlaySound = function(seq)
            assert(seq == 2110 and heals > healSounds)
            healSounds = healSounds + 1
            return true
        end,
        HealParty = function() heals = heals + 1 return true end,
        StartTrainerDuel = function(row, name, class)
            assert(not battle and name ~= "")
            local sprite = actors["silphTrainer" .. expected].sprite
            assert(class == ({[109]=39, [112]=77, [73]=52, [54]=32})[sprite])
            local count = sizes[expected]
            assert(row == ({26,33,34,42,575})[count])
            for i = 0, count do
                local e = {trainer_id = row, index = i}
                emit("battle.trainer_mon", e)
                if i == count then assert(not e.species)
                else
                    assert(e.species and e.level == levels[expected] and e.ability and e.move1)
                end
            end
            battle = row
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {position = function() return nil end})
local Q = require("mods.scenario-kit.quest")
local fields = require("silph_fields")
fields.beatSilphBoss = "boolean"
Q.state {fields = fields}
local silph = require("silph")
Q.register()
local function finish()
    for _ = 1, 150 do
        tick()
        if battle then
            if outcome == 0 then wins = wins + 1 end
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if not Q.active() then return end
    end
    error("Unfinished scene " .. Q.active())
end
local function enter(id)
    zone, actors = id, {}
    emit("route.change", {zone = id})
    if entries[id] then assert(entries[id]() ~= false) end
    finish()
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter(zone)
end
local function talk(key)
    assert(interact {zone = zone, object_id = actors[key].object})
    finish()
end
local function step(x, z)
    player.position = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end

enter(481)
assert(interact {zone = 481, object_id = 0})
finish()
for _, tile in ipairs({{21,6}, {21,7}, {22,7}, {23,7}}) do
    assert(interact {zone = 481, x = tile[1], z = tile[2]})
    finish()
end
enter(482)
outcome, expected = 1, 1
step(22,18)
step(21,18)
assert(losses == 1 and not state.silphTrainer1)
outcome = 0
for i, floor in ipairs({2,2,2,2,3,3,4,4,4,5,5,5,5,6,6,6,7,7,7,7,8,8,8,9,9,9,10,10,11,11}) do
    enter(480 + floor)
    expected = i
    local id = "silphTrainer" .. i
    talk(id)
    assert(state[id] and wins == i)
    reload()
    talk(id)
    assert(wins == i)
end

enter(483)
talk("silphDoor4-1")
assert(not state.silphDoor4 and actors["silphDoor4-1"])
enter(485)
bag.full = true
talk("gotCardKey")
assert(not state.gotCardKey and actors.gotCardKey)
bag.full = false
talk("gotCardKey")
reload()
assert(state.gotCardKey and not actors.gotCardKey and bag[items.cardKey] == 1)
bag[items.cardKey] = nil
talk("silphDoor7-1")
assert(not state.silphDoor7)
bag[items.cardKey] = 1
for i, floor in ipairs({2,2,3,3,4,4,5,5,5,6,7,7,7,8,9,9,9,9,10,11}) do
    enter(480 + floor)
    local flag = "silphDoor" .. i
    local a,b = flag .. "-1", flag .. "-2"
    assert(actors[a] and not state[flag])
    talk(actors[b] and b or a)
    assert(state[flag] and not actors[a] and not actors[b])
    reload()
    assert(not actors[a] and not actors[b] and bag[items.cardKey] == 1)
end

local function take(zoneId, flag, item)
    enter(zoneId)
    bag.full = true
    talk(flag)
    assert(actors[flag] and not state[flag])
    bag.full = false
    talk(flag)
    reload()
    assert(state[flag] and not actors[flag] and bag[item] == 1)
end
local expectedItem = {25,27,29,78,items.tm09,46,items.cardKey,45,60,49,items.tm03,items.tm26,50,48}
for i, floor in ipairs({3,4,4,4,5,5,5,6,6,7,7,10,10,10}) do
    if i ~= 7 then take(480 + floor, "silphItem" .. i, expectedItem[i]) end
end
for _, tile in ipairs({{485,30,4,40},{489,14,15,24}}) do
    enter(tile[1])
    local event = {zone = zone, x = tile[2], z = tile[3]}
    bag.full = true
    assert(interact(event))
    finish()
    bag.full = false
    assert(interact(event))
    finish()
    reload()
    assert(not interact(event) and bag[tile[4]] == 1)
end
enter(482)
bag.full = true
talk("silphTechnician")
assert(not state.gotTM36)
bag.full = false
talk("silphTechnician")
reload()
talk("silphTechnician")
assert(state.gotTM36 and bag[items.tm36] == 1)
enter(489)
talk("silphMedic")
talk("silphMedic")
assert(heals == 2 and healSounds == 2)

enter(491)
silph.liberate()
assert(actors.silphTrainer29 and actors.silphTrainer30)
state.beatSilphBoss = true
silph.liberate()
assert(not actors.silphTrainer29 and not actors.silphTrainer30)
reload()
for floor = 2, 11 do
    enter(480 + floor)
    for id in pairs(actors) do
        assert(not id:match("^silphTrainer") and not id:match("^silphDoor"))
        if id:match("^silphStaff") then talk(id) end
    end
end
enter(489)
talk("silphMedic")
assert(heals == 2 and healSounds == 2)
print("Silph: 30 duels, 20 checkpoints, key, items, TM36, healing, liberation and reload OK")
