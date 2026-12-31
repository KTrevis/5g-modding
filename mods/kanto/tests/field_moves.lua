-- Check the field, script and party-menu entry points without a ROM.
package.path = "mods/kanto/?.lua;" .. package.path
local items = require("data.items")
local zone, party, flags, bag, hooks, entries = 428, {}, {}, {}, {}, {}
local answer, accept, chosen, flight, landing, enabled = 1, true, 1
local starts, frames, busy = 0, 0, false
local idle = {}
local ready, maps
local allDestinations = false
local Q = {
    onReady = function(fn) ready = fn end,
    data = {}, player = {hasItem = function(_, id) return bag[id] end},
    say = function() end, ask = function() return answer end,
    choose = function(_, labels)
        assert(labels[1] == "Viridian City")
        if allDestinations then
            assert(#labels == 10 and labels[10] == "Indigo Plateau")
        else
            assert(#labels == 1)
        end
        return chosen
    end,
    active = function() return false end,
    run = function(_, fn) fn() end,
    map = function(id)
        return {onEnter = function(_, fn)
            local before = entries[id]
            entries[id] = function(...) if before then before(...) end fn(...) end
        end, onIdle = function(_, fn) idle[id] = fn end}
    end,
}
package.loaded["mods.scenario-kit.quest"] = Q
package.loaded["mods.regions.registry"] = {
    SetRegions = function(list) maps = list return true end,
    SetRegionVisits = function(id, mask) assert(id == "kanto") maps[1].visited = mask end,
}
Mod = {
    On = function(event, fn) hooks[event] = fn end,
    Game = {
        Zone = function() return zone end,
        GetParty = function() return party end,
        GetPartyMember = function(slot) return party[slot] end,
        -- Species 58 learns Cut and Fly from machines, 25 by level-up only.
        SpeciesLearns = function(species, form, move, level)
            assert(form == 0 and level == 0)
            if species == 58 and (move == 15 or move == 19) then return 2 end
            if species == 25 and move == 148 then return 1 end
            return species == 1 and 4 or species == 0 and -1 or 0
        end,
        BadgeHas = function(i) return flags[i] or 0 end,
        FieldReady = function() return not busy end,
        StartFieldMoveCutIn = function(slot)
            assert(slot == 2)
            starts = starts + 1
            return accept
        end,
        HoldDirections = function() frames = frames + 1 end,
        SetCustomFly = function(value)
            local towns, visited = maps[1].towns, maps[1].visited
            enabled = value
            assert(#towns == 12 and visited == 3)
            local points, seen = {}, {}
            for line in io.lines("mods/kanto/kanto.txt") do
                local id, x, y = line:match("^(%d+) (%d+) (%d+) ")
                assert(id and tonumber(x) < 256 and tonumber(y) < 168)
                points[tonumber(id)] = x .. "," .. y
            end
            for _, town in ipairs(towns) do
                local point = assert(points[town.zone], "missing Fly marker " .. town.zone)
                assert(not seen[point], "overlapping Fly markers " .. point)
                seen[point] = true
            end
            return true
        end,
        TakeFlyRequest = function()
            local slot = flight
            flight = nil
            return slot
        end,
        Warp = function(z,x,y,d) landing = {z,x,y,d} return true end,
    },
}
local moves = require("systems.field.field_moves")
require("systems.field.fly")
ready()
assert(#maps == 1 and maps[1].id == "kanto" and not maps[1].travel)
assert(not entries[389] and not entries[28], "Unova visits must not unlock travel")
local tick = idle[428]
local function known(move, site, value, slot)
    local e = {slot=slot or 0, move=move, site=site, known=value}
    hooks["move.known"](e)
    return e.known
end
local machines = {[15]=420, [19]=421, [57]=422, [70]=423, [148]=397, [249]=619}
for site = 0, 2 do
    for move, badge in pairs({[15]=1, [19]=2, [57]=4, [70]=3, [148]=0, [249]=5}) do
        assert(known(move, site, 1) == 0)
        flags[badge] = 1
        assert(known(move, site, 1) == 1 and known(move, site, 0) == 0)
        bag[machines[move]] = true
        assert(known(move, site, 1) == 1 and known(move, site, 0) == 0)
        flags[badge], bag[machines[move]] = nil, nil
    end
end

-- A machine in the Bag lets compatible members use the move untaught.
local function member(species, move, egg)
    return {species=species, form=0, isEgg=egg or 0, move1=move or 33, move2=0, move3=0, move4=0}
end
party = {member(58, 15, 1), member(0), member(1), member(58), member(58)}
flags[1], bag[420] = 1, nil
assert(not moves.user(15) and known(15, 0, 0, 3) == 0)
bag[420], flags[1] = true, nil
assert(select(2, moves.user(15)) == "badge" and known(15, 2, 0, 3) == 0)
flags[1] = 1
assert(select(2, moves.user(15)) == 4)
assert(moves.user(15, 5) == party[5] and not moves.user(15, 1) and not moves.user(15, 3))
for site = 0, 1 do
    for slot = 0, 4 do assert(known(15, site, 0, slot) == (slot == 3 and 1 or 0)) end
end
for slot = 0, 4 do assert(known(15, 2, 0, slot) == (slot >= 3 and 1 or 0)) end
party[5].move4 = 15 -- The member that learned Cut goes first.
assert(select(2, moves.user(15)) == 5 and known(15, 0, 0, 3) == 0)
party, flags[0], bag[397] = {member(25)}, 1, true
assert(select(2, moves.flashUser()) == 1)
zone = 9
assert(known(15, 2, 0, 0) == 0 and known(15, 0, 1, 0) == 1)
-- Waterfall needs no badge in Kanto.
zone, party = 883, {member(1, 127)}
assert(select(2, moves.user(127)) == 1)
zone, party, flags[0], bag[397], flags[1], bag[420] = 428, {}, nil, nil, nil, nil

for _, id in ipairs({890, 967}) do
    zone = id
    assert(known(19, 2, 1) == 0)
end
zone = 900 -- Hole between two Kenon zones.
assert(known(19, 2, 1) == 1)
zone = 9
assert(known(19, 2, 1) == 1)
zone, flags[1], bag[items.hm01] = 428, 1, true
party = {{species=1, form=0, isEgg=1, move1=15}, {species=1, form=0, isEgg=0, move2=15, move3=19, Name=function() return "Buddy" end}}
answer = 2
assert(not moves.cut() and starts == 0)
answer, accept = 1, false
assert(not moves.cut() and starts == 1)
accept, busy = true, true
local cut = coroutine.create(moves.cut)
assert(coroutine.resume(cut))
assert(coroutine.status(cut) == "suspended" and frames == 1)
busy = false
local ok, done = coroutine.resume(cut)
assert(ok and done and starts == 2)
entries[434]()
entries[428]()
tick()
assert(enabled and Q.data.flyTowns == 3)
assert(#maps == 1 and maps[1].id == "kanto" and maps[1].visited == 3)
-- A queued request must recheck the selected Pokémon and the current rule.
flags[2], bag[items.hm02] = 1, true
local rule = maps[1].permits[19]
rule.badge = 7
flight = 2
tick()
assert(known(19, 2, 1) == 0 and not landing and starts == 2)
rule.badge = 2
party[1].move4, flight = 19, 1
tick()
assert(not landing and starts == 2)
party[2].move3, flight = nil, 2
tick()
assert(not landing and starts == 2)
party[2].move3 = 19
flight, chosen = 2, nil
tick()
assert(not landing and starts == 2)
flight, chosen, answer = 2, 1, 2
tick()
assert(not landing and starts == 2)
flight, answer = 2, 1
tick()
assert(table.concat(landing, ",") == "434,48,185,1" and starts == 3)
allDestinations, Q.data.flyTowns, flight, chosen = true, 2047, 2, 10
tick()
assert(table.concat(landing, ",") == "754,16,12,1")
assert(not idle[512])
-- A cut-in that never releases the field must not clear the obstacle.
busy, frames = true, 0
local stalled = coroutine.create(moves.cut)
for _ = 1, 600 do
    local resumed, applied = coroutine.resume(stalled)
    assert(resumed and not applied)
end
assert(coroutine.status(stalled) == "dead" and frames == 599)
print("Field moves: badges, optional machines, eggs, cancellation, animations and Fly OK")
