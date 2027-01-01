-- Run from the repository root with lua mods/kanto/tests/center_visitors.lua
package.path = "mods/kanto/?.lua;" .. package.path
local visitors, zones, positions, state = {}, {}, {}, {}
local count, line, cry = 0
Mod = {Game = {PlayCry = function(species) cry = species end}}
dofile("mods/kanto/tests/support/tables.lua")
local region = "kanto"
package.loaded["mods.regions.registry"] = {GetRegion = function() return region end}
local base = require("mods.kanto.tests.support.strings")
Mod.GetString = function(key) return key == "region.johto" and "Johto" or base(key) end
local shared = require("mods.regions.centers")
local read = Mod.ReadTable
Mod.ReadTable = function(key)
    if key == "johto_centers" then return {[0]=1000, [1001]=1002} end
    return read(key)
end
local johto = {id="johto", centers="johto_centers", contains=function(zone) return zone == 1001 end}
package.loaded["campaign.regions"] = {require("campaign.region"), johto}
local centers, native = require("campaign.centers"), {}
assert(centers[439] and centers[1001] == 1002 and not centers[0])
assert(not pcall(shared.collect, {johto, johto}))
local Q = {data = state, say = function(text) line = text end}
package.loaded["mods.scenario-kit.quest"] = Q
package.loaded["mods.actors.patrol"] = {}
function Q.map(zone)
    assert(zone > 0 and centers[zone] and not native[zone])
    local npc = {x=4, z=14, dir=1}
    native[zone] = npc
    function npc:onTalk(talk, when) assert(not when) self.talk = talk end
    function npc:position() return self end
    function npc:face(dir) self.dir = dir return true end
    return {npc = function(_, id) assert(id == 7) return npc end}
end
Q.player = {position = function() return {x=3, z=14} end}
package.loaded["characters.actors"] = {onTalk = require("mods.actors.placement").onTalk, place = function(spec)
    local key = table.concat({spec.zone, spec.x, spec.z}, ":")
    assert(not visitors[spec.id] and not positions[key])
    visitors[spec.id], positions[key] = spec.talk, true
    zones[spec.zone] = (zones[spec.zone] or 0) + 1
    count = count + 1
end}
require("characters.center_visitors")
for zone in pairs(centers) do
    local npc = assert(native[zone])
    region = zone == 1001 and "johto" or "kanto"
    line = nil
    Q.say = function(text) assert(npc.dir == 2) line = text end
    npc.talk()
    assert(npc.dir == 1 and line:find(region == "kanto" and "Kanto" or "Johto"))
end
Q.say = function(text) line = text end
region = nil
native[439].talk()
assert(line:find("for free") and not line:find("Kanto"))
assert(count == 37)
for zone, expected in pairs({[439]=3,[447]=4,[453]=3,[463]=4,[547]=4,[510]=2,
    [497]=4,[596]=2,[492]=4,[625]=4,[727]=2,[978]=1}) do
    assert(zones[zone] == expected)
end
local function talk(id)
    line, cry = nil, nil
    visitors[id]()
    assert(type(line) == "string" and #line > 0)
    return line
end
for id in pairs(visitors) do talk(id) end
talk("pewter-jigglypuff")
assert(cry == 39)
assert(talk("viridian-shopper"):find("No Potions"))
state.chenParcel = "delivered"
assert(talk("viridian-shopper"):find("in stock"))
assert(talk("lavender-shopper"):find("Revive"))
state.rescuedFuji = true
assert(talk("lavender-shopper"):find("Nugget"))
package.loaded["mods.scenario-kit.quest"].ask = function() return 0 end
require("characters.early_visitors")
assert(count == 48 and zones[437] == 1 and zones[501] == 2 and zones[439] == 4 and zones[447] == 8 and zones[463] == 6 and zones[547] == 5)
for id in pairs(visitors) do talk(id) end
