-- Run from the repository root with lua mods/kanto/tests/mewtwo.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, saved, zone, actor, enterBasement = {}, ""
local interact, tick, asking, battling, answer, outcome
local starts = 0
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
        Ask = function() assert(actor.dir == 3) asking = true return 33 end,
        OUTCOME_WIN = 0, OUTCOME_FLED = 2, OUTCOME_CAUGHT = 3,
        StartWildBattle = function(species, level)
            assert(species == 150 and level == 70)
            starts = starts + 1
            battling = outcome ~= nil
            return battling
        end,
    },
}
Mod.Quest = assert(loadfile("eidos/sdk/lua/quest.lua"))(function(_, talk, update)
    interact, tick = talk, update
end, {playerIdle = yes, position = function() return nil end})
local Q = Mod.Quest()
Q.state {fields = {leagueChampion = "boolean", beatMewtwo = "boolean"}}
require("mewtwo")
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
    for _ = 1, 100 do
        tick()
        if asking then emit("confirm.done", {ticket = 33, answer = answer}) asking = false end
        if battling then emit("battle.end", {wild = 1, outcome = outcome}) battling = false end
        if not Q.active() then break end
    end
    assert(not Q.active() and starts == before + choice)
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
for _, result in ipairs({1, 4}) do attempt(1, result, false) end
attempt(1, 2, true)
emit("game.new")
Q.data.leagueChampion = true
enter(765)
attempt(1, 3, true)
emit("game.new")
Q.data.leagueChampion = true
enter(765)
attempt(1, 0, true)
print("Mewtwo OK")
