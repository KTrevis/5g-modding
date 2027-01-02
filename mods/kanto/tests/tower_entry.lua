-- From the repository root, run lua mods/kanto/tests/tower_entry.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, actors, state = {}, {}, {}, {}
local zone, pos, facing, saved = 502, {}, 1, ""
local tick, interact, battle
local outcome, whiteouts, duels, messages = 0, 0, 0, 0
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
local music = 1018
local function spawn(spec)
    assert(spec.zone == zone and not actors[spec.id])
    local actor = {object = 0x8000 + #actors, x = spec.x, z = spec.z, dir = spec.dir}
    actors[spec.id] = actor
    actors[#actors + 1] = actor
    function actor:Play(steps)
        if spec.id == "tower-red" then
            assert(music == 2157 and not state.redTowerMemorial)
            assert(#steps == 1 and steps[1][3] == 1 and steps[1][2] == 0)
            self.x = self.x + steps[1][1]
            assert((self.x == 13 or self.x == 14) and self.z == 11)
            assert(self.x ~= pos.x or self.z ~= pos.z)
            self.state = "done"
            return true
        end
        assert(spec.sprite == 12548 and state.beatTowerRival)
        for _, vector in ipairs(steps) do
            for _ = 1, vector[3] do
                self.x, self.z = self.x + vector[1], self.z + vector[2]
                assert(self.x ~= pos.x or self.z ~= pos.z)
                assert(self.x >= 19 and self.z <= 11 or self.x == 22 and self.z == 12)
            end
        end
        assert(self.x == 22 and self.z == 12)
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
        FieldMusic = function() return music == "HGSS:SEQ_1088" and 2253 or music end,
        ChangeMusic = function(id) music = id return true end,
        Move = {left = function(n) return {-1,0,n} end, right = function(n) return {1,0,n} end, down = function(n) return {0,1,n} end,
            sequence = function(s) return s end},
        Zone = function() return zone end, FieldReady = yes,
        HoldDirections = function(dir)
            if dir == 1 and pos.x == 20 and pos.z < 9 then pos.z = pos.z + 1 end
            facing = dir or facing
        end,
        GetPlayerFacing = function() return facing end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        GetInventory = function() return {} end,
        GetPlayer = function() return {name = "Ash", position = pos} end,
        ShowMessage = function() messages = messages + 1 return true end,
        Choose = function() return 42 end, TakeChoice = function() return 2 end,
        PartyCount = function() return 1 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        StartTrainerDuel = function(row, name, class, theme)
            if class == 117 then assert(theme == 2284, "Blue needs the HGSS battle theme") end
            assert(music == (class == 117 and "HGSS:SEQ_1088" or 1018))
            assert(not battle and row == (name == "Blue" and 91 or 575))
            assert(name == (state.rivalName or "Blue") and class == 117)
            local rival = actors["tower-rival"]
            assert(pos.z == 9 or pos.z == 10)
            assert(rival.dir == (pos.x == 20 and 3 or 1) and facing == rival.dir - 1)
            duels = duels + 1
            local teams = {{17,102,130,64,5}, {17,58,102,64,8}, {17,130,58,64,2}}
            for i, species in ipairs(teams[state.starterChoice1g]) do
                local e = {trainer_id = row, index = i - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == species and e.level == ({25,23,22,20,25})[i])
                assert(e.ability and e.move1)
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
local fields = require("campaign.fields.rivals_fields")
fields.starterChoice1g, fields.rescuedFuji = "number", "boolean"
Q.state{fields = fields}
require("zones.lavender.tower_entry")
Q.register()

local function finish()
    for _ = 1, 150 do
        tick()
        if battle then
            emit("battle.end", {trainer_id = {battle}, outcome = outcome})
            battle = nil
        end
        if not Q.active() then assert(music == 1018) return end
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

enter(502)
for _, who in ipairs({"host", "woman", "man", "girl", "channeler"}) do talk("tower-" .. who) end
enter(503)
talk("tower-scope-hint")
assert(messages == 7 and duels == 0)
assert(actors["tower-red"] and not actors["tower-keepsake"])
step(16, 11)
assert(not state.redTowerMemorial)
step(15, 11)
assert(state.redTowerMemorial and not state.beatTowerRival and duels == 0)
assert(actors["tower-red"].x == 13 and actors["tower-keepsake"].x == 14)
assert(messages == 10)
step(14, 12)
assert(messages == 10)
talk("tower-keepsake")
assert(messages == 12 and actors["tower-keepsake"])
reload()
assert(state.redTowerMemorial and actors["tower-keepsake"])
enter(502)
pos = {x = 9, z = 11}
talk("tower-girl")
assert(messages == 14 and actors["tower-girl"].dir == 3)
state.rescuedFuji = true
enter(503)
assert(not actors["tower-red"] and actors["tower-keepsake"])
state.redTowerMemorial = nil
enter(503)
step(15, 11)
assert(not actors["tower-red"] and not actors["tower-keepsake"] and not state.redTowerMemorial)
state.rescuedFuji = nil
enter(503)
pos = {x = 13, z = 12}
talk("tower-red")
assert(state.redTowerMemorial and actors["tower-keepsake"] and duels == 0)
for i = 1, 3 do
    state.starterChoice1g, state.rivalName, state.beatTowerRival = i, i == 1 and "Rudy" or nil, nil
    outcome = 1
    enter(503)
    step(20, 10)
    step(19, 10)
    assert(not state.beatTowerRival and whiteouts == i and actors["tower-rival"])
    reload()
    outcome = 0
    step(20, 10)
    if i == 1 then
        step(21, 10)
        step(21, 9)
        step(21, 8)
        step(20, 8)
    elseif i == 2 then step(19, 10)
    else step(20, 9) end
    assert(state.beatTowerRival and not actors["tower-rival"])
    reload()
    step(20, 10)
    step(20, 9)
    assert(not actors["tower-rival"] and duels == 2 * i)
end
state.beatTowerRival, state.starterChoice1g = nil, nil
enter(503)
pos = {x = 20, z = 9}
talk("tower-rival")
assert(state.starterChoice1g == 2 and state.beatTowerRival)
print("Tower lobby, Growlithe memorial, Scope hint, rival parties, retry, exits and reload OK")
