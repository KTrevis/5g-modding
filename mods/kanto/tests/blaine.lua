-- From the repository root, run lua mods/kanto/tests/blaine.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, actors, state, starts, bag = {}, {}, {}, {}, {}, {}
local zone, saved, outcome, whiteouts, badge, awards = 739, "", 0, 0, 0, 0
local blocked = {}
local locked, warning
local tick, interact, battle, rejectBadge, answer, rewards, pos
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    assert(id == 365)
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function spawn(spec)
    assert(spec.zone == zone and not actors[spec.id])
    if spec.id == "blaine" then assert(spec.sprite == 12557) end
    local actor = {sprite = spec.sprite, object = 0x8000, x = spec.x, z = spec.z}
    for _, other in pairs(actors) do
        assert(other.x ~= spec.x or other.z ~= spec.z)
        actor.object = math.max(actor.object, other.object + 1)
    end
    actor.dir = spec.dir
    function actor:Face(dir) self.dir = dir return true end
    actors[spec.id] = actor
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn() actors[spec.id] = nil return true end
    return actor
end
local teams = {
    Avery = {{77,34},{4,34},{37,34},{58,34}}, Quinn = {{58,36},{37,36},{38,36}},
    Erik = {{37,36},{37,36},{38,36}}, Ramon = {{77,41}}, Derek = {{78,41}},
    Dusty = {{37,37},{58,37}}, Zac = {{58,37},{37,37}},
    Blaine = {{58,42},{77,40},{78,42},{59,47}},
}
rewards, pos = 0, {}
local items = require("data.items")
Mod = {
    Session = state, DeferReload = function() end,
    Storage = { Load = function() return saved end, Store = function(s) saved = s return true end },
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        Zone = function() return zone end, FieldReady = yes, HoldDirections = yes, SetPokedexRegions = yes,
        MoveProp = yes, PlaySound = yes,
        SetTileBlocked = function(x, z, value)
            if zone == 739 then assert(x==15) blocked[z]=value return true end
            assert(zone == 726 and x == 55 and z == 394)
            locked = value
            return true
        end,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash", position = pos} end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        Choose = function(_, choices)
            assert(choices[1] == "Yes" and choices[2] == "No")
            return 1
        end,
        TakeChoice = function() return answer end,
        PartyCount = function() return 1 end,
        ShowMessage = function(line)
            if zone == 726 then warning = line end
            if pos.x == 14 and pos.z == 3 then assert(actors.blaine.dir == 2) end
            return #line > 0
        end,
        ShowReward = function(id)
            if type(id) == "table" then assert(id.badge == 6) return true end

            assert(id == 365 and state.gotTM38 and badge == 1)
            rewards = rewards + 1
            return true
        end,
        BadgeHas = function(id) assert(id == 6) return badge end,
        BadgeSet = function(id)
            assert(id == 6 and badge == 0)
            if rejectBadge then return -1 end
            badge, awards = 1, awards + 1
            return 0
        end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name, class)
            assert(not battle and row == (name == "Blaine" and 131 or ({26,33,34,42})[#teams[name]]))
            starts[name] = (starts[name] or 0) + 1
            for index, mon in ipairs(teams[name]) do
                local e = {trainer_id = row, index = index - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == mon[1] and e.level == mon[2] and e.item == 0 and e.form == 0)
                assert(e.move1 and e.ability and (name ~= "Blaine" or class == 111))
            end
            battle = row
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {playerIdle = yes})
local Q = require("mods.scenario-kit.quest")
require("mods.kanto.tests.support.maps")(false)
Q.state {fields = require("campaign.fields.blaine_fields")}
require("zones.cinnabar.blaine")
Q.register()
local function finish()
    for _ = 1, 200 do
        tick()
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if not require("mods.scenario-kit.quest").active() then return end
    end
    error("Scene stalled")
end
local function enter()
    actors = {}
    emit("route.change", {zone = zone})
    assert(entries[zone]() ~= false)
    finish()
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter()
end
local function talk(id)
    assert(interact({zone = zone, object_id = actors[id].object}))
    finish()
end
local function step(x, z)
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end

zone = 726
emit("route.change", {zone = zone})
assert(entries[726]() and locked)
step(55, 396)
step(55, 395)
assert(not warning)
assert(interact({zone = zone, x = 55, z = 394}))
finish()
assert(warning:find("Gym is locked"))
bag[items.secretKey] = 1
assert(entries[726]() and not locked)
assert(not interact({zone = zone, x = 55, z = 394}))
assert(bag[items.secretKey] == 1)

local function quiz(i, terminal)
    assert(interact({zone=zone, x=terminal and 16 or 15, z=29-4*i}))
    finish()
end
zone = 739
enter()
talk("beatCinnabarTrainer0")
assert(state.beatCinnabarTrainer0 and blocked[25])
answer = 0
quiz(1,true)
assert(not starts.Quinn and blocked[25])
for i, correct in ipairs({1, 2, 2, 2, 1, 2}) do
    local gate, trainer = "cinnabarGate" .. i, "beatCinnabarTrainer" .. i
    outcome, answer = 1, 3 - correct
    quiz(i)
    assert(whiteouts == i and blocked[29-4*i] and not state[trainer])
    outcome, answer = 0, correct
    quiz(i)
    assert(state[gate] and not blocked[29-4*i] and not state[trainer])
    reload()
    assert(not blocked[29-4*i])
    talk(trainer)
    assert(state[trainer])
end
for name in pairs(teams) do if name ~= "Blaine" then assert(starts[name] == (name == "Avery" and 1 or 2)) end end
pos.x, pos.z, outcome = 14, 3, 4
talk("blaine")
assert(actors.blaine.dir == 1 and not state.beatBlaine and whiteouts == 7)
outcome, rejectBadge = 0, true
talk("blaine")
assert(state.beatBlaine and badge == 0 and not state.gotTM38)
reload()
rejectBadge, bag.full = false, true
talk("blaine")
assert(badge == 1 and awards == 1 and not state.gotTM38)
reload()
bag.full = false
talk("blaine")
reload()
talk("blaine")
assert(starts.Blaine == 2 and awards == 1 and rewards == 1 and bag[365] == 1 and state.gotTM38)
emit("game.new")
pos = {}
enter()
answer = 2
quiz(1,true)
assert(state.beatCinnabarTrainer1 and state.cinnabarGate1 and not blocked[25])
talk("beatCinnabarTrainer2")
assert(state.cinnabarGate2 and not blocked[21] and blocked[17])
print("Cinnabar Gym OK")
