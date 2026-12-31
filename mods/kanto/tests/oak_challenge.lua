-- From the repository root, run lua mods/kanto/tests/oak_challenge.lua
package.path = "mods/kanto/?.lua;" .. package.path
local rung
local state, said, fought, healed, outcome, answers = {}, {}, nil, 0, true, {}
local actors, images, palettes = {}, {}, nil
local function reply() return table.remove(answers, 1) end
package.loaded["mods.scenario-kit.quest"] = {
    data = state,
    player = {heal = function() healed = healed + 1 end},
    say = function(text) said[#said+1] = text end,
    reward = function(...) rung = {...} end,
    ask = function(text) said[#said+1] = text return reply() end,
    choose = function(text, options) said[#said+1] = text return reply() end,
}
package.loaded["characters.actors"] = {place = function(spec) actors[spec.id] = spec end}
package.loaded["systems.trainers.trainer"] = {fight = function(npc, name, class, party, spec)
    fought = {npc = npc, name = name, class = class, party = party, spec = spec}
    if not outcome then spec.onDefeat() end
    return outcome
end}
local frame = 0
Mod = {Game = {
    GetPlayer = function() return {name = "Leaf"} end,
    PlaySound = function() end,
    PixelScreen = function(width, height, data)
        frame = frame + 1
        assert(#data == 768 + width * height + 6 * 48, #data)
        images[#images+1] = data
        return frame % 8 == 0 and 1 or 0, -1, -1
    end,
}}
local Oak = require("quests.oak_challenge")
require = nil -- The engine only allows it at load time.
local function talk(...)
    answers, said, images, fought = {...}, {}, {}, nil
    local result
    local co = coroutine.create(function() result = Oak.talk("oak") end)
    repeat assert(coroutine.resume(co)) until coroutine.status(co) == "dead"
    assert(#answers == 0)
    return result
end

-- Seven Leaders are not enough. The Pokédex visit goes on.
state.vsBeaten = 0x7f
assert(not Oak.waiting() and talk() == false and #said == 0)
state.vsBeaten = 0xff
assert(Oak.waiting() and talk(2) == false and not fought)
said = {} Oak.invite()
assert(rung[1] == 674 and rung[4] == 1327 and #said == 1)
-- An old save asks for the first partner. A loss heals and changes nothing.
outcome = false
assert(talk(1, 3) and healed == 1 and state.starterChoice1g == 3 and not state.oakBeaten and #images == 0)
assert(fought.npc == "oak" and fought.class == 118 and #fought.party == 6 and fought.party[6][1] == 6)
-- The first win stamps the star.
outcome, state.starterChoice1g = true, 1
assert(talk(1) and state.oakBeaten and fought.party[6][1] == 9 and not Oak.waiting())
assert(images[1] ~= images[#images] and images[50] ~= images[51] and images[54] ~= images[55])
local starred = images[#images]
-- Later visits: battle again, diploma, Pokédex, cancel.
assert(talk(1) and fought and #images == 0)
assert(talk(2) and not fought and images[1] == starred)
assert(talk(3) == false and talk(nil) and not fought)
print("Oak's challenge: invitation, loss, partner, star, rematch and diploma OK")
