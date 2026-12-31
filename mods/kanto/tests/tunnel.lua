-- From the repository root, run lua mods/kanto/tests/tunnel.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, state, actors = {}, {}, {}, {}
local zone, saved, player = 509, "", {}
local tick, interact, asking, answer, battle, outcome
local wins, losses, badge, dark, party = 0, 0, 0, nil, {}
local function emit(event, data)
    for _, callback in ipairs(hooks[event] or {}) do callback(data) end
end
local function yes() return true end
local function spawn(spec)
    assert(zone == spec.zone and not actors[spec.id])
    local actor = {object = 0x8000, x = spec.x, z = spec.z}
    for _, current in pairs(actors) do
        assert(actor.x ~= current.x or actor.z ~= current.z)
        actor.object = math.max(actor.object, current.object + 1)
    end
    assert(actor.object < 0x8010)
    actors[spec.id] = actor
    actor.SightDistance, actor.ApproachPlayer = yes, yes
    function actor:Inspect() return self end
    function actor:IsValid() return actors[spec.id] == self end
    return actor
end
local sizes = {[26] = 1, [33] = 2, [34] = 3, [42] = 4}
Mod = {
    Session = state, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        Zone = function() return zone end, FieldReady = yes, HoldDirections = function() end,
        GetPlayer = function() return player end, GetInventory = function() return {Count = function() return 0 end} end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        GetNPC = function(id) return actors[id] end, SpawnNPC = spawn,
        BadgeHas = function(i) assert(i == 0) return badge end,
        StartFieldMoveCutIn = function(slot) assert(slot == 1) return true end,
        GetParty = function() return party end,
        SetRadialLight = function(inner, outer, edge, ramp)
            dark = outer > 0
            assert(#ramp == (dark and 257 or 0))
            if dark then assert(outer > inner and edge > 0) end
            return true
        end,
        PartyCount = function() return 1 end, ShowMessage = yes,
        Ask = function() asking = true return 43 end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1, OUTCOME_DRAW = 4,
        Whiteout = function() losses = losses + 1 return 0 end,
        StartTrainerDuel = function(row, name, class)
            assert(not battle and name and class and sizes[row])
            for i = 1, sizes[row] + 1 do
                local e = {trainer_id = row, index = i - 1}
                emit("battle.trainer_mon", e)
                if i > sizes[row] then
                    assert(not e.species)
                else
                    assert(e.species and e.level and e.ability and e.move1)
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
end, {})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = require("campaign.fields.tunnel_fields")}
require("zones.routes.tunnel")
Q.register()
local function finish()
    for _ = 1, 150 do
        tick()
        if asking then
            assert(answer ~= nil)
            emit("confirm.done", {ticket = 43, answer = answer})
            asking, answer = false, nil
        end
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
    local previous = zone
    zone, actors, dark = id, {}, nil
    emit("route.change", {zone = id, prev_zone = previous})
    if entries[id] then assert(entries[id]() ~= false) end
    finish()
end
local function reload()
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    enter(zone)
end
local function talk(key, choice)
    answer = choice
    assert(interact {zone = zone, object_id = actors[key].object})
    finish()
end
local function step(x, z)
    player.position = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    finish()
end

local mon = {isEgg = 0, move4 = 148, Name = function() return "Spark" end}
party = {mon}
enter(512)
talk("tunnelGuide")
assert(dark and not state.tunnelLit)
badge, mon.isEgg = 1, 1
enter(509)
enter(512)
assert(dark)
mon.isEgg, mon.move4 = 0, 15
enter(509)
enter(512)
assert(dark)
mon.move4 = 148
enter(509)
answer = 0
enter(512)
assert(dark and not state.tunnelLit and not answer)
enter(513)
assert(dark)
enter(512)
talk("tunnelGuide", 1)
assert(dark == false and state.tunnelLit)
enter(513)
reload()
assert(dark == false and state.tunnelLit)
enter(512)
assert(dark == false)
enter(509)
assert(not state.tunnelLit)
answer = 1
enter(512)
assert(state.tunnelLit and dark == false and not answer)
enter(509)
answer = 0
enter(512)
assert(interact {zone = 512, x = 22, z = 45})
answer = 1
finish()
assert(state.tunnelLit and dark == false and not answer)

outcome = 1
step(35, 20)
step(36, 21)
assert(losses == 0)
step(35, 21)
assert(losses == 1 and not state.beatTunnel1)
outcome = 0
talk("beatTunnel1")
reload()
for i = 1, 7 do talk("beatTunnel" .. i) end
assert(wins == 7)
enter(513)
step(41, 40)
step(41, 41)
assert(wins == 8 and state.beatTunnel8)
for i = 8, 15 do talk("beatTunnel" .. i) end
reload()
for i = 1, 15 do assert(state["beatTunnel" .. i]) end
step(10, 18)
step(10, 19)
assert(wins == 15 and losses == 1)
enter(509)
party = {}
enter(512)
assert(dark and not state.tunnelLit)
enter(513)
reload()
assert(dark and not state.tunnelLit)
print("Tunnel: optional Flash, both floors, persistence and 15 trainer victories OK")
