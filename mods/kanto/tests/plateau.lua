local healSounds, saved = 0, ""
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
    Storage = {Load = function() return saved end, Store = function(s) saved = s return true end},
    Game = {
        Zone = function() return 755 end, FieldReady = yes, HoldDirections = yes,
        GetPlayer = function() return {position = {x = 11, z = 9}} end,
        OnZoneEnter = function(zone, fn) entries[zone] = fn end,
        GetNPC = function(id) return npcs[id] end,
        SpawnNPC = function(spec)
            local actor = {dir = spec.dir, object = 32768 + spec.x + spec.z * 32, IsValid = yes}
            function actor:Face(dir) self.dir = dir return true end
            function actor:Inspect() return self end
            npcs[spec.id] = actor
            return actor
        end,
        SetTileBlocked = function(x, z, closed)
            assert(x == 11 and z == 8)
            blocked = closed
            return true
        end,
        BadgeHas = function(i) return i == missing and 0 or 1 end,
        PartyCount = function() return count end,
        Ask = function(text)
            if text:find("^Eight Badges") then assert(npcs["indigo-guard"].dir == 3) end
            question = true
            return 123
        end,
        ShowMessage = function(text)
            if text:find("^Bring a Pokémon") or text:find("^Registration requires") then
                assert(npcs["indigo-guard"].dir == 3)
            end
            return true
        end,
        Choose = function() return 456 end,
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
            assert(zone == 755 and x == 6 and z == 21 and dir == 0)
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
local fields = require("campaign.fields.league_fields")
fields.starterChoice1g = "number"
Q.state {fields = fields}
local plateau = require("zones.league.plateau")
Q.register()
local function finish()
    for _ = 1, 240 do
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
    emit("player.step", {zone = 755, x = 11, z = z})
    finish()
    if z == 9 then assert(npcs["indigo-guard"].dir == 1) end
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
    step(10)
    step(9)
    assert(blocked and state.leagueStage == 0)
end
missing, count = nil, 0
step(10)
step(9)
assert(blocked)
count, answer = 1, 0
talk("nurse")
assert(heals == 0)
assert(interact {zone = 755, x = 11, z = 8})
finish()
assert(blocked)
answer = 1
assert(interact {zone = 755, x = 6, z = 20})
finish()
assert(heals == 1)
full = true
talk("clerk")
assert(stock == 0 and funds == 3000)
full = false
assert(interact {zone = 755, x = 15, z = 20})
finish()
assert(stock == 1 and funds == 1800)
funds = 0
talk("clerk")
assert(stock == 1 and funds == 0)
step(10)
step(9)
assert(not blocked and state.leagueStage == 1)
step(10)
assert(blocked and state.leagueStage == 0)
local setGate = Mod.Game.SetTileBlocked
Mod.Game.SetTileBlocked = function() return false end
step(9)
assert(blocked and state.leagueStage == 0)
local attempts = 0
Mod.Game.SetTileBlocked = function(...)
    attempts = attempts + 1
    if attempts == 1 then return false end
    return setGate(...)
end
assert(interact {zone = 755, x = 11, z = 8})
finish()
assert(not blocked and state.leagueStage == 1)
assert(Q.run("loss", plateau.defeat))
finish()
assert(heals == 2 and healSounds == 1 and warp and state.leagueStage == 0 and state.leagueChampion)
-- A first registration brings Red out through the door, without starting round one.
local G, result, music, losses, duels = Mod.Game, nil, 2145, 0, 0
G.FieldMusic = function() return music end
G.ChangeMusic = function(track) music = track return true end
G.Whiteout = function() losses = losses + 1 npcs["red-league"] = nil end
G.Move = {
    sequence = function(steps) return steps end,
    down = function(n) return n end, right = function(n) return -n end,
}
local spawn = G.SpawnNPC
G.SpawnNPC = function(spec)
    assert(npcs["indigo-guard"].dir == 1)
    assert(not blocked and spec.id == "red-league" and spec.x == 11 and spec.z == 8)
    local actor = spawn(spec)
    function actor:ExitDoor() self.inside = true return true end
    function actor:Play(steps)
        if self.inside then
            assert(steps[1] == 1)
            self.inside = false
        else
            assert(self.dir == 0 and steps[1] == -1 and steps[2] == 10)
        end
        self.state = "done"
        return true
    end
    function actor:Despawn() npcs[spec.id] = nil return true end
    return actor
end
local starters = {"9,53,67,57,58,399,182", "3,53,65,202,188,79,73", "6,53,66,53,403,337,355"}
require("systems.trainers.trainer").fight = function(_, name, class, party, options)
    assert(name == "Red" and class == require("data.classes").red and music == 2157 and options.music == 2158)
    assert(#party == 6 and not npcs["red-league"].inside)
    for i, row in ipairs({
        "25,51,9,85,98,231,86", "18,49,51,413,98,297,355",
        "131,50,11,57,58,85,109", "143,50,47,34,242,156,214",
        "196,50,28,94,247,347,234", starters[state.starterChoice1g],
    }) do
        assert(table.concat(party[i], ",") == row and party[i].item == (i == 1 and 236 or nil))
    end
    duels = duels + 1
    if result == false then options.onDefeat() end
    return result
end
state.leagueChampion = false
assert(entries[755]() and blocked)
for i = 1, 3 do
    state.starterChoice1g, state.foughtRedLeague = i, false
    answer = 0
    step(9)
    assert(blocked and duels == (i-1)*3)
    step(10)
    answer, result = 1, nil
    step(9)
    assert(blocked and not state.foughtRedLeague and not npcs["red-league"] and music == 2145)
    step(10)
    result = false
    step(9)
    assert(blocked and not state.foughtRedLeague and state.leagueStage == 0 and music == 2145)
    step(10)
    result = true
    step(9)
    assert(state.foughtRedLeague and state.leagueStage == 0 and blocked and music == 2145)
    assert(not npcs["red-league"] and heals == 2)
    emit("save.begin")
    emit("game.new")
    emit("save.load")
    emit("route.change", {zone = 755})
    assert(state.foughtRedLeague and entries[755]() and blocked)
    step(10)
    step(9)
    assert(duels == 3*i and not blocked and state.leagueStage == 1)
    step(10)
end
assert(losses == 3)
print("Indigo Plateau OK")
