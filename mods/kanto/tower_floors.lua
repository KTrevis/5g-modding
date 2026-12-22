local healParty = require("heal_party")
local watch = require("trainer_sight")
local Q, G = Mod.Quest(), Mod.Game
local state, actors = Q.data, require("actors")
local fight, items = require("pewter_npcs"), require("items")
local THIRD, FOURTH, FIFTH, SIXTH = 504, 505, 506, 507
local MEDIUM, PSYCHIC = 184, 36

local function channeler(zone, index, name, x, z, dir, range, level, species, count, before, after)
    local flag, floor = "beatChanneler" .. index, Q.map(zone)
    local function challenge(actor)
        if not state[flag] then
            local info = actor:Inspect()
            if not info then return end
            Q.say(name .. ": " .. before)
            local party = {}
            for i = 1, count do
                -- Levitate, Night Shade, Lick, Confuse Ray.
                party[i] = {species, level, 26, 101, 122, 109}
            end
            if not fight(floor:npc(info.object), name, PSYCHIC, party, {id = flag}) then return end
            state[flag] = true
        end
        Q.say(name .. ": " .. after)
    end
    actors.place {id = flag, zone = zone, sprite = MEDIUM, x = x, z = z, dir = dir, talk = challenge}
    watch(floor, flag, x, z, dir, range, challenge)
end

local groundItem = require("pickup")
local function pickup(zone, flag, x, z, item, label)
    groundItem(zone, flag, x, z, item, label, {full = "Your Bag is full!"})
end

channeler(THIRD, 1, "Hope", 15, 7, 2, 2, 23, 92, 1,
    "Stay back! Something just grabbed my hand!", "It's gone. I can move my fingers again.")
channeler(THIRD, 2, "Carly", 12, 11, 1, 3, 24, 92, 1,
    "Whose shadow is creeping up the wall?", "A Gastly can slip right through solid stone.")
channeler(THIRD, 3, "Patricia", 13, 17, 1, 2, 22, 92, 1,
    "I hear footsteps behind you!", "I think it followed you down the aisle.")
pickup(THIRD, "towerRope", 16, 6, 78, "an Escape Rope")

channeler(FOURTH, 4, "Paula", 7, 14, 3, 2, 24, 92, 1,
    "The voices keep calling my name!", "Thank you. I can hear myself think again.")
channeler(FOURTH, 5, "Laurel", 20, 10, 1, 2, 23, 92, 2,
    "Two spirits are fighting over me!", "The air feels lighter up here now.")
channeler(FOURTH, 6, "Jody", 18, 16, 2, 2, 22, 92, 1,
    "That cold breath on my neck... Is it you?", "A Silph Scope can show you what's hiding here.")
pickup(FOURTH, "towerElixir", 15, 12, 40, "an Elixir")
pickup(FOURTH, "towerAwakening", 11, 12, 21, "an Awakening")
pickup(FOURTH, "towerHpUp", 13, 18, 45, "an HP Up")

channeler(FIFTH, 7, "Tammy", 21, 10, 2, 2, 23, 93, 1,
    "A pair of hands is floating toward us!", "Haunter gave us quite a scare.")
channeler(FIFTH, 8, "Ruth", 14, 8, 2, 3, 22, 92, 1,
    "I can't stop laughing! Help me!", "That spirit was playing tricks on me.")
channeler(FIFTH, 9, "Karina", 10, 14, 3, 2, 24, 92, 1,
    "Something is pulling me away from the shrine!", "Step onto the purified ground to heal your team.")
channeler(FIFTH, 10, "Janae", 14, 19, 3, 2, 22, 93, 1,
    "The candles went out all at once!", "We light them to guide the spirits home.")
pickup(FIFTH, "towerNugget", 9, 19, items.nugget, "a Nugget")

actors.place {id = "towerHealer", zone = FIFTH, x = 15, z = 11, sprite = MEDIUM, dir = 1,
    talk = function()
        Q.say("I purified the four tiles to my southwest. Your Pokémon can rest there, safe from the spirits.")
    end}
local function purified(x, z)
    return (x == 13 or x == 14) and (z == 12 or z == 13)
end
-- A white memorial flame for the first healing on each visit to 5F.
local function candle()
    local palette = {
        ["."] = "\0\0\0\0", k = "\55\38\91\255", v = "\136\103\202\255",
        b = "\109\214\243\255", w = "\255\255\245\255",
        g = "\245\169\63\255", y = "\255\229\134\255",
    }
    local rows = {
        "...........v........", "..........vbv.......", "....y....vwbv.......",
        "...ywy..vbwbv.......", "....y..vbwwwbv......", ".......vbwwwbv..y...",
        ".......vbwwwbv.ywy..", "........vbybv...y...", ".........vkv........",
        "......kkkkkkkk......", ".....kwwwwwwwvk.....", ".....kwywwwyvvk.....",
        ".....kwwywvyvvk.....", ".....kwwywvvgvk.....", ".....kwwwwvvvvk.....",
        "....kkwwwwvvvvkk....", "...kyyyyyyyyyyggk...", "....kggggggggggk....",
        ".....kkkkkkkkkk.....",
    }
    local bytes = {}
    for i, row in ipairs(rows) do
        local line = row:gsub(".", function(c) return palette[c]:rep(3) end)
        bytes[i] = line:rep(3)
    end
    return {width = #rows[1] * 3, height = #rows * 3, rgba = table.concat(bytes)}
end
local inside, lit = false, false
local shrine = Q.map(FIFTH)
groundItem(FIFTH, "towerHiddenElixir", 8, 15, 40, "an Elixir tucked behind the headstone",
    {hidden = true, title = "Elixir", full = "Your Bag is full!"})

shrine:onEnter(function()
    local pos = G.GetPlayer().position
    inside = pos and purified(pos.x, pos.z) or false
    lit = inside
end)
shrine:onStep(function(e)
    local wasInside = inside
    inside = purified(e.x, e.z)
    if inside and not wasInside then
        Q.run("tower-shrine", function()
            if lit then
                healParty()
            else
                Q.player:heal()
                lit = true
                Q.reward(candle(), "Purified Ground", "Pokémon Tower 5F", 1300) -- SEQ_ME_ASA
            end
            Q.say("The warm glow of the candles restored your Pokémon's strength!")
        end)
    end
end)

channeler(SIXTH, 11, "Angelica", 17, 13, 3, 3, 22, 92, 3,
    "They're closing in from all sides!", "Three Gastly at once! No wonder I felt so dizzy.")
channeler(SIXTH, 12, "Emilia", 12, 9, 1, 3, 24, 92, 1,
    "A voice keeps telling me to turn back!", "The spirit by the stairs sounds so sad.")
channeler(SIXTH, 13, "Jennifer", 21, 9, 2, 2, 24, 92, 1,
    "Do you hear that terrible wail?", "I heard a Cubone lost its mother here.")
pickup(SIXTH, "towerCandy", 6, 17, 50, "a Rare Candy")
pickup(SIXTH, "towerAccuracy", 18, 19, 60, "an X Accuracy")

return {purified = purified}
