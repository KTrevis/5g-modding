package.preload["mods.actors.patrol"] = function() return Mod.Game end
-- From the repository root, run lua mods/kanto/tests/island.lua
package.path = "mods/kanto/?.lua;" .. package.path
package.loaded["data.trainer_looks"] = {} -- Fixed poses. Turning has its own test in trainer-kit.
local items, fields = require("data.items"), require("campaign.fields.island_fields")
local state, actors, steps, entries, bag = {}, {}, {}, {}, {}
local answer, choice, selected, capacity, received, victory = 1, 1, nil, false, {}, false
local zone, badge, permit, battle, full, rewarded = 428, 0
local specimen, tankX, camera, cries, sounds = nil, 3.1, false, {}, {}
local player = {}
local cleanup, lit = {}, false
package.loaded["mods.scenario-kit.scene"] = {onEnd = function(fn) table.insert(cleanup, fn) end}
function player:position() return {x = 4, z = 6} end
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
    walk = function(mon, steps)
        assert(mon == specimen and steps[1] == "down")
        mon.walked = true
    end,
    say = function(text) assert(not text:find("\n")) end,
    reward = function(id, title, caption, jingle)
        if type(id) == "table" then
            assert(not camera and not specimen and tankX == 3.1 and cries[#cries] == id.species)
            assert(id.species == received[#received] and caption == "Lv. 5" and jingle == 1304)
            assert(not state.islandFossil and not state.islandReady)
        else
            assert(not rewarded and id == 657)
            rewarded = true
        end
    end,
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
package.loaded["mods.scenario-kit.quest"] = Q
Mod = {On = function(name, fn)
    if name == "battle.trainer_mon" then return end
    assert(name == "move.known") permit = fn
end, Game = {
    Zone = function() return zone end,
    PlaySound = function(id) table.insert(sounds, id) end,
    HoldDirections = function() end,
    Move = {down = function(n) assert(n == 1) return "down" end},
    FocusCamera = function(x, z)
        assert((x == 3 and (z == 5 or z == 7)) or (x == 4 and z == 6))
        camera = true
        return true
    end,
    FollowPlayer = function() camera = false end,
    SetRadialLight = function(inner, outer, edge, ramp, x, y)
        lit = outer ~= 0
        if lit then assert(camera and #ramp == 257 and edge == 0xbafff9 and x == -22 and y == -24) end
    end,
    MoveProp = function(x,z,tx,tz)
        assert(camera and tankX == x and z == 5.05 and tz == z)
        tankX = tx
        return true
    end,
    SpawnNPC = function(spec)
        assert(lit and camera and not specimen and not state.islandFossil and not state.islandReady)
        assert(spec.zone == 732 and spec.x == 3 and spec.z == 6)
        assert(spec.sprite == 4097 + received[#received])
        specimen = {}
        function specimen:Face(dir) assert(self.walked and dir == 3) end
        function specimen:Despawn() specimen = nil end
        return specimen
    end,
    PlayCry = function(species)
        assert(specimen and species == received[#received])
        table.insert(cries, species)
    end,
    GetParty = function() return {} end,
    BadgeHas = function(i) assert(i == 4) return badge end,
    GetNPC = function(key) return actors[key] end,
    GivePokemon = function(species, level)
        assert(level == 5)
        if not capacity then return end
        table.insert(received, species)
        return capacity
    end,
}}
package.loaded["characters.actors"] = {place = function(spec)
    assert(not actors[spec.id])
    actors[spec.id] = spec
    function spec:SightDistance() return 1 end
    function spec:ApproachPlayer() return true end
    function spec:Inspect() return {object = self.id} end
end}
require("systems.trainers.trainer").fight = function(id, _, class, party)
    assert(class == 84 or class == 29)
    battle = {id, #party}
    return victory
end
require("systems.field.field_moves")
require("zones.cinnabar.island")
local function surf(known)
    local e = {slot = 0, site = 0, move = 57, known = known}
    permit(e)
    return e.known
end
for _, id in ipairs({428, 725, 726, 740, 741, 745, 746, 747}) do
    zone, badge, bag[items.hm03] = id, 0, true
    assert(surf(1) == 0)
    badge, bag[items.hm03] = 1, nil
    assert(surf(1) == 1)
    bag[items.hm03] = true
    assert(surf(1) == 1 and surf(0) == 0)
end
zone, badge = 1, 0
assert(surf(1) == 1)

local scientist = {dir = 3}
function scientist:Inspect() return {dir = self.dir} end
function scientist:Face(dir) self.dir = dir end
local function restore()
    local scene = coroutine.create(actors["lab-restore"].talk)
    while coroutine.status(scene) ~= "dead" do
        assert(coroutine.resume(scene, scientist))
    end
    assert(scientist.dir == 3 and not specimen and not camera and not lit)
    for i=#cleanup,1,-1 do cleanup[i]() cleanup[i] = nil end
end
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
assert(table.concat(cries, ",") == "138,140,142")
assert(table.concat(sounds, ",") == "1371,1372,1371,1372,1371,1372")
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
print("Route 21, Surf, fossils, TM118 and Cinnabar trades OK")
