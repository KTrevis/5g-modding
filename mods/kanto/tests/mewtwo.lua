-- Run from the repository root with lua mods/kanto/tests/mewtwo.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local caught = 0
local hooks, saved, zone, actor, enterBasement = {}, ""
local interact, tick, asking, battling, answer, outcome
local starts, cries, frames, focused, ramp = 0, 0, 0, false, ""
local introCalls = 72 + 1 -- The final call clears the ramp.
local function yes() return true end
local function emit(event, data)
    for _, fn in ipairs(hooks[event] or {}) do fn(data) end
end
Mod = {
    Session = {}, DeferReload = yes,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        Zone = function() return zone end, FieldReady = yes, GetInventory = function() return {} end, HoldDirections = yes,
        GetPlayer = function() return {position = {x = 20, z = 17}} end,
        OnZoneEnter = function(id, fn) assert(id == 765) enterBasement = fn end,
        GetNPC = function(id) assert(id == "mewtwo") return actor end,
        SpawnNPC = function(spec)
            assert(not actor and spec.zone == zone and spec.sprite == 4247)
            assert(spec.x == 19 and spec.z == 17 and spec.dir == 1)
            actor = {object = 0x8000, x = spec.x, z = spec.z, dir = spec.dir}
            function actor:Face(d) self.dir = d return true end
            function actor:Inspect() if self == actor then return self end end
            function actor:IsValid() return self == actor end
            function actor:Despawn() actor = nil return true end
            return actor
        end,
        FocusCamera = function(x, z, ticks)
            assert(x == (focused and 20 or 19) and z == 17 and ticks == 18)
            focused = true
            return true
        end,
        FollowPlayer = function() focused = false end,
        PlaySound = yes,
        PlayCry = function(id)
            assert(id == 150 and focused and frames == starts*introCalls + 46)
            cries = cries + 1
        end,
        SetRadialLight = function(inner, outer, tint, data)
            assert((outer == 0 and data == "") or (inner < outer and #data == 257))
            ramp = data
            frames = frames + 1
        end,
        Ask = function() assert(actor.dir == 3) asking = true return 33 end,
        DexCaught = function(id) assert(id == 150) return caught end,
        OUTCOME_WIN = 0, OUTCOME_FLED = 2, OUTCOME_CAUGHT = 3,
        StartWildBattle = function(species, level)
            assert(species == 150 and level == 70)
            assert(not focused and ramp == "")
            starts = starts + 1
            battling = outcome ~= nil
            return battling
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {playerIdle = yes, position = function() return nil end})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = {leagueChampion = "boolean", beatMewtwo = "boolean"}}
require("zones.cerulean.mewtwo")
Q.register()
local function enter(id)
    local previous = zone
    zone, actor = id, nil
    emit("route.change", {zone = id, prev_zone = previous})
    if id == 765 then assert(enterBasement() ~= false) end
    tick()
end
local function check(done)
    assert(Q.data.leagueChampion and (Q.data.beatMewtwo == true) == done)
    assert((actor == nil) == done)
    if actor then assert(actor.dir == 1) end
end
local function attempt(choice, result, done)
    answer, outcome = choice, result
    local before = starts
    assert(interact({zone = zone, object_id = actor.object}))
    for _ = 1, 240 do
        tick()
        if asking then emit("confirm.done", {ticket = 33, answer = answer}) asking = false end
        if battling then emit("battle.end", {wild = 1, outcome = outcome}) battling = false end
        if not Q.active() then break end
    end
    assert(not Q.active() and starts == before + choice)
    assert(cries == starts and frames == starts*introCalls and not focused)
    check(done)
    enter(763)
    enter(765)
    check(done)
    emit("save.begin")
    emit("game.new")
    assert(not Q.data.beatMewtwo and not Q.data.leagueChampion)
    emit("save.load")
    enter(765)
    check(done)
end
enter(765)
assert(not actor)
Q.data.leagueChampion = true
enter(765)
attempt(0, nil, false)
attempt(1, nil, false)
-- A legacy flag may mean a knockout or a successful escape.
Q.data.beatMewtwo = true
caught = -1
enter(765)
check(true)
caught = 0
enter(765)
check(false)
for _, result in ipairs({1, 4, 2, 0}) do attempt(1, result, false) end
caught = 1
attempt(1, 3, true)
print("Mewtwo OK")
