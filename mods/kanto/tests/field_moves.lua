-- Check the field, script and party-menu entry points without a ROM.
package.path = "mods/kanto/?.lua;" .. package.path
local items = require("items")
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
            assert(#towns == 11 and visited == 3)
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
local moves = require("field_moves")
require("fly")
ready()
assert(#maps == 1 and maps[1].id == "kanto" and not maps[1].travel)
assert(not entries[389] and not entries[28], "Unova visits must not unlock travel")
local tick = idle[428]
local function known(move, site, value)
    local e = {move=move, site=site, known=value}
    hooks["move.known"](e)
    return e.known
end
for site = 0, 2 do
    for move, badge in pairs({[15]=1, [19]=2, [57]=4, [70]=3, [148]=0, [249]=5}) do
        local item = ({[15]=items.hm01,[19]=items.hm02,[57]=items.hm03,[70]=items.hm04})[move]
        assert(known(move, site, 1) == 0)
        flags[badge] = 1
        if item then
            assert(known(move, site, 1) == 1)
            bag[item] = true
        end
        assert(known(move, site, 1) == 1 and known(move, site, 0) == 0)
        flags[badge] = nil
        if item then bag[item] = nil end
    end
end
for _, id in ipairs({890, 967}) do
    zone = id
    assert(known(19, 2, 1) == 0)
end
zone = 900 -- Hole between two Kenon zones.
assert(known(19, 2, 1) == 1)
zone = 9
assert(known(19, 2, 1) == 1)
zone, flags[1], bag[items.hm01] = 428, 1, true
party = {{isEgg=1, move1=15}, {isEgg=0, move2=15, move3=19, Name=function() return "Buddy" end}}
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
