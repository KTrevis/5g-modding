local Q, G = Mod.Quest(), Mod.Game
local actors, fight, items = require("actors"), require("pewter_npcs"), require("items")
local forest, route = Q.map(442), Q.map(440)
local state = Q.data

-- Route 2 commence en (32, 64) dans la matrice extérieure.
route:onInteract(41, 153, function() Q.say("Route 2 — Viridian City to Pewter City") end)
route:onInteract(48, 92, function() Q.say("Diglett's Cave") end)

local function tip(x, z, text)
    forest:onInteract(x, z, function() Q.say(text) end)
end
tip(44, 71, "Trainer Tips — If you want to avoid battles, stay away from grassy areas!")
tip(33, 56, "For poison, use Antidote! Get it at Pokémon Marts!")
tip(48, 38, "Trainer Tips — Contact Prof. Oak via PC to get your Pokédex evaluated!")
tip(14, 41, "Trainer Tips — No stealing of Pokémon from other trainers! Catch only wild Pokémon!")
tip(36, 72, "Trainer Tips — Weaken Pokémon before attempting capture! When healthy, they may escape!")
tip(11, 24, "Leaving Viridian Forest — Pewter City ahead")

actors.place {id = "forest-friends", zone = 442, sprite = 11, x = 34, z = 70,
    talk = function() Q.say("I came here with some friends! They're out for Pokémon fights!") end}
actors.place {id = "forest-balls", zone = 442, sprite = 11, x = 50, z = 70, dir = 2,
    talk = function() Q.say("I ran out of Poké Balls to catch Pokémon with! You should carry extras!") end}

local function pickup(flag, x, z, item, name)
    actors.place {id = flag, zone = 442, sprite = 110, x = x, z = z,
        when = function() return not state[flag] end,
        talk = function(actor)
            if not Q.player:receiveItem(item) then
                Q.say("There's no room for this item!")
                return
            end
            state[flag] = true
            actor:Despawn()
            Q.say(G.GetPlayer().name .. " found " .. name .. "!")
        end}
end
pickup("forestAntidote", 45, 33, 18, "an Antidote")
pickup("forestPotion", 26, 44, items.potion, "a Potion")
pickup("forestBall", 10, 53, 4, "a Poké Ball")

local function bugCatcher(spec)
    local function challenge(actor)
        if state[spec.flag] then Q.say(spec.after) return end
        local info = actor:Inspect()
        if not info then return end
        Q.say(spec.before)
        if fight(forest:npc(info.object), "Bug Catcher", 2, spec.party) then
            state[spec.flag] = true
            Q.say(spec.defeat)
        end
    end
    actors.place {id = spec.flag, zone = 442, sprite = 11, x = spec.x, z = spec.z,
        dir = 2, talk = challenge}
    -- Les trois lignes regardent vers l'ouest, sans obstacle sur le plan 442.
    forest:onStep(function(e)
        if state[spec.flag] or e.z ~= spec.z or e.x >= spec.x or e.x < spec.x - spec.range then return end
        local actor = G.GetNPC(spec.flag)
        if actor then Q.run(spec.flag, function() challenge(actor) end) end
    end)
end

local function weedle(level) return {13, level, 19, 40, 81} end
bugCatcher {
    flag = "beatBugCatcher1", x = 48, z = 57, range = 4,
    party = {weedle(6), {10, 6, 19, 33, 81}},
    before = "Hey! You have Pokémon! Come on! Let's battle 'em!",
    defeat = "No! Caterpie can't cut it!",
    after = "Ssh! You'll scare the bugs away!",
}
bugCatcher {
    flag = "beatBugCatcher2", x = 48, z = 41, range = 4,
    party = {weedle(7), {14, 7, 61, 106}, weedle(7)},
    before = "Yo! You can't jam out if you're a Pokémon trainer!",
    defeat = "Huh? I ran out of Pokémon!",
    after = "Darn! I'm going to catch some stronger ones!",
}
bugCatcher {
    flag = "beatBugCatcher3", x = 12, z = 34, range = 1,
    party = {weedle(9)},
    before = "Hey, wait up! What's the hurry?",
    defeat = "I give! You're good at this!",
    after = "Sometimes, you can find stuff on the ground! I'm looking for the stuff I dropped!",
}
