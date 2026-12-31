-- Run with lua mods/kanto/tests/mt_silver.lua from the repository root.
package.path = "mods/kanto/?.lua;" .. package.path
local state, specs, tiles, enter, hooks, blocked = {}, {}, {}, {}, {}, {}
local hour, weekday, cries, said, taught = 12, 0, {}, {}, 0
local pos, answer, strong, asked = {x = 0, z = 0}, 1, true, 0
Mod = {
    On = function(event, fn) hooks[event] = fn end,
    Game = {
        SetTileBlocked = function(x, z, closed) blocked[x .. "," .. z] = closed or nil return true end,
        GetPlayerFacing = function() return 0 end,
        ENCOUNTER_GRASS = 0,
        ClockHour = function() return hour end,
        ClockWeekday = function() return weekday end,
        PlayCry = function(species) cries[#cries + 1] = species end,
        PlaySound = function() end,
        GetParty = function() return {{species = 175, isEgg = 1}, {species = 6, isEgg = 0}} end,
    },
}
local Q = {
    data = state, say = function(text) said[#said + 1] = text end, ask = function() asked = asked + 1 return answer end,
    player = {position = function() return pos end},
    map = function(zone)
        return {npc = function(_, id) assert(zone == 977 and id == 22) return id end,
            onInteract = function(_, x, z, fn, when)
            local key = zone .. ":" .. x .. "," .. z
            assert(not tiles[key], key)
            tiles[key] = {fn = fn, when = when or function() return true end}
        end}
    end,
}
package.loaded["mods.scenario-kit.quest"] = Q
package.loaded["mods.actors.patrol"] = {Move = {}}
package.loaded["mods.progression-kit.progression"] = {
    flag = function(data, key) return function() return data[key] == true end end,
    define = function(_, rules)
        return function()
            for _, rule in ipairs(rules) do if not rule() then return false end end
            return true
        end
    end,
}
package.loaded["characters.actors"] = {
    place = function(spec) assert(not specs[spec.id], spec.id) specs[spec.id] = spec end,
    onEnter = function(zone, fn) enter[zone] = enter[zone] or {} table.insert(enter[zone], fn) end,
}
package.loaded["systems.field.field_moves"] = {
    cutTreeSprite = 108, cut = function() return strong end, strength = function() asked = asked + 1 return strong end,
}
package.loaded["mods.visual-effects.field"] = {run = function(frames, draw)
    for t = 1, frames do draw(t, function(_, _, _, _, _, alpha) assert(alpha >= 0 and alpha <= 255) end) end
end}
local learns
package.loaded["characters.move_specialists"] = {tutor = function(key, move, _, _, compatible)
    assert(key == "silverSteelWing" and move == 211)
    learns = compatible
    return function() taught = taught + 1 state[key] = true end
end}
local items = {}
package.loaded["systems.field.pickup"] = function(zone, flag, x, z, item, label, opts)
    items[flag] = {zone = zone, x = x, z = z, item = item, label = label, hidden = opts.hidden}
end
local result, restored, blackout, removed
local red = {
    Inspect = function() return {object=22} end,
    Face = function(_, dir) assert(dir == 0) end,
    Despawn = function() assert(state.beatRedSummit) removed = true end,
}
package.loaded["mods.cutscene-kit.cutscene"] = {wait = function() end}
package.loaded["systems.trainers.rival_music"] = function(name)
    assert(name == "red")
    return function() assert(not restored) restored = true end
end
Mod.Game.Whiteout = function() assert(restored) blackout = true end
local starters = {"9,86,67,56,58,396,430", "3,86,65,202,188,79,235", "6,86,66,53,403,411,337"}
package.loaded["systems.trainers.trainer"] = {fight = function(npc, name, class, party, options)
    assert(npc == 22 and name == "Red" and class == require("data.classes").red and options.music == 2158)
    assert(#party == 6 and #said == 1 and said[1] == "Red: ...")
    for i, row in ipairs({
        "25,88,9,344,85,231,98", "18,80,51,413,355,369,297",
        "131,82,11,57,59,85,94", "143,82,47,34,242,89,156",
        "196,84,28,94,247,347,234", starters[state.starterChoice1g],
    }) do
        assert(table.concat(party[i], ",") == row and party[i].item == ({[1]=236, [4]=135})[i])
    end
    if result == "loss" then options.onDefeat() end
    return result == "win"
end}
require("zones.mt_silver.mt_silver")

local function arrive(zone, x, z)
    hooks["route.change"]()
    blocked, pos = {}, {x = x, z = z}
    for _, fn in ipairs(enter[zone]) do assert(fn() ~= false) end
end
local function count()
    local n = 0
    for _ in pairs(blocked) do n = n + 1 end
    return n
end

-- The gate: both tiles stay closed until the Hall of Fame.
arrive(749, 8, 8)
assert(specs["silver-guard"].when() and blocked["3,9"] and tiles["749:3,9"].when())
state.leagueChampion = true
arrive(749, 8, 8)
assert(not specs["silver-guard"].when() and count() == 0 and not tiles["749:3,9"].when())

-- Every wall opens together, from below with Strength.
arrive(970, 40, 60)
assert(count() == 11)
pos, strong, asked = {x = 44, z = 59}, false, 0
tiles["970:44,58"].fn()
assert(count() == 11 and asked == 1)
strong = true
tiles["970:44,58"].fn()
assert(count() == 0 and not tiles["970:44,58"].when())
-- Leaving the floor closes them again. The way down needs no Pokémon.
arrive(970, 44, 53)
assert(count() == 11)
strong, answer = false, 2
tiles["970:44,54"].fn()
assert(count() == 11)
answer = 1
tiles["970:44,54"].fn()
assert(count() == 0)
-- A save made on a wall opens that floor.
arrive(976, 13, 8)
assert(count() == 0)
arrive(976, 14, 16)
assert(count() == 10)
arrive(971, 25, 12)
assert(count() == 20)
arrive(974, 10, 21)
assert(count() == 12)

-- Each wall tile and each wall's upper end matches the published plan.
local function rows(name)
    local text = assert(io.open("maps/plans/" .. name .. ".json")):read("a"):match('"rows": %[(%[.-%])%]')
    local grid = {}
    for row in text:gmatch("%[(.-)%]") do
        local cells = {}
        for cell in row:gmatch('"([%w_]+)"') do cells[#cells + 1] = cell end
        grid[#grid + 1] = cells
    end
    return grid
end
for zone, name in pairs({[970] = "mt-silver-1f", [971] = "mt-silver-upper-mountainside",
    [974] = "mt-silver-waterfall-chamber", [976] = "mt-silver-3f"}) do
    local seen = 0
    for z, row in ipairs(rows(name)) do
        for x, cell in ipairs(row) do
            local scripted = tiles[zone .. ":" .. (x - 1) .. "," .. (z - 1)] ~= nil
            assert(scripted == (cell == "climb"), zone .. ":" .. (x - 1) .. "," .. (z - 1))
            if scripted then seen = seen + 1 end
        end
    end
    assert(seen > 0)
end

local fields, total = require("campaign.fields.mt_silver_fields"), 0
for flag, item in pairs(items) do
    assert(fields[flag] == "boolean" and item.zone >= 968 and item.zone <= 976)
    total = total + 1
end
assert(total == 25 and fields.silverTreeCut == "boolean")
local summit = specs["silver-red"]
assert(fields.beatRedSummit == "boolean" and summit.zone == 977 and summit.dir == 0)
assert(summit.x == 30 and summit.z == 11 and summit.sprite == require("data.rival_sprites").red.sprite)
state.leagueChampion = false
assert(not summit.when())
state.leagueChampion = true
for starter = 1, 3 do
    state.starterChoice1g, state.beatRedSummit = starter, false
    for _, outcome in ipairs({"cancel", "loss", "win"}) do
        result, restored, blackout, removed, said = outcome, false, false, false, {}
        assert(summit.when())
        summit.talk(red)
        assert(restored and blackout == (result == "loss"))
        assert(removed == (result == "win") and summit.when() == not removed)
    end
end

local save = require("campaign.save")
local restoredState = save.decode(save.encode(state))
assert(restoredState.leagueChampion and restoredState.beatRedSummit)
local previous = save.decode(save.encode({leagueChampion=true}))
assert(previous.leagueChampion and not previous.beatRedSummit)

-- Cameron is only there on his day.
local foot, cave = specs["silver-photographer-968"], specs["silver-photographer-970"]
for day = 0, 6 do
    weekday = day
    assert(foot.when() == (day == 3) and cave.when() == (day == 4))
end
Mod.Game.ClockWeekday = nil
assert(not foot.when() and not cave.when())
answer, cries, said = 1, {}, {}
foot.talk()
assert(#cries == 1 and cries[1] == 6 and #said == 2)
answer, cries, said = 2, {}, {}
foot.talk()
assert(#cries == 0 and #said == 1)

-- The idol tells her story until she has taught the move.
assert(fields.silverSteelWing == "boolean" and learns({species = 227}) and not learns({species = 25}) and not learns({species = 501}))
said = {}
specs["silver-idol"].talk()
specs["silver-idol"].talk()
assert(taught == 2 and #said == 2)
specs["silver-fearow"].talk()
assert(cries[1] == 22)

-- Night encounters keep the level, other slots and other methods.
local function wild(zone, slot, at, method)
    hour = at
    local e = {zone = zone, slot = slot, method = method or 0, species = 1, level = 44}
    assert(hooks["encounter.wild"](e) == nil and e.level == 44)
    return e.species
end
assert(wild(968, 8, 20) == 215 and wild(968, 8, 3) == 215 and wild(969, 9, 23) == 78 and wild(973, 0, 0) == 200)
assert(wild(968, 8, 19) == 1 and wild(968, 8, 4) == 1 and wild(968, 7, 22) == 1 and wild(968, 8, 22, 2) == 1)
assert(wild(970, 8, 22) == 1 and wild(972, 8, 22) == 1)

-- Identical species and levels in the day table can diverge at night.
assert(wild(971, 1, 21) == 1 and wild(971, 3, 21) == 200)
assert(wild(973, 2, 21) == 200 and wild(973, 7, 21) == 1)
for zone = 974, 976 do
    assert(wild(zone, 0, 21) == 1 and wild(zone, 6, 21) == 200 and wild(zone, 7, 21) == 200)
end
print("Mt. Silver OK")
