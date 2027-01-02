-- From the repository root, run lua mods/kanto/tests/cerulean.lua
package.path = "mods/kanto/?.lua;" .. package.path
local items = require("data.items")
local hooks, entries, actors, state, bag, starts, messages = {}, {}, {}, {}, {}, {}, {}
local zone, pos, saved, outcome, whiteouts, badges, refuse = 458, {}, "", 0, 0, 0, false
local tick, interact, battle
local choices = {0, 3}
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    assert(id and (id == items.tm11 or id == items.tm28))
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function move(dx, dz)
    return function(n) assert(n > 0) return {dx * n, dz * n} end
end
local function spawn(spec)
    if spec.id == "cerulean-guide" then assert(spec.sprite == 82) end
    if spec.id == "cerulean-thief" then assert(spec.sprite == 12550) end
    assert(spec.zone == zone and not actors[spec.id])
    local actor = {object = 0x8000, x = spec.x, z = spec.z, dir = spec.dir}
    for _, other in pairs(actors) do actor.object = math.max(actor.object, other.object + 1) end
    actors[spec.id] = actor
    function actor:Play(steps)
        for _, step in ipairs(steps) do
            self.x, self.z = self.x + step[1], self.z + step[2]
            assert(self.x ~= pos.x or self.z ~= pos.z)
            if spec.id == "cerulean-rival" then assert(self.x >= 167 and self.x <= 169) end
        end
        self.state = "done"
        return true
    end
    function actor:Face(dir) self.dir = dir return true end
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn()
        assert(spec.id == "cerulean-tree" or self.z == (spec.id == "cerulean-thief" and 79 or 76))
        actors[spec.id] = nil
        return true
    end
    return actor
end
local teams = {
    ["Diana"] = {{118, 19}}, ["Luis"] = {{116, 16}, {90, 16}},
    ["Misty"] = {{120, 18}, {121, 21}}, ["Grunt"] = {{66, 17}, {96, 17}},
    ["Rival"] = {{17, 17}, {63, 16}, {19, 15}, {7, 18}},
}
local music = 1018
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
        Move = {left = move(-1,0), right = move(1,0), down = move(0,1), sequence = function(s) return s end},
        Zone = function() return zone end, FieldReady = yes, HoldDirections = function() end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash", position = pos} end,
        ShowMessage = function(line) table.insert(messages, line) return true end,
        ShowReward = function(id)
            if type(id) == "table" then assert(id.badge == 1) return true end

            assert((id == items.tm11 and state.gotTM11) or (id == items.tm28 and state.gotTM28))
            return true
        end,
        BadgeHas = function(i) assert(i == 1) return badges end,
        BadgeSet = function(i)
            assert(i == 1 and badges == 0)
            if not refuse then badges = 1 end
        end,
        Choose = function(_, labels)
            assert(not state.starterChoice1g and labels[3] == "Squirtle")
            return 42
        end,
        TakeChoice = function(ticket)
            assert(ticket == 42)
            return assert(table.remove(choices, 1))
        end,
        PartyCount = function() return 1 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        StartTrainerDuel = function(row, name, class, theme)
            if class == 117 then assert(theme == 2284, "Blue needs the HGSS battle theme") end
            local theme = ({Luis = 2154, Diana = 2153})[name]
            assert(music == (class == 117 and "HGSS:SEQ_1088" or theme or 1018))
            if name == "Grunt" then assert(class == 120) end
            assert(not battle)
            local key = class == 117 and "Rival" or name
            if key == "Rival" and name == "Blue" then
                assert(row == 90)
            elseif name == "Misty" then
                assert(row == 12 and class == 106)
            else
                assert(row == ({26,33,34,42})[#teams[key]])
            end
            if key == "Rival" then
                local rival = actors["cerulean-rival"]
                assert(rival.x == pos.x and rival.z == pos.z - 1 and rival.dir == 1)
                assert(name == (state.rivalName or "Blue") and class == 117)
            end
            starts[key] = (starts[key] or 0) + 1
            for index, mon in ipairs(teams[key]) do
                local e = {trainer_id = row, index = index - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == mon[1] and e.level == mon[2] and e.form == 0 and e.item == 0)
                if name == "Misty" and index == 2 then assert(e.move4 == 352) end
            end
            battle = row
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {
    position = function() return nil end,
    control = function() return {ApproachPlayer = yes, Stop = yes} end,
    sight = function(id, range, dir)
        assert(zone == 464)
        -- Luis (2) faces the walkway from the pool. Diana (1) faces east.
        assert(id == 2 and dir == 2 and range == 1 or id == 1 and dir == 3 and range == 4)
        local distance = id == 2 and 10 - pos.x or pos.x - 4
        if distance > 0 and distance <= range then return distance end
    end,
})
local Q = require("mods.scenario-kit.quest")
require("mods.kanto.tests.support.maps")(false)
local fields = require("campaign.fields.cerulean_fields")
fields.gotSSTicket, fields.rivalName, fields.starterChoice1g = "boolean", "string", "number"
Q.state{fields = fields}
require("zones.cerulean.cerulean")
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
local function enter(id)
    zone, actors = id, {}
    emit("route.change", {zone = id})
    assert(entries[id]() ~= false)
    finish()
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter(zone)
end
local function talk(id)
    if type(id) == "string" then id = actors[id].object end
    assert(interact({zone = zone, object_id = id}))
    finish()
end
local function step(x, z)
    pos = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end

for i, starter in ipairs({4, 7, 1, 1}) do
    emit("game.new")
    if i < 4 then state.starterChoice1g, state.rivalName = i, "Kai" end
    teams["Rival"][4][1] = starter
    enter(458)
    local x = 167 + (i - 1) % 3
    step(x, 68)
    outcome = 1
    step(x, 67)
    assert(not state.beatCeruleanRival and whiteouts == i)
    reload()
    step(x, 68)
    outcome = 0
    step(x, 67)
    assert(state.beatCeruleanRival and not actors["cerulean-rival"])
    assert(messages[#messages]:find("Field Journal unlocked"))
    reload()
    assert(not actors["cerulean-rival"] and starts["Rival"] == i * 2)
    if i == 4 then assert(state.starterChoice1g == 3 and #choices == 0) end
end

enter(464)
step(9, 14)
step(9, 13)
step(8, 7)
assert(state.beatCeruleanSwimmer and state.beatCeruleanJunior)
talk(1)
talk(2)
assert(starts["Diana"] == 1 and starts["Luis"] == 1)
emit("game.new")
enter(464)
outcome = 1
talk(0)
assert(not state.beatMisty and not state.gotTM11 and badges == 0)
outcome, refuse = 0, true
talk(0)
assert(state.beatMisty and not state.gotTM11 and badges == 0)
refuse, bag.full = false, true
reload()
talk(0)
assert(badges == 1 and not state.gotTM11 and not state.gotSSTicket)
bag.full = false
reload()
talk(0)
talk(0)
talk(1)
talk(2)
assert(starts["Misty"] == 2 and starts["Diana"] == 1 and starts["Luis"] == 1)
assert(state.gotTM11 and bag[items.tm11] == 1)
enter(458)
-- The tree closes the southern gap until Cut works, and stays down afterward.
local cut, moves = false, require("systems.field.field_moves")
moves.cut = function() return cut end
talk("cerulean-tree")
assert(actors["cerulean-tree"].x == 171 and actors["cerulean-tree"].z == 95 and not state.cutCerulean)
cut = true
talk("cerulean-tree")
assert(state.cutCerulean and not actors["cerulean-tree"])
reload()
assert(state.cutCerulean and not actors["cerulean-tree"])
assert(actors["cerulean-officer"].x == 175 and not actors["cerulean-officer-side"])
talk("cerulean-officer")
state.gotSSTicket = true
reload()
assert(not actors["cerulean-officer"] and actors["cerulean-officer-side"].x == 176)
enter(461)
talk("cerulean-owner")
assert(messages[#messages]:find("thief"))
talk("cerulean-resident")
enter(458)
outcome = 1
step(177, 68)
step(178, 68)
assert(not state.beatCeruleanThief and actors["cerulean-thief"].dir == 0)
outcome, bag.full = 0, true
step(177, 70)
step(178, 70)
assert(state.beatCeruleanThief and not state.gotTM28 and actors["cerulean-thief"].dir == 1)
reload()
bag.full = false
talk("cerulean-thief")
assert(state.gotTM28 and starts["Grunt"] == 2 and not actors["cerulean-thief"])
reload()
assert(not actors["cerulean-thief"] and state.gotTM11 and state.beatMisty)
enter(461)
talk("cerulean-owner")
assert(messages[#messages]:find("Keep it") and bag[items.tm28] == 1)
print("Cerulean City scenes OK")
