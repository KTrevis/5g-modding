-- Run from the repository root with lua mods/kanto/tests/tower_scope.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, entries, actors, tiles, bag = {}, {}, {}, {}, {}
local zone, saved, pos, outcome = 507, "", {}, 0
local tick, battle, encounters, messages = nil, nil, 0, 0
local ghosts = 0
local function yes() return true end
local function emit(event, data)
    local refused = false
    for _, fn in ipairs(hooks[event] or {}) do if fn(data) then refused = true end end
    return refused
end
function bag:Count(id) return self[id] or 0 end
Mod = {
    Session = {}, DeferReload = function() end,
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    On = function(event, fn)
        hooks[event] = hooks[event] or {}
        table.insert(hooks[event], fn)
    end,
    Game = {
        PlayCry = function(id) assert(id == 105) end,
        Zone = function() return zone end, FieldReady = yes, HoldDirections = yes,
        ShowMessage = function() messages = messages + 1 return true end,
        GetInventory = function() return bag end, PartyCount = function() return 1 end,
        GetPlayer = function() return {position = pos} end,
        OnZoneEnter = function(id, fn) assert(not entries[id]) entries[id] = fn end,
        GetNPC = function(id) return actors[id] end,
        SpawnNPC = function(spec)
            assert(spec.zone == 473 and spec.sprite == 12550 and spec.z == 38)
            local actor = {object = 0x8000, x = spec.x, IsValid = yes}
            function actor:Inspect() return self end
            actors[spec.id] = actor
            return actor
        end,
        SetTileBlocked = function(x, z, closed) tiles[x .. "," .. z] = closed return true end,
        OUTCOME_WIN = 0, OUTCOME_LOSS = 1,
        StartWildBattle = function(species, level)
            if species == 105 then assert(level == 30) else assert(species == 92) end
            assert(emit("catch.attempt", {}) == (species == 105))
            battle, encounters = true, encounters + 1
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, _, update)
    tick = update
end, {playerIdle = yes, startBattle = function(id, level, profile)
    assert(profile.originalBackdrop and profile.maskColor == 0x2005)
    if profile.mask == 2 then
        assert(profile.frames == 75 and not profile.commands)
        assert(id == 105 and level == 30)
        Mod.Game.StartWildBattle(id, level)
    else
        assert(id == 92 and level == 20)
        assert(profile.mask == 1 and not profile.markSeen)
        assert(profile.commands[4].escape == 1 and not profile.commands[3].escape)
        ghosts = ghosts + 1
    end
    return 1
end})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = {beatGhostMarowak = "boolean", rescuedFuji = "boolean", beatSilphBoss = "boolean", gotSilphScope = "boolean"}}
package.loaded["zones.lavender.tower_floors"] = {purified = function(x, z) return x == 13 and z == 12 end}
require("zones.lavender.tower_scope")
Q.register()
local function step(x, z)
    pos = {x = x, z = z}
    emit("player.step", {zone = zone, x = x, z = z})
    for _ = 1, 150 do
        tick()
        if battle then
            battle = nil
            emit("battle.end", {wild = 1, outcome = outcome})
        end
        if not Q.active() then return end
    end
    error("Unfinished scene " .. Q.active())
end
local function enter(id)
    local previous = zone
    zone, actors, tiles = id, {}, {}
    emit("route.change", {zone = id, prev_zone = previous})
    if entries[id] then assert(entries[id]() ~= false) end
    step(11, 17)
end
enter(507)
assert(tiles["12,18"])
Q.data.gotSilphScope = true
step(11, 18)
assert(encounters == 0 and messages == 1 and ghosts == 1 and tiles["12,18"])
bag[639] = 1
for _, result in ipairs({2, 1, 3, 4, 0}) do
    enter(507)
    outcome = result
    step(11, 18)
    assert(tiles["12,18"] == (result ~= 0))
    assert(not emit("catch.attempt", {}))
end
emit("save.begin")
emit("game.new")
emit("save.load")
enter(507)
step(11, 18)
assert(Q.data.beatGhostMarowak and not tiles["12,18"] and encounters == 5)
enter(473)
assert(actors["silph-watch-0"].x == 28 and tiles["28,37"] and tiles["28,29"] and tiles["24,33"] and tiles["33,33"])
Q.data.rescuedFuji = true
enter(473)
assert(actors["silph-watch-1"].x == 29 and not tiles["28,37"])
Q.data.beatSilphBoss = true
enter(473)
assert(not next(actors) and not tiles["28,37"] and not tiles["28,29"] and not tiles["24,33"] and not tiles["33,33"])
local random = math.random
math.random = function(n, m) if n == 256 then return 1 end return m or n end
enter(506)
for i = 1, 5 do step(12, 12 + i % 2) end
step(13, 12)
assert(encounters == 5)
step(12, 12)
assert(encounters == 6)
bag[639] = nil
local before = messages
for i = 1, 6 do step(12, 12 + i % 2) end
assert(encounters == 6 and messages == before and ghosts == 2)
math.random = random
print("Tower scope, protected wild battle, persistence, refuge, Silph guard and shrine OK")
