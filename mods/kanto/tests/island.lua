-- Depuis la racine, lua mods/kanto/tests/island.lua
package.path = "mods/kanto/?.lua;" .. package.path
local items, fields = require("items"), require("island_fields")
local state, actors, steps, entries, bag = {}, {}, {}, {}, {}
local answer, choice, selected, capacity, received, victory = 1, 1, nil, false, {}, false
local zone, badge, permit, battle, full, rewarded = 428, 0
local player = {}
function player:hasItem(id) return bag[id] == true end
function player:handOverItem(id)
    assert(bag[id])
    bag[id] = nil
    return true
end
function player:receiveItem(id)
    if full then return false end
    bag[id] = true
    return true
end
local Q = {
    player = player, data = state,
    say = function(text) assert(not text:find("\n")) end,
    reward = function(id) assert(not rewarded and id == 657) rewarded = true end,
    ask = function() return answer end,
    choose = function() return choice end,
    choosePokemon = function() return selected end,
    active = function() return false end,
    run = function(_, fn) fn() end,
}
function Q.map(id)
    return {
        onEnter = function(_, fn) entries[id] = fn end,
        onStep = function(_, fn) assert(id == 725) table.insert(steps, fn) end,
        npc = function(_, object) return object end,
    }
end
Mod = {Quest = function() return Q end, On = function(name, fn)
    assert(name == "move.known") permit = fn
end, Game = {
    Zone = function() return zone end,
    BadgeHas = function(i) assert(i == 4) return badge end,
    GetNPC = function(key) return actors[key] end,
    GivePokemon = function(species, level)
        assert(level == 30)
        if not capacity then return end
        table.insert(received, species)
        return capacity
    end,
}}
package.loaded.actors = {place = function(spec)
    assert(not actors[spec.id])
    actors[spec.id] = spec
    function spec:SightDistance() return 1 end
    function spec:ApproachPlayer() return true end
    function spec:Inspect() return {object = self.id} end
end}
package.loaded.pewter_npcs = function(id, _, class, party)
    assert(class == 84 or class == 29)
    battle = {id, #party}
    return victory
end
require("field_moves")
require("island")
local function surf(known)
    local e = {move = 57, known = known}
    permit(e)
    return e.known
end
for _, id in ipairs({428, 725, 726, 740, 741, 745, 746, 747}) do
    zone, badge, bag[items.hm03] = id, 0, true
    assert(surf(1) == 0)
    badge, bag[items.hm03] = 1, nil
    assert(surf(1) == 0)
    bag[items.hm03] = true
    assert(surf(1) == 1 and surf(0) == 0)
end
zone, badge = 1, 0
assert(surf(1) == 1)

local restore = actors["lab-restore"].talk
bag[101], bag[102], bag[103] = true, true, true
choice = nil
restore()
assert(bag[101] and bag[102] and bag[103])
choice, answer = 2, 0
restore()
assert(bag[101] and not state.islandFossil)
answer = 1
for i, item in ipairs({101, 102, 103}) do
    restore()
    assert(not bag[item] and state.islandFossil and not state.islandReady)
    capacity = "party"
    restore()
    assert(#received == i - 1 and not entries[729])
    entries[726]()
    capacity = false
    restore()
    assert(state.islandReady and state.islandFossil)
    capacity = i == 2 and "box" or "party"
    restore()
    assert(not state.islandFossil and not state.islandReady and #received == i)
    choice = 1
end
restore()
assert(table.concat(received, ",") == "138,140,142")
local tm = actors["lab-metronome"].talk
full = true
tm()
assert(not rewarded and not state.islandTM35)
full = false
tm()
tm()
assert(rewarded and bag[657] and state.islandTM35)

for key, pair in pairs({islandDoris={26,101}, islandCrinkles={48,114}, islandSailor={77,86}}) do
    local trade = actors[key].talk
    selected = nil
    trade()
    selected = {species = 1}
    trade()
    local calls = 0
    selected.species = pair[1]
    function selected:Trade(t)
        assert(t.wanted == pair[1] and t.species == pair[2])
        calls = calls + 1
        return calls == 2
    end
    trade()
    assert(not state[key])
    trade()
    trade()
    assert(state[key] and calls == 2)
end
assert(#steps == 5)
steps[1]({x=48,z=314})
assert(not battle)
steps[1]({x=48,z=315})
assert(battle[1] == "beatRoute21Trainer3" and not state[battle[1]])
victory = true
for i, count in ipairs({4,6,2,3,1,2,3,2,2}) do
    local id = "beatRoute21Trainer" .. i
    local actor = actors[id]
    actor.talk(actor)
    assert(fields[id] and state[id] and battle[1] == id and battle[2] == count)
    battle = nil
    actor.talk(actor)
    assert(not battle)
end
print("Route 21, Surf, fossils, TM35 and Cinnabar trades OK")
