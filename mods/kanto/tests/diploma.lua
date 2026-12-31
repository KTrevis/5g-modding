-- From the repository root, run lua mods/kanto/tests/diploma.lua
package.path = "mods/kanto/?.lua;" .. package.path
local owned, messages, rewards, designer = {}, {}, {}
local player = {name = "Leaf"}
local Q = {
    data = {},
    say = function(text) messages[#messages + 1] = text end,
    reward = function(sprite, title, caption, jingle)
        assert(#sprite.rgba == sprite.width * sprite.height * 4)
        assert(title == "Kanto Pokédex Diploma" and jingle == 1303)
        rewards[#rewards + 1] = caption
    end,
}
package.loaded["mods.scenario-kit.quest"] = Q
Mod = {Game = {
    GetPlayer = function() return player end,
    DexCaught = function(id)
        assert(id >= 1 and id <= 151)
        return owned[id] or 0
    end,
}}
package.loaded["characters.actors"] = {place = function(spec) designer = spec end}
require("zones.celadon.diploma")
assert(designer.zone == 593 and designer.x == 4 and designer.z == 12)

local function visit(count)
    local before = #rewards
    messages = {}
    designer.talk()
    if not count then
        assert(#rewards == before and messages[1]:find("can't read"))
    elseif count < 150 then
        assert(#rewards == before and messages[2]:find("caught " .. count .. " "))
    else
        local name = player.name ~= "" and player.name or "Trainer"
        assert(#rewards == before + 1 and rewards[#rewards] == name .. "  -  " .. count .. " species")
        assert(messages[3]:find("Awarded to " .. name .. " for collecting " .. count .. " species"))
    end
end

visit(0)
-- Species 150 has only been seen. The National Dex already includes 152 and 649.
for id = 1, 149 do owned[id] = 1 end
owned[152], owned[649] = 1, 1
Q.data.leagueChampion = true
visit(149)
Q.data.leagueChampion = nil
owned[150] = 1
visit(150)
visit(150)
owned[150], owned[151] = 0, 1
visit(150)
owned[150] = 1
player.name = ""
visit(151)
owned[151] = -1
visit(nil)
assert(next(Q.data) == nil)
print("OK - Celadon diploma, Kanto only, repeat visits, invalid records")
