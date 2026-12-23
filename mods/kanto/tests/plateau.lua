local healSounds = 0
-- lua mods/kanto/tests/plateau.lua
package.path = "mods/kanto/?.lua;" .. package.path
local hooks, npcs, entries, state = {}, {}, {}, {leagueChampion = true, leagueStage = 5}
local blocked, missing, answer, count, heals, warp = nil, nil, 1, 1, 0
local funds, stock, full, choice = 3000, 0, false, 1
local tick, interact, question
local function yes() return true end
local function emit(kind, event)
    for _, fn in ipairs(hooks[kind] or {}) do fn(event) end
end
Mod = {
    Session = state, DeferReload = yes,
    On = function(kind, fn)
        hooks[kind] = hooks[kind] or {}
        table.insert(hooks[kind], fn)
    end,
    Storage = {Load = function() return "" end, Store = yes},
    Game = {
        Zone = function() return 755 end, FieldReady = yes, HoldDirections = yes,
        GetPlayer = function() return {position = {x = 6, z = 5}} end,
        OnZoneEnter = function(zone, fn) entries[zone] = fn end,
        GetNPC = function(id) return npcs[id] end,
        SpawnNPC = function(spec)
            local actor = {object = 32768 + spec.x + spec.z * 32, IsValid = yes}
            function actor:Inspect() return self end
            npcs[spec.id] = actor
            return actor
        end,
        SetTileBlocked = function(x, z, closed)
            assert(x == 6 and z == 4)
            blocked = closed
            return true
        end,
        BadgeHas = function(i) return i == missing and 0 or 1 end,
        PartyCount = function() return count end,
        Ask = function() question = true return 123 end,
        ShowMessage = yes, Choose = function() return 456 end,
        TakeChoice = function() return choice end,
        Money = function() return funds end,
        MoneySet = function(n) funds = n return 0 end,
        GetInventory = function()
            return {Add = function(_, id, n)
                assert(id == 25 and n == 1)
                if full then return false end
                stock = stock + n
                return true
            end}
        end,
        PlaySound = function(seq)
            assert(seq == 2110 and heals > healSounds)
            healSounds = healSounds + 1
            return true
        end,
        HealParty = function() heals = heals + 1 return true end,
        Warp = function(zone, x, z, dir)
            assert(zone == 755 and x == 16 and z == 13 and dir == 0)
            warp = true
            return true
        end,
    },
}
local bindField = require("mods.scenario-kit.tests.support.field")
bindField(function(_, talk, update)
    interact, tick = talk, update
end, {playerIdle = yes})
local Q = require("mods.scenario-kit.quest")
Q.state {fields = {leagueStage = "number", leagueChampion = "boolean"}}
local plateau = require("plateau")
Q.register()
local function finish()
    for _ = 1, 60 do
        tick()
        if question then
            question = nil
            emit("confirm.done", {ticket = 123, answer = answer})
        end
        if not Q.active() then return end
    end
    error("Unfinished scene")
end
local function step(z)
    emit("player.step", {zone = 755, x = 6, z = z})
    finish()
end
local function talk(id)
    assert(interact {zone = 755, object_id = npcs["indigo-" .. id].object})
    finish()
end
state.leagueChampion, state.leagueStage = true, 5
emit("route.change", {zone = 755})
assert(entries[755]() and blocked and state.leagueStage == 0 and state.leagueChampion)
for badge = 0, 7 do
    missing = badge
    step(6)
    step(5)
    assert(blocked and state.leagueStage == 0)
end
missing, count = nil, 0
step(6)
step(5)
assert(blocked)
count, answer = 1, 0
talk("nurse")
assert(heals == 0)
assert(interact {zone = 755, x = 6, z = 4})
finish()
assert(blocked)
answer = 1
assert(interact {zone = 755, x = 16, z = 12})
finish()
assert(heals == 1)
full = true
talk("clerk")
assert(stock == 0 and funds == 3000)
full = false
assert(interact {zone = 755, x = 3, z = 9})
finish()
assert(stock == 1 and funds == 1800)
funds = 0
talk("clerk")
assert(stock == 1 and funds == 0)
step(6)
step(5)
assert(not blocked and state.leagueStage == 1)
step(6)
assert(blocked and state.leagueStage == 0)
local setGate = Mod.Game.SetTileBlocked
Mod.Game.SetTileBlocked = function() return false end
step(5)
assert(blocked and state.leagueStage == 0)
local attempts = 0
Mod.Game.SetTileBlocked = function(...)
    attempts = attempts + 1
    if attempts == 1 then return false end
    return setGate(...)
end
assert(interact {zone = 755, x = 6, z = 4})
finish()
assert(not blocked and state.leagueStage == 1)
assert(Q.run("loss", plateau.defeat))
finish()
assert(heals == 2 and healSounds == 1 and warp and state.leagueStage == 0 and state.leagueChampion)
print("Indigo Plateau OK")
