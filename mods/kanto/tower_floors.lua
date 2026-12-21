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
            if not fight(floor:npc(info.object), name, PSYCHIC, party) then return end
            state[flag] = true
        end
        Q.say(name .. ": " .. after)
    end
    actors.place {id = flag, zone = zone, sprite = MEDIUM, x = x, z = z, dir = dir, talk = challenge}
    floor:onStep(function(e)
        if state[flag] or Q.active() then return end
        local distance
        if dir == 1 and e.x == x then distance = e.z - z
        elseif dir == 2 and e.z == z then distance = x - e.x
        elseif dir == 3 and e.z == z then distance = e.x - x end
        if not distance or distance < 1 or distance > range then return end
        local actor = G.GetNPC(flag)
        if actor then Q.run(flag, function() challenge(actor) end) end
    end)
end

local function pickup(zone, flag, x, z, item, label)
    actors.place {id = flag, zone = zone, x = x, z = z, sprite = 110, dir = 1,
        when = function() return not state[flag] end,
        talk = function(actor)
            if not Q.player:receiveItem(item) then Q.say("Your Bag is full!") return end
            state[flag] = true
            actor:Despawn()
            Q.say("You found " .. label .. "!")
        end}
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
local inside = false
local shrine = Q.map(FIFTH)
shrine:onInteract(8, 15, function()
    if not Q.player:receiveItem(40) then Q.say("Your Bag is full!") return end
    state.towerHiddenElixir = true
    Q.say("You found an Elixir tucked behind the headstone!")
end, function() return not state.towerHiddenElixir end)

shrine:onEnter(function()
    local pos = G.GetPlayer().position
    inside = pos and purified(pos.x, pos.z) or false
end)
shrine:onStep(function(e)
    local wasInside = inside
    inside = purified(e.x, e.z)
    if inside and not wasInside then
        Q.run("tower-shrine", function()
            Q.player:heal()
            Q.say("Your Pokémon recovered their strength on the purified ground!")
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
