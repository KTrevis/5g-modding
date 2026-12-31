-- Run from the repository root with lua mods/kanto/tests/center_visitors.lua
package.path = "mods/kanto/?.lua;" .. package.path
local visitors, zones, positions, state = {}, {}, {}, {}
local count, line, cry = 0
Mod = {Game = {PlayCry = function(species) cry = species end}}
package.loaded["mods.scenario-kit.quest"] = {data = state, say = function(text) line = text end}
package.loaded["characters.actors"] = {place = function(spec)
    local key = table.concat({spec.zone, spec.x, spec.z}, ":")
    assert(not visitors[spec.id] and not positions[key])
    visitors[spec.id], positions[key] = spec.talk, true
    zones[spec.zone] = (zones[spec.zone] or 0) + 1
    count = count + 1
end}
require("characters.center_visitors")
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
