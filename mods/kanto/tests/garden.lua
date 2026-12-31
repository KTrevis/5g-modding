-- From the repository root, run lua mods/kanto/tests/garden.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, actors, state, starts, bag = {}, {}, {}, {}, {}, {}
local zone, saved, outcome, whiteouts, badge, awards = 575, "", 0, 0, 0, 0
local tick, interact, battle, rejectBadge, asking, answer
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    assert(id == require("data.items").tm21)
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function spawn(spec)
    assert(spec.zone == zone and not actors[spec.id])
    if spec.id == "erika" then assert(spec.sprite == 12555) end
    local actor = {sprite = spec.sprite, object = 0x8000, x = spec.x, z = spec.z}
    for _, other in pairs(actors) do
        assert(other.x ~= spec.x or other.z ~= spec.z)
        actor.object = math.max(actor.object, other.object + 1)
    end
    actors[spec.id] = actor
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn() actors[spec.id] = nil return true end
    return actor
end
local teams = {
    Fern = {{69,23},{70,23}}, Viola = {{43,21},{69,21},{43,21},{69,21}},
    Dawn = {{1,24},{2,24}}, Rose = {{69,24},{69,24}}, Daisy = {{43,23},{44,23}},
    Hazel = {{102,24}}, Laurel = {{69,22},{43,22},{70,22},{44,22},{2,22}}, Erika = {{71,29},{114,24},{45,29}},
}
local items = require("data.items")
local party = {{isEgg = 0, move4 = 15, Name = function() return "Test" end}}
Mod = {
    Session = state, DeferReload = function() end,
    Storage = { Load = function() return saved end, Store = function(s) saved = s return true end },
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        Zone = function() return zone end, FieldReady = yes, HoldDirections = yes, SetPokedexRegions = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash"} end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        StartFieldMoveCutIn = function(slot) assert(slot == 1) return true end,
        GetParty = function() return party end,
        Ask = function() asking = true return 123 end,
        PartyCount = function() return 1 end,
        ShowMessage = function(line) assert(#line > 0) return true end,
        ShowReward = function(id)
            if type(id) == "table" then assert(id.badge == 3) return true end
            assert(id == items.tm21 and state.gotTM21) return true end,
        BadgeHas = function(id) if id == 1 then return 1 end assert(id == 3) return badge end,
        BadgeSet = function(id)
            assert(id == 3 and badge == 0)
            if rejectBadge then return -1 end
            badge, awards = 1, awards + 1
            return 0
        end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        StartTrainerDuel = function(row, name, class)
            assert(not battle and row == (name == "Erika" and 23 or ({26,33,34,42,575})[#teams[name]]))
            starts[name] = (starts[name] or 0) + 1
            for index, mon in ipairs(teams[name]) do
                local e = {trainer_id = row, index = index - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == mon[1] and e.level == mon[2] and e.item == 0 and e.form == 0)
                assert(e.move1 and e.ability and (name ~= "Erika" or class == 108))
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
Q.state {fields = require("campaign.fields.garden_fields")}
require("zones.celadon.garden")
Q.register()
local function finish()
    for _ = 1, 200 do
        tick()
        if asking then emit("confirm.done", {ticket = 123, answer = answer}) asking = nil end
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

enter()
local tree = "celadon-gym-tree"
assert(actors[tree].sprite == 108 and actors[tree].x == 81 and actors[tree].z == 211)
party[1].isEgg = 1
talk(tree)
assert(actors[tree] and not state.cutCeladonGym)
party[1].isEgg, answer = 0, 0
talk(tree)
assert(actors[tree] and not state.cutCeladonGym)
answer = 1
talk(tree)
reload()
assert(state.cutCeladonGym and not actors[tree])
zone = 576
enter()
assert(actors["celadon-guide"].sprite == 82)
talk("celadon-guide")
step(7,45)
step(7,44)
assert(not next(starts))
outcome = 1
step(7,42)
assert(not state.beatGarden1 and whiteouts == 1)
step(7,45)
outcome = 0
local steps = {{7,42}, {8,29}, {9,14}, {5,14}, {9,10}, {5,10}, {7,6}}
for i, pos in ipairs(steps) do
    step(pos[1], pos[2])
    assert(state["beatGarden" .. i])
end
reload()
for i = 1, 7 do talk("beatGarden" .. i) end
for name in pairs(teams) do
    if name ~= "Erika" then assert(starts[name] == (name == "Fern" and 2 or 1)) end
end
outcome = 4
talk("erika")
assert(not state.beatErika and whiteouts == 2 and badge == 0)
outcome, rejectBadge = 0, true
talk("erika")
assert(state.beatErika and badge == 0 and not state.gotTM21)
reload()
rejectBadge, bag.full = false, true
talk("erika")
assert(badge == 1 and not state.gotTM21 and not bag[items.tm21])
reload()
bag.full = false
talk("erika")
reload()
talk("erika")
assert(awards == 1 and state.gotTM21 and bag[items.tm21] == 1 and starts.Erika == 2)
state.beatGarden1 = nil
step(7,42)
talk("beatGarden1")
assert(starts.Fern == 2)
print("Celadon Gym: Cut, seven trainers, Erika, badge and TM104 retries OK")
