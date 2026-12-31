-- From the repository root, run lua mods/kanto/tests/fuchsia.lua
package.path = "mods/kanto/?.lua;" .. package.path
package.loaded["data.trainer_looks"] = {} -- Fixed poses. Turning has its own test in trainer-kit.
local hooks, entries, actors, state, starts, bag = {}, {}, {}, {}, {}, {}
local zone, saved, outcome, whiteouts, badge, awards = 524, "", 0, 0, 0, 0
local track, focused, cries, alerts, facing = 1161, false, 0, 0, 3
local tick, interact, battle, rejectBadge, asking, answer
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
local function yes() return true end
function bag:Count(id) return self[id] or 0 end
function bag:Add(id)
    assert(id == require("data.items").tm06 or id == require("data.items").goodRod)
    if self.full then return false end
    self[id] = self:Count(id) + 1
    return true
end
local function spawn(spec)
    assert(spec.zone == zone and not actors[spec.id])
    if spec.id == "koga" then assert(spec.sprite == 12562) end
    local actor = {sprite = spec.sprite, object = 0x8000, x = spec.x, z = spec.z}
    for _, other in pairs(actors) do
        assert(other.x ~= spec.x or other.z ~= spec.z)
        actor.object = math.max(actor.object, other.object + 1)
    end
    if spec.id == "snorlax" .. zone then
        actor.dir = spec.dir
        function actor:Face(dir) self.dir = dir return true end
        function actor:Alert()
            assert(self.dir == (facing ~ 1) and focused and track == 2104)
            alerts = alerts + 1
            self.finishingAlert = true
        end
    end
    actors[spec.id] = actor
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    function actor:Despawn()
        if self.finishingAlert then self.finishingAlert = nil return false, "moving" end
        actors[spec.id] = nil
        return true
    end
    return actor
end
local teams = {
    Nate = {{96,34},{64,34}}, Kirk = {{96,31},{96,31},{64,31},{96,31}}, Harry = {{96,34},{97,34}},
    Phil = {{28,34},{24,34}}, Edgar = {{24,33},{28,33},{24,33}}, Kayden = {{97,38}},
    Koga = {{109,37},{89,39},{109,37},{110,43}},
}
local wild, blocked, wildStarts = false, {}, 0
local fieldReady, overlay = true, ""
local items = require("data.items")
local permits = {}
Mod = {
    Session = state, DeferReload = function() end,
    Storage = { Load = function() return saved end, Store = function(s) saved = s return true end },
    On = function(name, fn)
        hooks[name] = hooks[name] or {}
        table.insert(hooks[name], fn)
    end,
    Game = {
        Zone = function() return zone end, FieldReady = function() return fieldReady end,
        FieldOverlay = function(data) overlay = data end, HoldDirections = yes, SetPokedexRegions = yes,
        GetInventory = function() return bag end,
        GetPlayer = function() return {name = "Ash"} end,
        GetPlayerFacing = function() return facing end,
        FieldMusic = function() return track end,
        ChangeMusic = function(seq) track = seq return true end,
        FocusCamera = function(x, z)
            local actor = actors["snorlax" .. zone]
            assert(track == 2104 and actor.dir == 1 and actor.x == x and actor.z == z)
            focused = true
            return true
        end,
        FollowPlayer = function() assert(focused) focused = false return true end,
        PlayCry = function(species)
            assert(species == 143 and track == 2104 and focused and alerts == cries + 1)
            assert(actors["snorlax" .. zone].dir == (facing ~ 1))
            cries = cries + 1
            return true
        end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        SpawnNPC = spawn, GetNPC = function(id) return actors[id] end,
        Ask = function() asking = true return 123 end,
        PartyCount = function() return 1 end,
        ShowMessage = function(line) assert(#line > 0) return true end,
        ShowReward = function(id)
            if type(id) == "table" then assert(id.badge == 4) return true end
            assert((id == items.tm06 and state.gotTM06) or (id == items.goodRod and state.gotGoodRod)) return true end,
        GetParty = function() return {} end,
        BadgeHas = function(id) return id == 4 and badge or permits[id] or 0 end,
        BadgeSet = function(id)
            assert(id == 4 and badge == 0)
            if rejectBadge then return -1 end
            badge, awards = 1, awards + 1
            return 0
        end,
        Whiteout = function() whiteouts = whiteouts + 1 return 0 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        OUTCOME_CAUGHT = 3, OUTCOME_FLED = 2,
        SetTileBlocked = function(x, z, closed)
            assert(zone == 524)
            blocked[x .. "," .. z] = closed or nil
            return true
        end,
        StartWildBattle = function(species, level)
            assert(species == 143 and level == 30)
            assert(track == 1161 and not focused and cries == wildStarts + 1)
            assert(bag[items.pokeFlute] == 1 and actors["snorlax" .. zone])
            wild, wildStarts = true, wildStarts + 1
            return true
        end,
        StartTrainerDuel = function(row, name, class)
            assert(not battle and row == (name == "Koga" and 21 or ({26,33,34,42})[#teams[name]]))
            starts[name] = (starts[name] or 0) + 1
            for index, mon in ipairs(teams[name]) do
                local e = {trainer_id = row, index = index - 1}
                emit("battle.trainer_mon", e)
                assert(e.species == mon[1] and e.level == mon[2] and e.item == 0 and e.form == 0)
                assert(e.move1 and e.ability and (name ~= "Koga" or class == 109))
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
local fields = require("campaign.fields.fuchsia_fields")
fields.clearedRoute12Snorlax = require("campaign.fields.detour_fields").clearedRoute12Snorlax
Q.state {fields = fields}
require("systems.field.field_moves")
require("zones.fuchsia.fuchsia")
Q.register()
local function finish()
    for _ = 1, 450 do
        tick()
        if asking then emit("confirm.done", {ticket = 123, answer = answer}) asking = nil end
        if wild then
            local actor = actors["snorlax" .. zone]
            assert(actor and overlay == "")
            fieldReady = false
            tick()
            assert(actor:IsValid() and overlay == "")
            emit("battle.end", {wild = 1, outcome = outcome})
            tick()
            assert(actor:IsValid())
            if outcome == 1 then assert(overlay == "") else assert(overlay:byte(12) == 255) end
            wild, fieldReady = false, true
        end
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

local function assertFootprint()
    assert(actors.snorlax524.sprite == 12566)
    assert(blocked["269,258"] and blocked["268,257"] and blocked["269,257"])
    assert(not blocked["268,258"])
end
enter()
assertFootprint()
for _, x in ipairs({268, 269}) do
    assert(interact({zone = 524, x = x, z = 257}))
    finish()
end
talk("snorlax524")
assert(wildStarts == 0 and cries == 0 and alerts == 0 and track == 1161)
bag[items.pokeFlute], answer = 1, 0
talk("snorlax524")
assert(wildStarts == 0 and cries == 0 and alerts == 0 and track == 1161)
outcome, answer = 1, 1
talk("snorlax524")
assertFootprint()
assert(not state.clearedRoute12Snorlax and actors.snorlax524.dir == 1)
outcome, facing = 3, 0
local secondTile = {zone = 524, x = 269, z = 258}
assert(interact(secondTile))
finish()
assert(not next(blocked) and not actors.snorlax524 and overlay == "")
reload()
assert(not next(blocked) and not actors.snorlax524 and state.clearedRoute12Snorlax)
assert(not interact(secondTile))
zone, outcome, facing = 536, 2, 2
enter()
assert(actors.snorlax536.sprite == 4240 and not next(blocked))
talk("snorlax536")
assert(not actors.snorlax536)
reload()
assert(not actors.snorlax536 and state.clearedRoute16Snorlax and wildStarts == 3)
zone, bag.full = 629, true
enter()
talk("pondAngler")
assert(not state.gotGoodRod)
bag.full = false
talk("pondAngler")
reload()
talk("pondAngler")
assert(state.gotGoodRod and bag[items.goodRod] == 1)
zone = 621
enter()
local function known(move, value)
    local e = {slot = 0, site = 0, move = move, known = value}
    emit("move.known", e)
    return e.known
end
assert(known(57, 1) == 0 and known(15, 1) == 0)
for move, badgeIndex in pairs({[15] = 1, [19] = 2, [70] = 3}) do
    local item = ({[15]=items.hm01, [19]=items.hm02, [70]=items.hm04})[move]
    permits[badgeIndex] = 1
    assert(known(move, 1) == 1)
    permits[badgeIndex], bag[item] = 0, 1
    assert(known(move, 1) == 0)
    permits[badgeIndex] = 1
    assert(known(move, 1) == 1 and known(move, 0) == 0)
end
bag[items.hm03] = 1
assert(known(57, 1) == 0)
step(12,13)
assert(not starts.Harry)
outcome = 1
step(14,19)
assert(not state.beatFuchsiaTrainer1 and whiteouts == 1)
outcome = 0
local steps = {{14,20}, {2,9}, {13,13}, {15,8}, {4,8}, {4,20}}
for i, pos in ipairs(steps) do
    step(pos[1], pos[2])
    assert(state["beatFuchsiaTrainer" .. i])
end
reload()
for i = 1, 6 do talk("beatFuchsiaTrainer" .. i) end
for name in pairs(teams) do
    if name ~= "Koga" then assert(starts[name] == (name == "Nate" and 2 or 1)) end
end
outcome = 4
talk("koga")
assert(not state.beatKoga and whiteouts == 2 and badge == 0)
outcome, rejectBadge = 0, true
talk("koga")
assert(state.beatKoga and badge == 0 and not state.gotTM06)
reload()
rejectBadge, bag.full = false, true
talk("koga")
assert(badge == 1 and not state.gotTM06 and not bag[items.tm06])
reload()
bag.full = false
talk("koga")
reload()
talk("koga")
assert(awards == 1 and state.gotTM06 and bag[items.tm06] == 1 and starts.Koga == 2)
state.beatFuchsiaTrainer1 = nil
step(14,19)
talk("beatFuchsiaTrainer1")
assert(starts.Nate == 2)
assert(known(57, 1) == 1 and known(57, 0) == 0)
print("Fuchsia: Snorlax, Good Rod, six trainers, Koga, Surf, badge and TM06 retries OK")
